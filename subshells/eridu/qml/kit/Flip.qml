import QtQuick

// ON / OFF: a capsule well with a knurled knob.
Item {
    id: root
    property bool on: false
    property string label: ""
    signal toggled(bool on)
    implicitWidth: Look.px(96); implicitHeight: Look.px(38)
    activeFocusOnTab: true
    Keys.forwardTo: press
    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checked: on
    Accessible.onToggleAction: root.toggled(!root.on)
    Capsule {
        anchors.fill: parent
        rim: Look.px(4)
        rimColor: root.activeFocus ? Look.volt : press.hot ? Look.rimHi : Look.rim
        fill: root.on ? Look.voltA : Look.shell
    }
    Say {
        voice: "act"; size: 15
        text: root.on ? "ON" : "OFF"
        color: root.on ? Look.onVolt : Look.mute
        anchors.verticalCenter: parent.verticalCenter
        x: root.on ? Look.px(16) : root.width - width - Look.px(15)
    }
    Rectangle {
        width: Look.px(26); height: width; radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.on ? root.width - width - Look.px(6) : Look.px(6)
        color: Look.steel
        border.width: Look.px(3); border.color: Look.dark ? "#1b1b1b" : Look.rimHi
        Behavior on x { NumberAnimation { duration: Look.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
        Row {
            anchors.centerIn: parent; spacing: Look.px(2)
            Repeater { model: 3; Rectangle { width: Look.px(1.6); height: Look.px(9); color: Look.dark ? "#3a3a3a" : "#ffffff" } }
        }
    }
    Press { id: press; anchors.fill: parent; focus: true; onActed: root.toggled(!root.on) }
}
