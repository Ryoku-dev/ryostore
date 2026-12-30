import QtQuick
import Quickshell
import "../../../kit"

Item {
    id: root
    signal clicked()
    implicitWidth: row.implicitWidth + Look.px(30); implicitHeight: Look.px(40)
    Accessible.role: Accessible.Button; Accessible.name: Prefs.hhmm(clock.date); Accessible.onPressAction: root.clicked()
    SystemClock { id: clock; precision: Prefs.seconds ? SystemClock.Seconds : SystemClock.Minutes }
    Capsule { anchors.fill: parent; rim: Look.px(3); rimColor: press.hot ? Look.rimHi : Look.rim; fill: press.flash > 0 ? Look.volt : Look.void_ }
    Row {
        id: row
        anchors.centerIn: parent; spacing: Look.px(9)
        Say { voice: "digits"; size: 27; text: Prefs.hhmm(clock.date) }
        Column {
            anchors.verticalCenter: parent.verticalCenter; spacing: -Look.px(3)
            Say { voice: "micro"; size: 12; color: Look.voltA; text: Prefs.seconds ? ":" + Qt.formatDateTime(clock.date, "ss") : Qt.formatDateTime(clock.date, "ddd") }
            Say { voice: "micro"; size: 12; color: Look.steel; text: Qt.formatDateTime(clock.date, "d MMM") }
        }
    }
    Press { id: press; anchors.fill: parent; onActed: root.clicked() }
}
