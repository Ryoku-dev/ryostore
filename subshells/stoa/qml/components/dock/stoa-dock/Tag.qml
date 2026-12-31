import QtQuick
import "../../../kit"

// The name over a key.
Rectangle {
    id: root
    property string text: ""
    property bool shown: false
    width: word.implicitWidth + Look.px(16); height: Look.px(24)
    anchors.horizontalCenter: parent.horizontalCenter
    y: -height - Look.px(shown ? 12 : 4); opacity: shown ? 1 : 0; visible: opacity > 0.01
    color: Look.paper
    Behavior on y { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
    Behavior on opacity { NumberAnimation { duration: Look.snap } }
    Say { id: word; anchors.centerIn: parent; voice: "gothic"; size: 17; text: root.text; color: Look.ground; elide: Text.ElideNone }
}
