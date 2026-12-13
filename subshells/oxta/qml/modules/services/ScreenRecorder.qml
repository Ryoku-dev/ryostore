pragma Singleton

import QtQuick
import Quickshell
import shell.services as Ryoku

/**
 * Ryoku adapter for Ambxst's ScreenRecorder. Upstream drove gpu-screen-recorder
 * through the ambxst daemon. Ryoku Recorder owns recording (and its saved
 * notification): Ambxst's record tool (modules/tools/ScreenrecordTool.qml)
 * starts captures through startRecording(), and the state Ambxst's tools menu
 * and 0xta's recording part read comes from Recorder. Without 0xta's
 * recording part, handOff() opens Ryoku Capture's record target overlay.
 */
Singleton {
    id: root

    readonly property bool isRecording: Ryoku.Recorder.active
    readonly property string duration: Ryoku.Recorder.active ? Ryoku.Recorder.elapsedText : ""
    readonly property string lastError: Ryoku.Recorder.lastResult && !Ryoku.Recorder.lastResult.ok ? (Ryoku.Recorder.lastResult.reason || "") : ""
    readonly property string currentOutputFile: Ryoku.Recorder.lastResult ? (Ryoku.Recorder.lastResult.path || "") : ""
    readonly property bool canRecordDirectly: true
    readonly property string videosDir: (Quickshell.env("XDG_VIDEOS_DIR") || (Quickshell.env("HOME") + "/Videos")) + "/Recordings"

    // What 0xta's recording part draws beyond upstream's state: Ryoku's capture
    // can pause once it is live, takes a moment to save, and may count down first.
    readonly property bool live: Ryoku.Recorder.live
    readonly property bool paused: Ryoku.Recorder.paused
    readonly property bool stopping: Ryoku.Recorder.stopping
    readonly property bool countingDown: Ryoku.Recorder.countingDown
    readonly property int countdown: Ryoku.Recorder.countdownSec

    // Kept for callers; Ryoku Recorder needs no warm-up.
    function initialize() {
    }

    // Open Ryoku's record target overlay (the tools menu's "record" button).
    function handOff() {
        Ryoku.Capture.recordTarget("region", []);
    }

    // Ambxst's record tool: audio toggles plus a mode. region (also a clicked
    // window) is a WxH+X+Y box in layout coordinates, the box Ryoku's recorder
    // takes; screen is GSR's whole screen (`-w screen`, Ryoku's --fullscreen).
    // Ryoku records through its KMS capture and has no portal capture, so
    // portal opens Ryoku Capture's target picker, as the portal's own picker would.
    function startRecording(recordAudioOutput, recordAudioInput, mode, regionStr) {
        if (Ryoku.Recorder.active)
            return;
        const audio = [];
        if (recordAudioOutput === true)
            audio.push("--with-desktop-audio");
        if (recordAudioInput === true)
            audio.push("--with-microphone-audio");
        if (mode === "region" && regionStr)
            Ryoku.Recorder.start(["--region", "--geometry", regionStr].concat(audio));
        else if (mode === "screen")
            Ryoku.Recorder.start(["--fullscreen"].concat(audio));
        else if (mode === "portal")
            Ryoku.Capture.recordTarget("region", audio);
    }

    function togglePause() {
        Ryoku.Recorder.togglePause();
    }

    // Stops the capture, or cancels its countdown.
    function stopRecording() {
        Ryoku.Recorder.stop();
    }

    function toggleRecording() {
        if (Ryoku.Recorder.active)
            Ryoku.Recorder.stop();
        else
            root.handOff();
    }

    function openRecordingsFolder() {
        Quickshell.execDetached(["xdg-open", root.videosDir]);
    }
}
