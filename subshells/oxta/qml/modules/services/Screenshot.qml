pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import Ryoku.Ui.Singletons as RyokuUi

/**
 * Ryoku adapter for Ambxst's Screenshot service. Upstream froze every output
 * through the ambxst daemon's wlr-screencopy and captured, copied and ran
 * OCR/QR/Lens in the daemon. Here:
 * - the frozen frame is each ScreenshotTool window's own ScreencopyView,
 *   captured once when the tool opens and dropped with the window;
 * - a capture is Ryoku's `ryoku-cmd-grim` (grim with Ryoku's cursor hiding and
 *   lock) into Ryoku Capture's shots folder, copied through Ryoku's clipboard
 *   daemon (`clip-copy`), exactly as Ryoku Capture saves;
 * - OCR, QR and Lens hand the grabbed region to Ryoku's own commands
 *   (`ryoku-cmd-ocr|qr-scan|google-lens --file`), which notify and copy;
 * - the preview's edit opens Ryoku's screenshot editor (ryoshot beautify).
 * Nothing runs until the tool is opened or a preview button is pressed.
 * When 0xta's bar is not running (no ScreenshotTool to open), handOff gives
 * the request to Ryoku Capture's own overlay instead.
 */
Singleton {
    id: root

    // monitorScreenshotReady is gone: each tool window captures its own frame.
    signal errorOccurred(string message)
    signal windowListReady(var windows)
    signal monitorsListReady(var monitors)
    signal imageSaved(string path)

    // "normal" or a recognition mode the tools menu sets before opening: ocr, qr, lens.
    property string captureMode: "normal"

    readonly property string screenshotsDir: Ryoku.Capture.shotsDir
    property string finalPath: ""

    property var monitors: []

    // Selection state to synchronize UI across monitors
    property int selectionX: 0
    property int selectionY: 0
    property int selectionW: 0
    property int selectionH: 0

    // Window mode needs the compositor to report window geometry; Ryoku's own
    // capture overlay offers window targets on the same condition.
    readonly property bool windowGeometry: RyokuUi.Wm.caps.windowGeometry === true

    // The saved shot the preview overlay shows, and the output it shows on.
    // The bar entry loads the overlay only while previewPath is set.
    property string previewPath: ""
    property string previewScreen: ""

    // Kept for callers; nothing needs warming up.
    function initialize() {
    }

    // ---- Fallback when 0xta's own tool is not available -------------------

    // Ambxst's region/window/screen selection mode -> Ryoku Capture's.
    readonly property var shootModes: ({ "region": "region", "window": "window", "screen": "monitor" })
    // Ryoku's capture commands for the recognition modes.
    readonly property var commands: ({
        "ocr": ["ryoku-cmd-ocr"],
        "qr": ["ryoku-cmd-qr-scan"],
        "lens": ["ryoku-cmd-google-lens"]
    })

    function handOff(selectionMode) {
        const mode = root.captureMode;
        root.captureMode = "normal";
        const command = root.commands[mode];
        if (command) {
            Quickshell.execDetached(command);
            return;
        }
        Ryoku.Capture.shoot(root.shootModes[selectionMode] || "region");
    }

    function pickColor() {
        Quickshell.execDetached(["ryoku-cmd-color-picker"]);
    }

    // ---- The tool ----------------------------------------------------------

    // Upstream asked the daemon to freeze each output; each ScreenshotTool
    // window freezes its own output (ScreencopyView). What is left here is the
    // monitor list and the window list for window mode.
    function freezeScreen() {
        var qsScreens = Quickshell.screens;
        var mappedMonitors = [];
        for (var i = 0; i < qsScreens.length; i++) {
            var s = qsScreens[i];
            mappedMonitors.push({
                id: i,
                name: s.name,
                x: s.x,
                y: s.y,
                width: s.width * s.scale,
                height: s.height * s.scale,
                scale: s.scale
            });
        }
        root.monitors = mappedMonitors;
        root.fetchWindows();
    }

    // Ambxst's record and screenshot tools offset a region by the focused
    // monitor and let a click pick a window. Upstream read both from the
    // daemon; here they come from Ryoku's Wm facade (AxctlService): the
    // windows on each monitor's active workspace, in layout coordinates, when
    // the compositor reports window geometry (none otherwise, so no box is
    // drawn in the wrong place).
    function fetchWindows() {
        const monitors = AxctlService.monitors.values || [];
        const active = monitors.map(m => m.activeWorkspace ? m.activeWorkspace.identity : "").filter(id => id !== "");
        const windows = !root.windowGeometry ? [] : (AxctlService.clients.values || []).filter(c =>
            !c.hidden && c.size[0] > 0 && c.size[1] > 0 && active.indexOf(c.workspace.identity) !== -1);
        Qt.callLater(() => {
            root.monitorsListReady(monitors);
            root.windowListReady(windows);
        });
    }

    function getTimestamp() {
        var d = new Date()
        var pad = (n) => n < 10 ? '0' + n : n;
        return d.getFullYear() + '-' +
               pad(d.getMonth() + 1) + '-' +
               pad(d.getDate()) + '-' +
               pad(d.getHours()) + '-' +
               pad(d.getMinutes()) + '-' +
               pad(d.getSeconds());
    }

    // Global logical coordinates, as grim's -g takes them.
    function processRegion(x, y, w, h, outputName = "", originX = null, originY = null) {
        root._queue("-g", Math.round(x) + "," + Math.round(y) + " " + Math.round(w) + "x" + Math.round(h), outputName);
    }

    function processMonitorScreen(monitorName) {
        root._queue("-o", monitorName, monitorName);
    }

    // The tool closes right after asking; the grab waits for its windows to
    // leave the screen so they are not in the shot.
    function _queue(flag, value, outputName) {
        if (grimProc.running || unmapDelay.running) {
            root.errorOccurred("A capture is already running");
            return;
        }
        const kind = root.captureMode;
        root.captureMode = "normal";
        const recognition = kind === "ocr" || kind === "qr" || kind === "lens";
        const runtime = Quickshell.env("XDG_RUNTIME_DIR") || "/tmp";
        grimProc.kind = recognition ? kind : "normal";
        grimProc.outputName = outputName;
        grimProc.outPath = recognition
            ? runtime + "/ryoku-oxta-" + kind + "-" + Date.now() + ".png"
            : root.screenshotsDir + "/" + root.getTimestamp() + ".png";
        grimProc.command = ["sh", "-c",
            "mkdir -p \"$(dirname \"$3\")\" && exec ryoku-cmd-grim \"$1\" \"$2\" \"$3\"",
            "sh", flag, value, grimProc.outPath];
        unmapDelay.restart();
    }

    Timer {
        id: unmapDelay
        interval: 200
        onTriggered: grimProc.running = true
    }

    Process {
        id: grimProc

        property string kind: "normal"
        property string outputName: ""
        property string outPath: ""

        onExited: code => {
            if (code !== 0) {
                root.errorOccurred("Failed to capture screenshot");
                return;
            }
            const path = grimProc.outPath;
            if (grimProc.kind === "lens") {
                Quickshell.execDetached(["ryoku-cmd-google-lens", "--file", path, "--remove-input"]);
            } else if (grimProc.kind === "ocr" || grimProc.kind === "qr") {
                const command = grimProc.kind === "qr" ? "ryoku-cmd-qr-scan" : "ryoku-cmd-ocr";
                Quickshell.execDetached(["sh", "-c", "\"$1\" --file \"$2\"; rm -f -- \"$2\"", "sh", command, path]);
            } else {
                root.finalPath = path;
                root.copyImage(path);
                root.previewScreen = root._screenFor(grimProc.outputName);
                root.previewPath = path;
                root.imageSaved(path);
            }
        }
    }

    // The output a shot belongs to: the named one, else the one holding the
    // selection's corner.
    function _screenFor(outputName) {
        if (outputName !== "")
            return outputName;
        const screens = Quickshell.screens;
        for (var i = 0; i < screens.length; i++) {
            const s = screens[i];
            if (root.selectionX >= s.x && root.selectionX < s.x + s.width && root.selectionY >= s.y && root.selectionY < s.y + s.height)
                return s.name;
        }
        return screens.length > 0 ? screens[0].name : "";
    }

    // ---- Preview actions ---------------------------------------------------

    // Ryoku's clipboard daemon owns the selection and keeps it in history.
    function copyImage(path) {
        RyokuUi.Bus.run("clip-copy image/png " + path, (ok, output, error) => {
            if (ok !== true)
                console.warn("Screenshot: copy failed:", error || output);
        });
    }

    function deleteImage(path) {
        Quickshell.execDetached(["rm", "-f", "--", path]);
    }

    // Ryoku's screenshot editor (ryoshot's beautify studio) instead of Gradia.
    function editImage(path) {
        Quickshell.execDetached(["env", "RYOSHOT_OPEN=" + path, "ryoku-cmd-ryoshot"]);
    }
}
