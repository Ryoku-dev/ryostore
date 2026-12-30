import QtQuick
import Ryoku.Ui.Singletons
import "../../../kit"

// One app on the wall: a moulded tile; the chosen one gets the volt frame and its own colour.
Item {
    id: root
    property string name: ""
    property url icon: ""
    property color tone: Look.steel       // the category's foot bar
    property color field: Look.shell      // the chosen app's colour
    property bool chosen: false
    property int key: 0                   // Alt+number
    property real flash: 0
    signal picked()
    signal launched()
    z: chosen ? 2 : 0
    scale: (chosen ? 1.06 : hov.containsMouse ? 1.025 : 1) - 0.04 * press.flash
    Behavior on scale { NumberAnimation { duration: Look.snap; easing.type: Easing.OutBack } }
    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: root.launched()
    readonly property real lit: Math.max(press.flash, root.flash)

    Rectangle { anchors.fill: parent; radius: Look.px(18); color: Look.hair; antialiasing: true }
    Rectangle { anchors.fill: parent; anchors.margins: 1; radius: Look.px(17); antialiasing: true; color: root.chosen ? Look.volt : hov.containsMouse ? Look.rimHi : Look.rim }
    Rectangle { anchors.fill: parent; anchors.margins: Look.px(root.chosen ? 7 : 4); radius: Look.px(root.chosen ? 12 : 14); color: Look.hair; antialiasing: true }
    Rectangle {
        id: face
        anchors.fill: parent; anchors.margins: Look.px(root.chosen ? 8 : 5)
        radius: Look.px(root.chosen ? 11 : 13); antialiasing: true
        gradient: Gradient {
            GradientStop { position: 0; color: root.chosen ? Qt.lighter(root.field, 1.3) : Look.shell }
            GradientStop { position: 1; color: root.chosen ? Qt.darker(root.field, 1.5) : Look.panel }
        }
        Pattern { anchors.fill: parent; anchors.margins: Look.px(6); kind: root.chosen ? "hatch" : "dots"; strength: root.chosen ? 0.09 : 0.05 }
        Image {
            id: pic
            width: Math.round(parent.width * 0.4); height: width
            anchors.horizontalCenter: parent.horizontalCenter
            y: (parent.height - label.height - height) / 2 + Look.px(2)
            source: root.icon
            sourceSize: Qt.size(width * 2, height * 2)
            asynchronous: true; smooth: true; mipmap: true
            scale: root.chosen ? 1.12 : 1
            rotation: root.chosen ? -7 : 0
            Behavior on scale { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
            Behavior on rotation { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
        }
        Rectangle {
            id: label
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: Look.px(38)
            bottomLeftRadius: face.radius; bottomRightRadius: face.radius
            color: Look.alpha(Look.void_, root.chosen ? 0.92 : 0.7)
            Say {
                anchors { fill: parent; leftMargin: Look.px(10); rightMargin: Look.px(10); bottomMargin: Look.px(3) }
                horizontalAlignment: Text.AlignHCenter
                voice: "act"; size: 14
                text: root.name
                color: root.chosen ? Look.paper : Look.steel
            }
            Rectangle {
                height: Look.px(3); radius: height / 2; color: root.tone
                width: root.chosen ? parent.width * 0.62 : Look.px(26)
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(3) }
                Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
            }
        }
    }
    Say {
        visible: root.key > 0 && !root.chosen
        x: Look.px(14); y: Look.px(8)
        voice: "stamp"; size: 15; color: Look.mute; text: root.key
    }
    // the corner flag
    Item {
        visible: opacity > 0
        opacity: root.chosen ? 1 : 0
        width: Look.px(62); height: Look.px(26)
        x: parent.width - width + Look.px(9); y: -Look.px(9)
        rotation: 5
        scale: root.chosen ? 1 : 1.6
        Behavior on scale { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
        Slab { anchors.fill: parent; anchors.margins: -Look.px(2); lean: 0.3; radius: Look.px(7); color: Look.hair }
        Slab { anchors.fill: parent; lean: 0.3; radius: Look.px(6); color: Look.volt }
        Say { anchors.centerIn: parent; voice: "stamp"; size: 17; color: Look.onVolt; text: I18n.tr("GO!") }
    }
    Rectangle { anchors.fill: parent; radius: Look.px(18); color: Look.voltA; opacity: root.lit; visible: opacity > 0.01 }
    MouseArea {
        id: hov
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.RightButton
        onClicked: root.picked()
    }
    Press { id: press; anchors.fill: parent; onActed: root.launched() }
}
