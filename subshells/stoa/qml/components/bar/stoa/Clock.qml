import QtQuick
import Quickshell
import "../../../kit"

Item {
    id: root
    signal clicked()
    width: row.width
    Accessible.role: Accessible.Button; Accessible.name: Prefs.hhmm(clock.date); Accessible.onPressAction: root.clicked()
    SystemClock { id: clock; precision: Prefs.seconds ? SystemClock.Seconds : SystemClock.Minutes }
    Row {
        id: row
        height: parent.height; spacing: Look.px(8)
        Say { anchors.verticalCenter: parent.verticalCenter; voice: "micro"; text: Qt.formatDateTime(clock.date, "ddd d MMM") }
        Say { anchors.verticalCenter: parent.verticalCenter; voice: "gothic"; size: 24; text: Prefs.hhmm(clock.date) + (Prefs.seconds ? Qt.formatTime(clock.date, ":ss") : ""); elide: Text.ElideNone }
    }
    Scrawl { kind: "line"; on: press.containsMouse; width: parent.width; height: Look.px(6); anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(2); span: 220; thick: Look.px(1.8); seed: 5 }
    Press { id: press; anchors.fill: parent; onActed: root.clicked() }
}
