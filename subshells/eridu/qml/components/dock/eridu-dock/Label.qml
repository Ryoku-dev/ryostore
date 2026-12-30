import QtQuick
import "../../../kit"

// The name that pops up over a tile.
Item {
    id: root
    property string text: ""
    property bool shown: false
    anchors.horizontalCenter: parent.horizontalCenter
    width: Math.min(words.implicitWidth, Look.px(240)) + Look.px(32); height: Look.px(36)
    y: -height - Look.px(shown ? 18 : 8)
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.7
    visible: opacity > 0.01
    z: 10
    Behavior on y { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
    Behavior on scale { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
    Behavior on opacity { NumberAnimation { duration: Look.snap } }
    Capsule { anchors.fill: parent; rim: Look.px(3) }
    Say { id: words; anchors.centerIn: parent; width: Math.min(implicitWidth, Look.px(240)); voice: "act"; size: 15; text: root.text }
}
