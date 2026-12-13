pragma Singleton
import QtQuick
import shell.services as Ryoku

// Ryoku adapter for upstream services/Recorder.qml. Upstream watches the pid and
// time files record_ctl.sh writes in /tmp; here the state is Ryoku's recorder.
QtObject {
    id: root
    readonly property bool isRecording: Ryoku.Recorder.active
    readonly property string recordTime: isRecording ? Ryoku.Recorder.elapsedText : ""
}
