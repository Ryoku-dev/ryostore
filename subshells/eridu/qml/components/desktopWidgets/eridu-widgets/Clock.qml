import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../../../kit"

Plate {
    id: root
    readonly property bool secs: opts.seconds === true
    readonly property bool date: opts.date !== false
    implicitWidth: Look.px(secs ? 560 : 480); implicitHeight: Look.px(date ? 232 : 184)
    Accessible.role: Accessible.StaticText
    Accessible.name: Qt.locale().toString(clock.date, Locale.ShortFormat)

    SystemClock { id: clock; precision: root.secs ? SystemClock.Seconds : SystemClock.Minutes }

    Say {
        id: time
        voice: "stamp"; size: 148
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.date ? -Look.px(20) : (parent.height - height) / 2
        text: Prefs.hhmm(clock.date) + (root.secs ? Qt.formatTime(clock.date, ":ss") : "")
        elide: Text.ElideNone
    }
    Row {
        visible: root.date
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
        spacing: Look.px(10)
        Slab {
            width: day.implicitWidth + Look.px(30); height: Look.px(34); color: Look.voltA
            Say { id: day; voice: "act"; size: 17; anchors.centerIn: parent; color: Look.onVolt; text: Qt.locale().toString(clock.date, "dddd") }
        }
        Say { height: Look.px(34); size: 17; text: Qt.locale().toString(clock.date, "d MMMM yyyy") }
    }
}
