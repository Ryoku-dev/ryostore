import QtQuick

// A settings row: a full capsule with the words left and the control in a well at the right.
Item {
    id: root
    property string label: ""
    property string note: ""
    default property alias control: well.data
    implicitHeight: Look.px(note ? 66 : 58)
    implicitWidth: Look.px(620)
    Rectangle { anchors.fill: parent; radius: height / 2; color: hov.hovered ? Look.blend(Look.shell, Look.paper, 0.05) : Look.shell }
    HoverHandler { id: hov }
    Column {
        anchors { left: parent.left; leftMargin: Look.px(28); right: well.left; rightMargin: Look.px(16); verticalCenter: parent.verticalCenter }
        Say { width: parent.width; size: 17; font.weight: Font.Bold; text: root.label }
        Say { width: parent.width; visible: root.note !== ""; size: 12; font.weight: Font.Medium; color: Look.steel; text: root.note }
    }
    Row { id: well; spacing: Look.px(8); anchors { right: parent.right; rightMargin: Look.px(9); verticalCenter: parent.verticalCenter } }
}
