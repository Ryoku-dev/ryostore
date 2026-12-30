import QtQuick
import "../kit"

// Who is on stage. The buttons slide out while the pointer is near.
Item {
    id: root
    property bool open: false
    signal switchAsked()
    signal helloAsked()
    signal poseAsked()
    signal lockAsked()
    implicitHeight: Look.px(58)
    Capsule {
        id: cap
        height: parent.height
        width: root.open ? root.width : Math.min(root.width, names.implicitWidth + Look.px(84))
        rim: Look.px(5); dotted: true
        rimColor: root.open ? Look.voltA : Look.rim
        Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
        Rectangle {
            x: Look.px(6); width: Look.px(40); height: width; radius: width / 2; anchors.verticalCenter: parent.verticalCenter
            color: Look.shell
            Element { anchors.centerIn: parent; kind: Agents.current.element; size: 24 }
        }
        Column {
            id: names
            x: Look.px(56); anchors.verticalCenter: parent.verticalCenter; spacing: -Look.px(3)
            Say { voice: "title"; size: 20; font.weight: Font.ExtraBold; text: Agents.current.name }
            Say { voice: "micro"; size: 13; text: Agents.current.faction; color: Look.steel; elide: Text.ElideRight; width: root.open ? Math.min(implicitWidth, dials.x - names.x - Look.px(4)) : implicitWidth }
        }
        Row {
            id: dials
            anchors { right: parent.right; rightMargin: Look.px(5); verticalCenter: parent.verticalCenter }
            spacing: Look.px(4)
            opacity: root.open ? 1 : 0; visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Look.snap } }
            Dial { size: 38; icon: "waving_hand"; tip: "Say hello"; onClicked: root.helloAsked() }
            Dial { size: 38; icon: Prefs.pose === "full" ? "zoom_in" : "zoom_out"; tip: "Closer or further"; onClicked: root.poseAsked() }
            Dial { size: 38; icon: Prefs.inside ? "lock" : "lock_open"; tip: "Keep off the windows"; on: Prefs.inside; onClicked: root.lockAsked() }
            Dial { size: 38; icon: "swap_horiz"; tip: "Change agent"; on: true; onClicked: root.switchAsked() }
        }
    }
}
