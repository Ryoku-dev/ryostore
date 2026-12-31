import QtQuick
import Quickshell
import "../../../kit"

Card {
    id: root
    implicitWidth: Look.px(300); implicitHeight: Look.px(310)
    SystemClock { id: clock; precision: SystemClock.Hours }
    readonly property date now: clock.date
    readonly property int first: Qt.locale().firstDayOfWeek % 7
    readonly property int lead: (new Date(now.getFullYear(), now.getMonth(), 1).getDay() - first + 7) % 7
    readonly property int days: new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()
    Worn { id: name; width: parent.width; height: Look.px(50); text: root.now.toLocaleDateString(Qt.locale(), "MMMM") }
    Grid {
        id: grid
        y: Look.px(62); width: parent.width; height: parent.height - y; columns: 7
        Repeater { model: 7; Say { required property int index; width: grid.width / 7; height: Look.px(20); horizontalAlignment: Text.AlignHCenter; voice: "micro"; size: 9; color: Look.dim; text: Qt.locale().dayName((root.first + index) % 7, Locale.NarrowFormat) } }
        Repeater {
            model: root.lead + root.days
            Item {
                id: d
                required property int index
                readonly property int n: index - root.lead + 1
                readonly property bool today: n === root.now.getDate()
                width: grid.width / 7; height: (grid.height - Look.px(20)) / Math.ceil((root.lead + root.days) / 7)
                Say { visible: d.n > 0; anchors.centerIn: parent; voice: "gothic"; size: 24; text: d.n; elide: Text.ElideNone; color: d.today ? Look.paper : d.n < root.now.getDate() ? Look.dim : Look.ash }
                Scrawl { on: d.today; anchors.centerIn: parent; width: Look.px(35); height: Look.px(30); ink: Look.red; thick: Look.px(2.6); seed: 4 }
            }
        }
    }
}
