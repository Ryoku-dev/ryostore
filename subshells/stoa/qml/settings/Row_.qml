import QtQuick
import "../kit"

// One preference: what it is on the left, what it can be on the right.
Item {
    id: root
    property string label: ""
    property string note: ""
    default property alias control: side.data
    width: parent?.width ?? 0; height: Math.max(Look.px(58), words.height + Look.px(22))
    Column { id: words; anchors.verticalCenter: parent.verticalCenter; width: parent.width - side.width - Look.px(30)
        Say { width: parent.width; size: 16; weight: 600; text: root.label; wrapMode: Text.WordWrap }
        Say { width: parent.width; size: 12.5; color: Look.ash; visible: text !== ""; text: root.note; wrapMode: Text.WordWrap }
    }
    Row { id: side; anchors { right: parent.right; rightMargin: Look.px(10); verticalCenter: parent.verticalCenter } }
    Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: Look.line }
}
