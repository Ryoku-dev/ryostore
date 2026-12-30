import QtQuick

// A clock for one ornament, running while it is wanted and seen.
Item {
    id: root

    property bool want: true
    property real t: 7

    FrameAnimation {
        running: root.want && root.visible
        onTriggered: root.t += Math.min(0.1, frameTime)
    }
}
