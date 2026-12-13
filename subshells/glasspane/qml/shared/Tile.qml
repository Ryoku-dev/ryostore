import QtQuick
import QtQuick.Controls
Button {
    id: root
    required property var colors
    property string glyph: ""
    property bool selected: false
    property string hint: ""
    property bool compact: false
    implicitHeight: 34
    implicitWidth: Math.max(40,(glyph ? 24 : 0)+text.length*7+16)
    padding: 0
    hoverEnabled: true
    Accessible.name: hint || text
    background: Rectangle {
        radius: 4
        color: root.selected ? root.colors.selected : root.down || root.hovered || root.visualFocus ? root.colors.hover : "transparent"
        border.color: root.visualFocus ? root.colors.accent : "transparent"
    }
    contentItem: Item {
        Row {
            anchors.centerIn: parent
            spacing: 6
            Glyph { visible: !!root.glyph; text: root.glyph; font.pixelSize: 18; color: root.colors.ink; anchors.verticalCenter: parent.verticalCenter }
            Text { visible: !!root.text; text: root.text; font.family: root.colors.font; font.pixelSize: 12; color: root.colors.ink; anchors.verticalCenter: parent.verticalCenter }
        }
    }
    ToolTip.visible: hovered && hint.length>0
    ToolTip.delay: 700
    ToolTip.text: hint
}
