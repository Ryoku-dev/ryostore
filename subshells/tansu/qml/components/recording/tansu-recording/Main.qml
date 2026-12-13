import QtQuick
import Quickshell
import "../../../modules/tansu/onScreenDisplay"

// Tansu's "● REC" pill (upstream RecordingIndicator) for Ryoku's recorder.
// Ryoku keeps the capture; the pill reads Ryoku's Recorder and its click stops
// it. Upstream's indicator already draws one pill per monitor, so only the
// entry Ryoku hosts on the first monitor builds it.
Item {
    id: root
    property var screen: null

    Loader {
        active: !!root.screen && Quickshell.screens.length > 0
            && root.screen.name === Quickshell.screens[0].name
        sourceComponent: RecordingIndicator {}
    }
}
