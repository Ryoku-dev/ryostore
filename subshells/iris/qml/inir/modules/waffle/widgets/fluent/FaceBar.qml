import QtQuick
import inir.modules.waffle.looks

// A level on a face, in the face's inks. With `seekable` the hand picks a point on it, as NSlider's knob does: the run
// follows the hand and `picked` says where (0 to 1) once it lets go; the arrow keys step it.
Item {
    id: root

    property real level: 0
    property real start: 0
    required property color tint
    required property color foreground
    property bool animated: true
    property bool seekable: false
    property string name: ""
    signal picked(real share)

    property real heldShare: 0
    property bool held: false
    readonly property bool engaged: root.seekable && (hand.containsMouse || hand.pressed || root.activeFocus)
    readonly property real shown: root.held ? root.heldShare : Number.isFinite(root.level) ? Math.max(0, Math.min(1, root.level)) : 0
    readonly property real origin: Number.isFinite(root.start) ? Math.min(root.shown, Math.max(0, Math.min(1, root.start))) : 0
    readonly property real thickness: root.engaged ? Math.round(root.height * 1.6) : root.height
    readonly property real radius: Math.max(0, Math.min(width, root.thickness) / 2)
    readonly property real leading: Math.round(width * origin)
    property real painted: shown
    readonly property real trailing: Math.round(width * Math.max(origin, Math.min(1, painted)))
    Behavior on painted {
        enabled: root.animated && root.visible && !root.held
        NumberAnimation { duration: Looks.effectiveDuration(180); easing.type: Easing.OutCubic }
    }

    implicitHeight: Looks.dp(6)
    activeFocusOnTab: activeFocus || root.seekable
    Accessible.role: root.seekable ? Accessible.Slider : Accessible.ProgressBar
    Accessible.name: root.name
    Keys.onLeftPressed: if (root.seekable) root.picked(Math.max(0, Math.min(1, root.shown - 0.05)))
    Keys.onRightPressed: if (root.seekable) root.picked(Math.max(0, Math.min(1, root.shown + 0.05)))

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.thickness
        radius: root.radius
        color: Qt.alpha(root.foreground, root.engaged ? 0.2 : 0.14)
        Behavior on height { NumberAnimation { duration: Looks.effectiveDuration(100); easing.type: Easing.OutCubic } }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: root.leading
        width: Math.max(0, Math.min(root.width - x, root.trailing - x))
        height: root.thickness
        radius: Math.min(width, height) / 2
        visible: width > 0 && height > 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(root.tint, root.tint.a * 0.65) }
            GradientStop { position: 1; color: root.tint }
        }
    }

    Rectangle {
        readonly property real size: Math.round(root.thickness * 2.4)
        visible: root.engaged
        x: Math.max(0, Math.min(root.width - width, root.trailing - width / 2))
        anchors.verticalCenter: parent.verticalCenter
        width: size
        height: size
        radius: size / 2
        color: root.foreground
        border.width: 1
        border.color: Qt.alpha(root.tint, 0.5)
    }

    MouseArea {
        id: hand
        anchors.fill: parent
        anchors.topMargin: -Looks.dp(8)
        anchors.bottomMargin: -Looks.dp(8)
        enabled: root.seekable
        hoverEnabled: root.seekable
        cursorShape: Qt.PointingHandCursor
        function follow(x: real): void { root.heldShare = Math.max(0, Math.min(1, x / Math.max(1, root.width))) }
        onPressed: event => { hand.follow(event.x); root.held = true }
        onPositionChanged: event => { if (hand.pressed) hand.follow(event.x) }
        onReleased: { root.picked(root.heldShare); root.held = false }
        onCanceled: root.held = false
    }
}
