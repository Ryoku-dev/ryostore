import QtQuick
import "../../../kit"

// A grey group caption with a thin rule after it.
Item {
    id: root
    property string text: ""
    height: Look.px(16); implicitHeight: height
    Say { id: word; voice: "micro"; size: 12; text: root.text; anchors.verticalCenter: parent.verticalCenter }
    Rectangle { anchors { left: word.right; leftMargin: Look.px(10); right: parent.right; verticalCenter: parent.verticalCenter } height: Look.px(2); radius: 1; color: Look.shell }
}
