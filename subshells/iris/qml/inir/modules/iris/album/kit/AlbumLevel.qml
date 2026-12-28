import QtQuick
import inir.modules.iris.style

// Music's line: a hair at rest, thick under the hand, and the hand anywhere on it. It holds where it was let go until the
// value it asked for comes back, so a song's position never jumps home for a second.
Item {
    id: root

    property real value: 0
    property bool seekable: true
    property color ink: IrisStyle.text
    property color track: IrisStyle.fillHover
    property real rest: Math.round(5 * IrisStyle.density)
    property real grown: Math.round(11 * IrisStyle.density)
    readonly property bool held: hand.pressed
    readonly property real shown: root.held || settle.running ? root.asked : Math.max(0, Math.min(1, root.value))
    property real asked: 0
    // While the hand moves (a level), and once when it lets go (a position).
    signal moved(real next)
    signal seeked(real next)

    implicitHeight: Math.round(22 * IrisStyle.density)
    Accessible.role: Accessible.Slider

    function at(x: real): real { return Math.max(0, Math.min(1, x / Math.max(1, root.width))) }

    Item {
        id: line
        property real thick: root.seekable && (hand.containsMouse || root.held || root.activeFocus) ? root.grown : root.rest
        Behavior on thick { NumberAnimation { duration: IrisStyle.duration(200); easing.type: Easing.OutCubic } }
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: Math.round(thick)
        Rectangle { anchors.fill: parent; radius: height / 2; color: root.track }
        Item {
            width: Math.round(root.shown * parent.width)
            height: parent.height
            clip: true
            Rectangle { width: line.width; height: line.height; radius: height / 2; color: root.ink; opacity: hand.containsMouse || root.held ? 1 : 0.86 }
        }
    }
    activeFocusOnTab: activeFocus || root.seekable
    Keys.onPressed: event => {
        const step = event.key === Qt.Key_Right || event.key === Qt.Key_Up ? 0.05 : event.key === Qt.Key_Left || event.key === Qt.Key_Down ? -0.05 : 0
        if (step === 0 || !root.seekable) return
        event.accepted = true
        root.asked = Math.max(0, Math.min(1, root.shown + step))
        settle.restart()
        root.moved(root.asked)
        root.seeked(root.asked)
    }
    Timer { id: settle; interval: 900 }
    MouseArea {
        id: hand
        anchors.fill: parent
        enabled: root.seekable
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => { root.asked = root.at(mouse.x); root.moved(root.asked) }
        onPositionChanged: mouse => { if (pressed) { root.asked = root.at(mouse.x); root.moved(root.asked) } }
        onReleased: { settle.restart(); root.seeked(root.asked) }
        onWheel: wheel => {
            const step = (wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x) / 120 * 0.04
            root.asked = Math.max(0, Math.min(1, root.shown + step))
            settle.restart()
            root.moved(root.asked)
            root.seeked(root.asked)
        }
    }
}
