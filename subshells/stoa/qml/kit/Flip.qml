import QtQuick

// On and off as a box on a form: a cross drawn by hand.
Item {
    id: root
    property bool on: false
    property string label: ""
    signal toggled(bool v)
    implicitWidth: Look.px(26); implicitHeight: Look.px(26)
    activeFocusOnTab: true
    Keys.onReturnPressed: press.fire()
    Keys.onSpacePressed: press.fire()
    Accessible.role: Accessible.CheckBox; Accessible.name: label; Accessible.checked: on; Accessible.onToggleAction: root.toggled(!on)
    Rectangle { anchors.fill: parent; color: press.containsMouse ? Look.panel : "transparent"; border.width: root.activeFocus ? 2 : 1; border.color: root.activeFocus || root.on ? Look.paper : Look.dim }
    Scrawl { kind: "cross"; anchors.fill: parent; anchors.margins: -Look.px(3); thick: Look.px(3); on: root.on; hot: press.containsMouse; span: 260 }
    Press { id: press; anchors.fill: parent; onActed: root.toggled(!root.on) }
}
