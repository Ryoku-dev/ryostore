import QtQuick
import "../../../kit"

// A sign and twelve hairlines that stand as high as the value.
Item {
    id: root
    property string icon: ""
    property string label: ""
    property real value: 0
    property bool hot: false
    property bool off: false
    signal clicked()
    signal rolled(int by)
    width: row.width
    Accessible.role: Accessible.StaticText; Accessible.name: label + " " + Math.round(value * 100)
    Row {
        id: row
        height: parent.height; spacing: Look.px(6)
        Icon { name: root.icon; size: 16; color: root.hot ? "#E0302F" : root.off ? Look.dim : Look.paper; anchors.verticalCenter: parent.verticalCenter }
        Row {
            spacing: Look.px(2); anchors.verticalCenter: parent.verticalCenter; height: Look.px(14)
            Repeater { model: 12; Rectangle { required property int index; readonly property bool on: !root.off && index < Math.round(root.value * 12); width: Math.max(1, Look.px(1.5)); height: on ? parent.height : Look.px(5); anchors.bottom: parent.bottom; color: on ? root.hot ? Look.red : Look.paper : Look.line; Behavior on height { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } } } }
        }
        Say { visible: press.containsMouse; voice: "gothic"; size: 18; text: Math.round(root.value * 100); anchors.verticalCenter: parent.verticalCenter }
    }
    Press { id: press; anchors.fill: parent; onActed: root.clicked() }
    Roll { onRolled: by => root.rolled(by) }
}
