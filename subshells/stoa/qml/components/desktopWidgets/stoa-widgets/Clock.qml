import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../../../kit"

Card {
    id: root
    readonly property bool date: opts.date !== false
    sheet: opts.paper !== false
    implicitWidth: Look.px(430); implicitHeight: Look.px(date ? 260 : 206)
    Accessible.role: Accessible.StaticText; Accessible.name: Qt.locale().toString(clock.date, Locale.ShortFormat)
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Worn { id: time; width: parent.width; height: Look.px(172); text: Prefs.hhmm(clock.date); onTextChanged: turn.restart(); NumberAnimation on tear { id: turn; running: false; from: 1; to: 0; duration: Look.ms(420) } }
    Say { visible: root.date; anchors { left: parent.left; bottom: parent.bottom; bottomMargin: -Look.px(2) } voice: "wide"; size: 20; width: parent.width - Look.px(110); text: clock.date.toLocaleDateString(Qt.locale(), "ddd d MMMM") }
    Barcode { visible: root.date; anchors { right: parent.right; bottom: parent.bottom } width: Look.px(96); height: Look.px(28); text: Qt.formatTime(clock.date, "HHmm") }
}
