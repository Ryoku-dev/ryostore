import QtQuick
import Quickshell.Wayland

// A window's own picture. The compositor is asked for one frame; it moves
// only while `live`. Where a compositor gives none, `there` stays false.
Item {
    id: root

    property var window: null
    property bool live: false
    readonly property bool there: view.hasContent
    readonly property real ratio: view.hasContent && view.sourceSize.height > 0 ? view.sourceSize.width / view.sourceSize.height : 0

    // The page is shown again with the picture of last time.
    property int looks: 0
    onLooksChanged: if (view.hasContent && !root.live)
        view.captureFrame()

    ScreencopyView {
        id: view
        readonly property real shape: root.ratio || 1.6
        anchors.centerIn: parent
        width: Math.min(root.width, root.height * view.shape)
        height: Math.min(root.height, root.width / view.shape)
        captureSource: root.window
        live: root.live
    }
}
