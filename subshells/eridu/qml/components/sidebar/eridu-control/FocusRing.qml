import QtQuick
import "../../../kit"

// Where the keyboard is.
Rectangle {
    property bool on: false
    anchors.fill: parent; anchors.margins: -Look.px(3)
    radius: height / 2; color: "transparent"
    border.width: on ? Look.px(3) : 0; border.color: Look.volt
}
