import QtQuick
import QtQuick.Controls

Button {
    id: root
    required property var colors
    property bool selected: false
    property bool motion: true
    property string hint: ""
    property bool tooltipEnabled: true
    implicitWidth: 44
    implicitHeight: 40
    padding: 0
    hoverEnabled: true
    Accessible.name: hint
    background: Rectangle {
        radius: 4
        color: root.down ? Qt.alpha(root.colors.ink,0.10) : root.hovered ? Qt.alpha(root.colors.ink,0.065) : root.selected ? Qt.alpha(root.colors.ink,0.045) : "transparent"
        border.width: root.visualFocus ? 1 : 0
        border.color: root.colors.accent
        Behavior on color { enabled: root.motion; ColorAnimation { duration: 80 } }
    }
    contentItem: Item {}
    ToolTip {
        visible: root.tooltipEnabled && root.hovered && !root.down && !!root.hint
        delay: 700
        text: root.hint
        font.family: root.colors.font
        font.pixelSize: 12
        padding: 8
        y: -height-6
        background: Rectangle { radius: 5; color: root.colors.panel; border.color: root.colors.border }
        contentItem: Text { text: root.hint; color: root.colors.ink; font.family: root.colors.font; font.pixelSize: 12 }
    }
}
