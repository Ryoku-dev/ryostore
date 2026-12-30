import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../kit"

// The profile capsule. The level is the day of the month, the bar under the name is how much of today has gone.
Item {
    id: root
    signal clicked()
    implicitWidth: Look.px(206); implicitHeight: Look.px(42)
    Accessible.role: Accessible.Button; Accessible.name: "Control menu"; Accessible.onPressAction: root.clicked()
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Capsule { anchors.fill: parent; rim: Look.px(3); rimColor: press.hot ? Look.rimHi : Look.rim; fill: press.flash > 0 ? Look.volt : Look.panel; dotted: true }
    Rectangle {
        id: face
        width: Look.px(34); height: width; radius: width / 2; x: Look.px(4); anchors.verticalCenter: parent.verticalCenter
        color: Agents.accent
        Portrait { anchors.fill: parent; source: "file://" + Quickshell.env("HOME") + "/.face"; letter: Ryoku.Session.user.slice(0, 1).toUpperCase() }
    }
    Column {
        anchors { left: face.right; leftMargin: Look.px(9); right: lv.left; rightMargin: Look.px(8); verticalCenter: parent.verticalCenter }
        spacing: Look.px(2)
        Say { width: parent.width; voice: "act"; size: 14; text: Ryoku.Session.user }
        Rectangle {
            width: parent.width; height: Look.px(6); radius: height / 2; color: Look.shell
            Rectangle {
                width: Math.max(height, parent.width * (clock.hours * 60 + clock.minutes) / 1440); height: parent.height; radius: height / 2
                gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#3851BE" } GradientStop { position: 1; color: "#22B8D4" } }
            }
        }
    }
    Column {
        id: lv
        anchors { right: parent.right; rightMargin: Look.px(14); verticalCenter: parent.verticalCenter }
        spacing: -Look.px(6)
        Say { voice: "micro"; size: 10; text: "Lv."; anchors.horizontalCenter: parent.horizontalCenter }
        Say { voice: "stamp"; size: 25; text: String(clock.date.getDate()).padStart(2, "0") }
    }
    Press { id: press; anchors.fill: parent; onActed: root.clicked() }
}
