import QtQuick

Item {
    id: root

    property real value: 0
    property bool indeterminate: false
    property color color: Lattice.accent
    property bool paused: false

    implicitWidth: Lattice.s(200)
    implicitHeight: Lattice.s(3)
    clip: true
    Accessible.role: Accessible.ProgressBar

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 1
        color: Lattice.strong
        opacity: root.indeterminate ? 0 : 0.6
    }
    LFill {
        visible: !root.indeterminate
        height: parent.height
        width: Math.round(parent.width * Lattice.clamp(root.value, 0, 1))
        tone: root.paused ? Lattice.caution : root.color
        Behavior on width { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutCubic } }
    }
    Rectangle {
        id: run
        visible: root.indeterminate
        height: parent.height
        radius: height / 2
        width: parent.width * 0.4
        color: root.color
        x: -width
        NumberAnimation on x {
            running: root.indeterminate && root.visible && Lattice.motion
            from: -run.width
            to: root.width
            duration: 1400
            loops: Animation.Infinite
            easing.type: Easing.InOutQuad
        }
    }
}
