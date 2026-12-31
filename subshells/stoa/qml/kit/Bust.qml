import QtQuick

// A head printed up to a value: what is used is black and white, what is free is a shadow.
Item {
    id: root
    property string art: "philosopher"
    property string label: ""
    property string note: ""
    property real value: 0
    property bool hot: value > 0.88
    property real shown: value
    Behavior on shown { NumberAnimation { duration: Look.ms(700); easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.StaticText; Accessible.name: label + " " + Math.round(value * 100) + "%"
    Etching { id: head; anchors { left: parent.left; right: parent.right; top: parent.top; bottom: foot.top; bottomMargin: Look.px(4) } source: Look.art(root.art); whole: true; how: "grain"; part: root.shown; light: root.hot ? "#E0302F" : Look.stone }
    Rectangle { visible: head.status === Image.Ready; y: head.y + head.height * (1 - root.shown); width: parent.width; height: 1; color: root.hot ? Look.red : Look.paper }
    Item {
        id: foot
        width: parent.width; height: Look.px(34); anchors.bottom: parent.bottom
        Say { voice: "gothic"; size: 32; text: Math.round(root.value * 100); color: root.hot ? "#E0302F" : Look.paper; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            Say { anchors.right: parent.right; voice: "micro"; size: 9.5; color: Look.paper; text: root.label }
            Say { anchors.right: parent.right; voice: "micro"; size: 8.5; text: root.note; visible: text !== "" }
        }
    }
}
