import QtQuick

// The black stat pill: label left, value right, orange when it matters.
Item {
    id: root
    property string label: ""
    property string value: ""
    property string icon: ""
    property bool marked: false
    property real part: -1          // 0..1 draws a thin fill behind the words
    property color tone: Look.steel
    implicitHeight: Look.px(34); implicitWidth: Look.px(230)
    Rectangle { anchors.fill: parent; radius: height / 2; color: Look.void_; border.width: 1; border.color: Look.panel }
    Rectangle {
        visible: root.part >= 0
        height: Look.px(3); radius: height / 2; color: root.marked ? Look.orange : root.tone
        x: Look.px(16); anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(3)
        width: (parent.width - Look.px(32)) * Math.max(0, Math.min(1, root.part))
        Behavior on width { NumberAnimation { duration: Look.ms(500); easing.type: Easing.OutCubic } }
    }
    Icon { id: g; visible: root.icon !== ""; name: root.icon; size: 17; x: Look.px(12); anchors.verticalCenter: parent.verticalCenter; color: root.marked ? Look.orange : Look.steel }
    Say {
        x: g.visible ? g.x + g.width + Look.px(8) : Look.px(16); size: 14
        width: parent.width - x - val.implicitWidth - Look.px(22)
        anchors.verticalCenter: parent.verticalCenter
        text: root.label; color: root.marked ? Look.orange : Look.steel
    }
    Say { id: val; size: 15; anchors { right: parent.right; rightMargin: Look.px(16); verticalCenter: parent.verticalCenter } text: root.value; color: root.marked ? Look.orange : Look.paper; font.weight: Font.Bold }
}
