pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Ryoku adapter: Ryoku owns screen capture. A region screenshot raises Ryoku's own
// capture overlay (Ryoku.Capture), which saves / copies it as Ryoku Settings -> Screen
// capture says, and a region recording is Ryoku's recorder (Ryoku.Recorder), which tells
// about the saved file itself. This shell's own frozen-screen picker, its preview card and
// its grim / wf-recorder / tesseract scripts are not used: `open` stays false. Ryoku has no
// region OCR or image search, so those two actions do nothing.
//
//   ipc call tansu-region screenshot|save|record|recordSound|toggleRecord|stop
Singleton {
    id: root

    readonly property bool open: false
    property string action: "copy"
    property string focusScreen: ""

    // Where the docks along the bottom edge stand (Dock.qml reports itself with setDock()):
    // { "DP-1": { top, half } }, only for a dock that is showing.
    property var docks: ({})

    function setDock(screenName, top, half) {
        if (!screenName)
            return
        const cur = root.docks[screenName]
        if (top > 0 && cur && cur.top === top && cur.half === half)
            return
        if (!(top > 0) && !cur)
            return
        const next = Object.assign({}, root.docks)
        if (top > 0)
            next[screenName] = { top: top, half: half }
        else
            delete next[screenName]
        root.docks = next
    }

    readonly property var actions: [
        { id: "copy", icon: "content_copy", label: "Copy", keys: ["C"] },
        { id: "save", icon: "save", label: "Save", keys: ["S"] },
        { id: "record", icon: "videocam", label: "Record", keys: ["R"] },
        { id: "recordSound", icon: "mic", label: "Record with sound", keys: ["A"] }
    ]

    // The audio a "Record with sound" takes: Settings -> region.audio ("mic" = the
    // microphone, anything else = what you hear).
    function soundArgs() {
        return SettingsService.get("region.audio") === "mic"
            ? ["--with-microphone-audio"] : ["--with-desktop-audio"]
    }

    function show(act, screenName) {
        root.action = act
        root.focusScreen = screenName || ""
        if (act === "copy" || act === "save")
            Ryoku.Capture.shoot("region")
        else if (act === "record")
            Ryoku.Capture.recordTarget("region", [])
        else if (act === "recordSound")
            Ryoku.Capture.recordTarget("region", root.soundArgs())
    }

    function hide() {
        Ryoku.Capture.cancel()
    }

    // For a button inside a panel that is about to close: wait for it to be gone, so it
    // is not in the picture.
    property string laterAction: ""
    function showLater(act) {
        root.laterAction = act
        laterTimer.restart()
    }
    Timer {
        id: laterTimer
        interval: 700
        onTriggered: root.show(root.laterAction, "")
    }

    // ===== recording =====
    readonly property bool recording: Ryoku.Recorder.active

    function stopRecording() {
        if (Ryoku.Recorder.active)
            Ryoku.Recorder.stop()
    }

    IpcHandler {
        target: "tansu-region"

        function screenshot(): void { root.show("copy", "") }
        function save(): void { root.show("save", "") }
        function record(): void {
            if (root.recording) root.stopRecording()
            else root.show("record", "")
        }
        function recordSound(): void {
            if (root.recording) root.stopRecording()
            else root.show("recordSound", "")
        }
        function toggleRecord(): void {
            if (root.recording) root.stopRecording()
            else root.show("record", "")
        }
        function stop(): void { root.stopRecording() }
        function cancel(): void { root.hide() }
    }
}
