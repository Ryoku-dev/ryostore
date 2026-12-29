import QtQuick

// A square icon button: hover is a surface step, press a small scale down.
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property bool active: false
    property real iconSize: 18
    property color iconColor: root.active ? Theme.accent : Theme.text2

    signal clicked

    implicitWidth: 32
    implicitHeight: 32
    radius: Theme.rBtn
    color: mouse.pressed ? Theme.pressed : ((mouse.containsMouse || root.active) ? Theme.hover : "transparent")
    border.width: root.activeFocus ? 2 : 0
    border.color: Theme.accent
    scale: mouse.pressed ? 0.97 : 1

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    Behavior on color {
        ColorAnimation {
            duration: Theme.fast
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Theme.fast
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curve
        }
    }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.iconColor
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
