import QtQuick
import inir.modules.iris.style

// Three bars that say a song is moving. They step a few times a second, not every frame, and rest low when it stops.
Row {
    id: root
    property bool playing: false
    property color ink: IrisStyle.accent
    property real tall: Math.round(14 * IrisStyle.density)
    property int beat: 0
    readonly property var dance: [[0.4, 1, 0.6], [0.85, 0.5, 1], [0.55, 0.8, 0.35], [1, 0.45, 0.75], [0.35, 0.9, 0.95], [0.7, 0.6, 0.45]]
    spacing: Math.max(2, Math.round(2.5 * IrisStyle.density))
    height: root.tall
    Timer {
        interval: 260
        repeat: true
        running: root.playing && root.visible && IrisStyle.motionEnabled
        onTriggered: root.beat = (root.beat + 1) % root.dance.length
    }
    Repeater {
        model: 3
        Rectangle {
            required property int index
            anchors.bottom: parent.bottom
            width: Math.max(2, Math.round(3 * IrisStyle.density))
            height: Math.round(root.tall * (root.playing ? root.dance[root.beat][index] : 0.24))
            radius: width / 2
            color: root.ink
            Behavior on height { NumberAnimation { duration: IrisStyle.duration(240); easing.type: Easing.InOutSine } }
        }
    }
}
