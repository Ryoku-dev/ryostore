import QtQuick

// [x] on, [ ] off.
THand {
    id: root
    property bool on: false
    property string name: ""
    property bool focusable: true
    signal toggled()

    implicitWidth: Tui.cw * 3
    implicitHeight: Tui.ch
    activeFocusOnTab: activeFocus || root.focusable
    onClicked: root.toggled()
    Keys.onSpacePressed: root.toggled()
    Keys.onReturnPressed: root.toggled()
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.name
    Accessible.checked: root.on
    Accessible.onPressAction: root.toggled()
    Rectangle { anchors.centerIn: parent; width: Tui.cw * 3; height: Tui.ch; color: root.activeFocus ? Tui.cursorRow : root.over ? Tui.hover : "transparent" }
    TText {
        anchors.centerIn: parent
        say: root.on ? "[x]" : "[ ]"
        color: root.on ? Tui.accent : Tui.dim
        font.bold: root.on
    }
}
