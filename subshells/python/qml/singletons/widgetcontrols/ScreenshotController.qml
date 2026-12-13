pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../"

// Ryoku: Serpantinum opened its screenshot overlay from screenshot.sh, which
// froze the output with grim, read the overlay's cached geometry, mode, backend
// and audio preferences and called the shell's `screenshotOverlay` IPC target.
// Python lives inside Ryoku's shell, so this controller does that opening half:
// it freezes the output through Ryoku's grim wrapper, reads the same cache files
// once per request, and hands the request to the overlay Runtime builds on
// demand (and unloads once it has stayed closed). A screenshot request while
// Ryoku's recorder runs stops the recording, as upstream's second press did.
Singleton {
    id: root

    // The loaded overlay registers itself; null while Runtime has it unloaded.
    property var overlay: null
    // A request waiting for the overlay to load.
    property var pending: null

    readonly property bool isVisible: root.overlay !== null && root.overlay.isActive === true
    readonly property bool wanted: root.pending !== null || root.isVisible || freezeProc.running

    function register(item) {
        root.overlay = item;
        Qt.callLater(root._dispatch);
    }

    function unregister(item) {
        if (root.overlay === item) root.overlay = null;
    }

    function _monitor(target) {
        if (target && target.name) return String(target.name);
        let m = (target !== undefined && target !== null) ? String(target) : "";
        return m !== "" ? m : Compositor.focusedOutput;
    }

    function _read(view, fallback) {
        view.reload();
        let t = String(view.text() || "").trim();
        return t !== "" ? t : fallback;
    }

    // Upstream: `serpantinum screenshot [--edit]`, screenshot.sh with no mode.
    function toggleOverlay(editMode, target) {
        if (!Runtime.inUse || freezeProc.running) return;
        if (Ryoku.Recorder.active) {
            Ryoku.Recorder.stop();
            return;
        }
        if (root.isVisible) {
            root.overlay.deactivate();
            return;
        }
        let edit = editMode === true || editMode === "true";
        let mode = edit ? "false" : root._read(videoModeFile, "false");
        let req = {
            kind: "region",
            img: "",
            editMode: edit ? "true" : "false",
            audioPrefs: root._read(audioPrefsFile, "1.0,false,1.0,false,"),
            geometry: root._read(geometryFile, ""),
            geometryVideo: root._read(geometryVideoFile, ""),
            mode: mode,
            backend: root._read(videoBackendFile, "gpu-screen-recorder"),
            monitor: root._monitor(target)
        };
        if (mode === "true") root._deliver(req);
        else root._freeze(req);
    }

    // ShellRouter's standalone surface contract (layouts.js "screenshot").
    function toggle(target) {
        root.toggleOverlay(false, target);
    }

    function show(target) {
        if (!root.isVisible) root.toggleOverlay(false, target);
    }

    function hide() {
        if (root.overlay) root.overlay.deactivate();
    }

    // Upstream: `serpantinum colorpicker` and the bar's colour-picker button.
    function colorPicker(target) {
        if (!Runtime.inUse || freezeProc.running) return;
        if (root.isVisible && root.overlay.isColorPickerMode) {
            root.overlay.deactivate();
            return;
        }
        if (root.isVisible) {
            root.overlay.toggleColorPicker("", root._monitor(target));
            return;
        }
        root._freeze({ kind: "color", img: "", monitor: root._monitor(target) });
    }

    // Upstream: `serpantinum screenshot --full [--edit]`, the whole output
    // straight to the screenshot folder with no overlay.
    function full(editMode, target) {
        if (!Runtime.inUse) return;
        if (Ryoku.Recorder.active) {
            Ryoku.Recorder.stop();
            return;
        }
        let args = ["bash", Caching.payloadDir + "/scripts/screenshot.sh", "--full", "--monitor", root._monitor(target)];
        if (editMode === true || editMode === "true") args.push("--edit");
        Quickshell.execDetached(args);
    }

    // ShellRouter's standalone surface for the colour picker (layouts.js).
    readonly property QtObject colorPickerSurface: QtObject {
        id: colorSurface
        readonly property bool isVisible: root.isVisible && root.overlay.isColorPickerMode === true
        function show(target) {
            if (!colorSurface.isVisible) root.colorPicker(target);
        }
        function toggle(target) {
            root.colorPicker(target);
        }
        function hide() {
            if (colorSurface.isVisible) root.overlay.deactivate();
        }
    }

    function _freeze(req) {
        req.img = Caching.getRunDir("screenshot") + "/freeze_" + Date.now() + ".png";
        freezeProc.request = req;
        freezeProc.withOutput = req.monitor !== "";
        freezeProc.running = true;
    }

    function _deliver(req) {
        root.pending = req;
        if (root.overlay) Qt.callLater(root._dispatch);
    }

    function _dispatch() {
        let req = root.pending;
        if (!req || !root.overlay) return;
        root.pending = null;
        if (req.kind === "color") {
            root.overlay.toggleColorPicker(req.img, req.monitor);
        } else {
            root.overlay.toggleOverlay(req.img, req.editMode, req.audioPrefs, req.geometry, req.geometryVideo, req.mode, req.backend, req.monitor);
        }
    }

    // Upstream: `grim -o <output> -l 0 <freeze>`, falling back to every output;
    // the run folder is made first, since Caching creates it asynchronously.
    Process {
        id: freezeProc
        property var request: null
        property bool withOutput: false
        command: {
            let file = freezeProc.request ? freezeProc.request.img : "";
            let grim = freezeProc.withOutput
                ? ["-o", freezeProc.request.monitor, "-l", "0", file]
                : ["-l", "0", file];
            let dir = file.substring(0, file.lastIndexOf("/"));
            return ["sh", "-c", "mkdir -p \"$1\" && shift && exec ryoku-cmd-grim \"$@\"", "sh", dir].concat(grim);
        }
        onExited: (exitCode) => {
            let req = freezeProc.request;
            if (exitCode !== 0 && freezeProc.withOutput) {
                freezeProc.withOutput = false;
                Qt.callLater(() => { freezeProc.running = true; });
                return;
            }
            freezeProc.request = null;
            if (!req) return;
            if (exitCode !== 0) req.img = "";
            root._deliver(req);
        }
    }

    // The overlay's own cache files (ScreenshotOverlay writes them), read once
    // per request instead of being watched.
    FileView {
        id: audioPrefsFile
        path: Caching.getStateDir("screenshot") + "/audio_prefs"
        preload: false
        blockAllReads: true
        printErrors: false
    }
    FileView {
        id: videoModeFile
        path: Caching.getCacheDir("screenshot") + "/video_mode"
        preload: false
        blockAllReads: true
        printErrors: false
    }
    FileView {
        id: videoBackendFile
        path: Caching.getCacheDir("screenshot") + "/video_backend"
        preload: false
        blockAllReads: true
        printErrors: false
    }
    FileView {
        id: geometryFile
        path: Caching.getCacheDir("screenshot") + "/geometry"
        preload: false
        blockAllReads: true
        printErrors: false
    }
    FileView {
        id: geometryVideoFile
        path: Caching.getCacheDir("screenshot") + "/geometry_video"
        preload: false
        blockAllReads: true
        printErrors: false
    }

    // Upstream Shell.qml's `screenshotOverlay` target; Ryoku names it after the
    // style so it never meets another subshell's overlay in the shared shell.
    IpcHandler {
        target: "python-screenshot"

        function toggle(editMode: string, targetMon: string): void {
            root.toggleOverlay(editMode, targetMon);
        }

        function activate(editMode: string, targetMon: string): void {
            if (!root.isVisible) root.toggleOverlay(editMode, targetMon);
        }

        function deactivate(): void {
            root.hide();
        }

        function colorPicker(targetMon: string): void {
            root.colorPicker(targetMon);
        }

        function full(editMode: string, targetMon: string): void {
            root.full(editMode, targetMon);
        }
    }
}
