import QtQuick
import "../../../kit"

// A resource capsule: greyed zeros, then the number, with the icon overhanging the right end.
Item {
    id: root
    property string icon: ""
    property int value: 0
    property color tone: Look.voltA
    property bool hot: false
    signal clicked()
    signal scrolled(int d)
    implicitWidth: Look.px(82); implicitHeight: Look.px(30)
    Accessible.role: Accessible.StaticText; Accessible.name: icon + " " + value
    Capsule { anchors.fill: parent; anchors.rightMargin: Look.px(8); rim: Look.px(2.5); rimColor: press.hot ? Look.rimHi : Look.rim; fill: Look.panel; dotted: true }
    Count { x: Look.px(13); anchors.verticalCenter: parent.verticalCenter; digits: 3; size: 19; value: root.value; color: root.hot ? Look.orange : Look.paper }
    Rectangle {
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width: Look.px(32); height: width; radius: width / 2; color: "#0a0a0a"
        Rectangle { anchors.fill: parent; anchors.margins: Look.px(2.5); radius: width / 2; color: root.hot ? Look.danger : root.tone }
        Icon { anchors.centerIn: parent; name: root.icon; size: 18; color: Look.readable(parent.children[0].color) }
    }
    Press { id: press; anchors.fill: parent; onActed: root.clicked(); onWheel: w => root.scrolled(w.angleDelta.y > 0 ? 1 : -1) }
}
