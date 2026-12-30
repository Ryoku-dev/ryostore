import QtQuick
import "../kit"

// One spoken line, typed out, then gone.
Item {
    id: root
    property string who: ""
    property string text: ""
    property int typed: 0
    property bool on: false
    implicitHeight: on || fade.running ? box.height : 0
    function say(t) { root.text = t; root.typed = Look.still ? t.length : 0; root.on = !!t; hold.restart() }
    Timer { running: root.on && root.typed < root.text.length; interval: 28; repeat: true; onTriggered: root.typed++ }
    Timer { id: hold; interval: 5200; onTriggered: root.on = false }
    Item {
        id: box
        width: parent.width; height: Look.px(76)
        opacity: root.on ? 1 : 0
        scale: root.on ? 1 : 0.94
        transformOrigin: Item.BottomLeft
        Behavior on opacity { NumberAnimation { id: fade; duration: Look.quick } }
        Behavior on scale { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
        Rectangle { anchors.fill: parent; anchors.topMargin: Look.px(12); radius: Look.px(20); color: "#F2000000"; border.width: Look.px(3); border.color: Look.rim }
        Slab {
            x: Look.px(18); width: tag.implicitWidth + Look.px(26); height: Look.px(25); radius: Look.px(5); color: Look.voltA
            Say { id: tag; anchors.centerIn: parent; voice: "act"; size: 14; text: root.who; color: Look.onVolt }
        }
        Say {
            anchors { fill: parent; topMargin: Look.px(26); leftMargin: Look.px(20); rightMargin: Look.px(18); bottomMargin: Look.px(6) }
            size: 15; color: "#F4F4F4"; wrapMode: Text.WordWrap; maximumLineCount: 2; lineHeight: 0.95
            text: root.text.slice(0, root.typed)
        }
    }
}
