pragma Singleton
import QtQuick
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/Recorder.qml. Upstream watches the pid and
// time files record_ctl.sh writes in /tmp; here the state and both actions are
// Ryoku's recorder, so upstream's pages and bar button call it unchanged.
QtObject {
    id: root
    readonly property bool isRecording: Ryoku.Recorder.active
    readonly property string recordTime: isRecording ? Ryoku.Recorder.elapsedText : ""
    readonly property bool actionBusy: false
    readonly property string actionError: ""

    function startRecording(mode, target, sourceId) {
        RyokuBridge.recordStart(mode)
        return true
    }
    function toggleOrStop() {
        RyokuBridge.recordToggle(RyokuBridge.focusedScreen())
        return true
    }
    onIsRecordingChanged: SoundEffects.play(isRecording ? "recorder.start" : "recorder.stop")
}
