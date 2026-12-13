pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import shell.services as Shell

/**
 * Screen-recorder front end, shared by the 録 RECORD surface, the pill's hover
 * cluster record indicator and the record OSD. The capture itself is Ryoku's:
 * `start(token)` hands the picked target and audio choice to Ryoku's Recorder
 * (`ryoku-shell record start`), `stop()` asks it to stop, and `recording` is the
 * Recorder's live state, so a capture started anywhere else (the capture card,
 * ryoshot, the CLI) shows here too and nothing here runs or polls a recorder.
 *
 * The capture target is chosen at leisure BEFORE any countdown, so the user
 * picks WHAT to record with no recording running yet. The surface calls one of
 * two resolvers, each emitting `targetReady(token)` on a valid pick or
 * `targetAborted()` on cancel: `prepareScreen(name)` resolves synchronously to a
 * monitor connector name (falling back to the whole screen);
 * `prepareWindow()` feeds each live window's rectangle to `slurp` for one
 * combined Window / Region pick: clicking a window snaps to it, dragging draws
 * a freeform region, and resolves to that `WxH+X+Y` geometry. A compositor that
 * reports no window geometry has nothing to snap to, so the pick degrades to the
 * freeform region. Only after
 * `targetReady` does the surface run its countdown and call `start(token)`, so
 * the order is pick → countdown → record. Desktop audio and the microphone are
 * Ricelin's own choice per capture; the surface's faders set the captured level
 * by driving the default sink/source through Pipewire. Ryoku announces the saved
 * file or the failure; the on-pill record OSD shows the started/stopped state.
 *
 * Frame rate, quality, cursor and the save folder are Ryoku's recording
 * settings (recording.json, written only by the daemon): the surface reads them
 * from the Recorder and Paths and changes them through `setFps()`,
 * `setQuality()`, `setCaptureCursor()` and `pickDir()`, so Ricelin and Ryoku's
 * own capture page always agree.
 *
 * The recent list carries a cover thumbnail per clip: `refreshRecent()` first
 * extracts a cover frame per clip with ffmpeg into a cache dir under
 * `$XDG_CACHE_HOME/ricelin/rec-thumbs`, skipping clips already cached, and only
 * then re-reads the list, so each entry's `thumb` path is on disk by the time
 * the filmstrip binds to it. Entries are `{ path, name, mtime, sizeLabel,
 * thumb }`.
 */
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string thumbDir: (Quickshell.env("XDG_CACHE_HOME") || (home + "/.cache")) + "/ricelin/rec-thumbs/"
    /**
     * Inline replacement for the previous helper script: ffmpeg lifts one poster
     * frame per recording into the cache dir, skipping clips already cached and
     * falling back to the first frame for a very short clip. The save dir and
     * cache dir arrive as positional args, never interpolated into the script.
     * Ryoku names its clips recording_<time>.<container>; the Discord copies it
     * can write next to them are left out.
     */
    readonly property string thumbCmd:
        "src=\"$1\"; d=\"${2%/}\"\n" +
        "[ -d \"$src\" ] || exit 0\n" +
        "[ -n \"$d\" ] || exit 0\n" +
        "mkdir -p \"$d\" 2>/dev/null || exit 0\n" +
        "command -v ffmpeg >/dev/null 2>&1 || exit 0\n" +
        "for f in \"$src\"/recording_*.mp4 \"$src\"/recording_*.mkv \"$src\"/recording_*.webm; do\n" +
        "  [ -e \"$f\" ] || continue\n" +
        "  case \"$f\" in *.discord.*) continue ;; esac\n" +
        "  b=${f##*/}; out=\"$d/${b%.*}.jpg\"\n" +
        "  [ -s \"$out\" ] && continue\n" +
        "  ffmpeg -nostdin -loglevel error -ss 1 -i \"$f\" -frames:v 1 -vf scale=480:-2 -y \"$out\" >/dev/null 2>&1\n" +
        "  [ -s \"$out\" ] || ffmpeg -nostdin -loglevel error -i \"$f\" -frames:v 1 -vf scale=480:-2 -y \"$out\" >/dev/null 2>&1\n" +
        "  [ -s \"$out\" ] || rm -f \"$out\"\n" +
        "done\n"
    // the folder Ryoku's recorder writes to
    readonly property string outDir: Paths.recordingsDir

    onOutDirChanged: refreshRecent()

    /**
     * Ryoku quality for each of the surface's quality values. The UI labels Ultra
     * and Lossless above GSR's named presets, so Ultra maps to `very_high` and
     * Lossless to `ultra` (its highest QP quality); GSR has no literal lossless
     * preset.
     */
    readonly property var qualityPreset: ({
        medium: "medium",
        high: "high",
        ultra: "very_high",
        lossless: "ultra"
    })

    readonly property int fps: Shell.Recorder.recFps
    readonly property string quality: {
        for (var k in qualityPreset) {
            if (qualityPreset[k] === Shell.Recorder.recQuality)
                return k;
        }
        return "high";
    }
    readonly property bool captureCursor: Shell.Recorder.recCursor
    function setFps(v) {
        Shell.Recorder.setSetting("fps", v);
    }
    function setQuality(v) {
        Shell.Recorder.setSetting("quality", qualityPreset[v] || "high");
    }
    function setCaptureCursor(v) {
        Shell.Recorder.setSetting("cursor", v ? "true" : "false");
    }

    property bool micOn: Flags.recordMic
    onMicOnChanged: Flags.recordMic = micOn
    property bool desktopOn: Flags.recordDesktop
    onDesktopOnChanged: Flags.recordDesktop = desktopOn

    // seconds recorded so far, pauses left out
    readonly property int elapsedSec: Shell.Recorder.elapsedSec

    readonly property bool recording: Shell.Recorder.active
    property bool recorderOpen: false
    property var recent: []
    readonly property int recentCount: recent.length

    /**
     * Pre-roll countdown, owned here rather than in the surface so the quick-record
     * keybind flow gets it for free with no surface open. `beginCountdown(token)`
     * runs after any target resolves; at zero the recorder starts. `pendingTarget`
     * holds the resolved capture token across the tick-down. `counting` gates the
     * countdown UI in both the surface action bar and the standalone top toast.
     */
    property int countdown: 0
    readonly property bool counting: countdown > 0
    property string pendingTarget: ""

    /**
     * Standalone quick-capture state, read by both pills. `quickMon` is the focused
     * monitor's connector name the keybind targeted, so only that pill renders the
     * chooser and the countdown toast. `quickChoosing` shows the source chooser;
     * `quickScreenChoosing` the monitor sub-choice. The recorder surface stays out
     * of this entirely.
     */
    property bool quickChoosing: false
    property bool quickScreenChoosing: false
    property string quickMon: ""

    signal targetReady(string token)
    signal targetAborted()

    /**
     * Run the pre-roll for a freshly resolved capture token. Zero countdown starts
     * the capture at once; otherwise the token is parked and the timer ticks it
     * down to the start. Fired from this singleton's own `targetReady`, so every
     * caller, the recorder surface or the quick-record keybind, counts down the
     * same way.
     */
    function beginCountdown(token) {
        pendingTarget = token;
        var n = Flags.recordCountdown;
        if (n > 0) {
            countdown = n;
            cdTimer.restart();
        } else {
            countdown = 0;
            cdTimer.stop();
            start(token);
            pendingTarget = "";
        }
    }

    /**
     * Abort an in-flight pre-roll: stop the timer, clear the countdown and the
     * parked token. Used by a cancelled pick and the surface's tap-to-cancel.
     */
    function cancel() {
        cdTimer.stop();
        countdown = 0;
        pendingTarget = "";
    }

    Timer {
        id: cdTimer
        interval: 1000
        repeat: true
        running: Runtime.barUsers > 0 && (false)
        onTriggered: {
            root.countdown -= 1;
            if (root.countdown <= 0) {
                cdTimer.stop();
                root.start(root.pendingTarget);
                root.pendingTarget = "";
            }
        }
    }

    Connections {
        target: root
        function onTargetReady(token) {
            root.beginCountdown(token);
        }
        function onTargetAborted() {
            root.cancel();
        }
    }

    // a finished capture lands in the folder, so the recent list re-reads
    onRecordingChanged: {
        if (recording) {
            cancel();
            quickChoosing = false;
            quickScreenChoosing = false;
        } else {
            Qt.callLater(refreshRecent);
        }
    }

    /**
     * Connected monitors as `{ name, w, h, label }` for the Screen sub-chooser.
     * The recorder records a monitor by its connector name, so the chooser
     * passes the chosen `name` straight into `prepareScreen()`. A single screen
     * needs no chooser; the surface uses the lone entry directly.
     */
    readonly property var monitors: {
        var out = [];
        var sc = Quickshell.screens;
        for (var i = 0; i < sc.length; i++) {
            var s = sc[i];
            out.push({ name: s.name, w: s.width, h: s.height, label: s.name + " · " + s.width + "×" + s.height });
        }
        return out;
    }

    readonly property string hintPath: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ricelin-slurp-hints"

    FileView {
        id: hintFile
        path: root.hintPath
        blockLoading: true
        printErrors: false
        atomicWrites: true
    }

    /**
     * True while a recording is live or a region/window picker is still up, so
     * the surface and the resolvers never stack a second pick on a busy backend.
     */
    readonly property bool picking: windowProc.running
    readonly property bool busy: recording || picking

    /**
     * Resolve a whole-screen target synchronously to a monitor connector name
     * (or `screen` when none was passed) and announce it. No picker runs; the
     * surface chose the screen at leisure already, so the countdown follows.
     */
    function prepareScreen(name) {
        if (busy)
            return;
        targetReady(name && name.length > 0 ? name : "screen");
    }

    /**
     * Feed the live window rectangles to `slurp` so the user picks at leisure
     * with nothing recording yet: clicking a window snaps to that window,
     * dragging draws a freeform region (one combined Window / Region pick, like a
     * screenshot tool). Announces the chosen `WxH+X+Y` geometry, or aborts on
     * cancel / non-zero exit (the user pressed Escape).
     */
    function prepareWindow() {
        if (busy)
            return;
        // No per-window rectangles to hint with: the pick is the freeform region.
        hintFile.setText(Wm.caps.windowGeometry === true ? root.windowHints() + "\n" : "");
        windowProc.running = true;
    }

    /**
     * Ryoku record arguments for a resolved capture token: a `WxH+X+Y` box is a
     * region, `screen` the whole desktop, anything else a monitor name.
     */
    function startArgs(captureToken) {
        var args;
        if (/^\d+x\d+\+-?\d+\+-?\d+$/.test(captureToken))
            args = ["--region", "--geometry", captureToken];
        else if (!captureToken || captureToken === "screen")
            args = ["--fullscreen"];
        else
            args = ["--monitor", captureToken];
        if (desktopOn)
            args.push("--with-desktop-audio");
        if (micOn)
            args.push("--with-microphone-audio");
        return args;
    }

    // Begin recording the already-resolved capture token through Ryoku's recorder.
    function start(captureToken) {
        if (recording)
            return;
        Shell.Recorder.start(startArgs(captureToken));
    }

    function stop() {
        Shell.Recorder.stop();
    }

    /**
     * Re-read the recent list, regenerating any missing cover thumbnails first.
     * ffmpeg extracts a frame per clip into the cache dir
     * (skipping clips whose thumb already exists) and only then does
     * the list land, so filmstrip delegates never bind to a not-yet-written jpg;
     * a thumb run already in flight is left to finish rather than stacked.
     */
    function refreshRecent() {
        if (thumbProc.running)
            return;
        thumbProc.running = true;
    }

    /**
     * Hide every current clip from the recent list without touching the files:
     * the newest clip's mtime is parked as a persisted watermark and the list is
     * emptied, so refreshes filter out anything at or before it while later
     * recordings still surface. The clips stay on disk in the save folder.
     */
    function clearRecent() {
        var newest = 0;
        for (var i = 0; i < recent.length; i++)
            newest = Math.max(newest, recent[i].mtime);
        Flags.recordClearedBefore = newest;
        recent = [];
    }

    function openFile(path) {
        openProc.command = ["xdg-open", path];
        openProc.running = true;
    }

    function openDir() {
        openProc.command = ["xdg-open", outDir];
        openProc.running = true;
    }

    /**
     * Run a native folder picker (kdialog, else zenity) seeded at the current
     * directory and hand the chosen path to Ryoku's recording settings, so the
     * recorder, the displayed path, the Open action and the recent list all
     * follow it. A cancelled pick prints nothing and leaves the directory
     * unchanged.
     */
    function pickDir() {
        pickProc.command = ["sh", "-c",
            "d=\"$1\"; if command -v kdialog >/dev/null 2>&1; then kdialog --getexistingdirectory \"$d\"; else zenity --file-selection --directory --filename=\"$d/\"; fi",
            "_", outDir];
        pickProc.running = true;
    }

    Process {
        id: openProc
    }

    Process {
        id: pickProc
        stdout: StdioCollector {
            onStreamFinished: {
                var dir = this.text.trim();
                if (dir.length > 0)
                    Bus.call("record.settings", { settings: { directory: dir } });
            }
        }
    }

    /**
     * Combined Window / Region picker: feeds each live window's current
     * rectangle to `slurp`, so clicking a window snaps to its `WxH+X+Y` geometry
     * while dragging draws a freeform region. The rectangle is captured
     * statically, so a window moved or resized after the pick is not followed.
     * Empty pick or non-zero exit (Escape) aborts.
     */
    Process {
        id: windowProc
        command: ["sh", "-c", "slurp -f \"%wx%h+%x+%y\" < \"" + root.hintPath + "\""]
        stdout: StdioCollector {
            onStreamFinished: {
                var geom = this.text.trim();
                if (geom.length > 0)
                    root.targetReady(geom);
                else
                    root.targetAborted();
            }
        }
        onExited: function(exitCode) {
            if (exitCode !== 0)
                root.targetAborted();
        }
    }

    Process {
        id: thumbProc
        command: ["sh", "-c", root.thumbCmd, "ricelin", root.outDir, root.thumbDir]
        onExited: listProc.running = true
    }

    Process {
        id: listProc
        command: ["sh", "-c",
            "d=\"$1\"; [ -d \"$d\" ] || exit 0; find \"$d\" -maxdepth 1 -type f \\( -name 'recording_*.mp4' -o -name 'recording_*.mkv' -o -name 'recording_*.webm' \\) ! -name '*.discord.*' -printf '%T@\\t%s\\t%p\\n' | sort -rn | head -n 40",
            "_", root.outDir]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = this.text.split("\n");
                var out = [];
                for (var i = 0; i < lines.length; i++) {
                    var cols = lines[i].split("\t");
                    if (cols.length < 3)
                        continue;
                    var mtime = parseFloat(cols[0]);
                    if (mtime <= Flags.recordClearedBefore)
                        continue;
                    var path = cols[2];
                    var name = path.substring(path.lastIndexOf("/") + 1);
                    out.push({
                        path: path,
                        name: name,
                        mtime: mtime,
                        sizeLabel: root.humanSize(parseFloat(cols[1])),
                        thumb: root.thumbDir + name.replace(/\.[^.]+$/, "") + ".jpg"
                    });
                }
                root.recent = out;
            }
        }
    }

    function humanSize(bytes) {
        if (bytes >= 1073741824)
            return (bytes / 1073741824).toFixed(1) + " GB";
        if (bytes >= 1048576)
            return Math.round(bytes / 1048576) + " MB";
        if (bytes >= 1024)
            return Math.round(bytes / 1024) + " KB";
        return bytes + " B";
    }

    Component.onCompleted: refreshRecent()
}
