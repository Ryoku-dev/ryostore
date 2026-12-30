import QtQuick
import Quickshell
import "../../../kit"

// The month wall: today in volt.
Plate {
    id: root
    readonly property bool monday: opts.monday === undefined ? Qt.locale().firstDayOfWeek === 1 : opts.monday === true
    readonly property date now: clock.date
    readonly property int first: monday ? 1 : 0
    readonly property int lead: (new Date(now.getFullYear(), now.getMonth(), 1).getDay() - first + 7) % 7
    readonly property int days: new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()
    readonly property real cell: Look.px(46)
    implicitWidth: cell * 7 + Look.px(36)
    implicitHeight: Look.px(36 + 62 + 24) + Math.ceil((lead + days) / 7) * Look.px(38)
    Accessible.role: Accessible.StaticText
    Accessible.name: Qt.locale().toString(now, Locale.LongFormat)

    SystemClock { id: clock; precision: SystemClock.Hours }

    Say { voice: "anton"; size: 40; height: Look.px(52); text: Qt.locale().standaloneMonthName(root.now.getMonth()).toUpperCase(); width: parent.width - year.width - Look.px(10) }
    Say { id: year; voice: "digits"; anchors.right: parent.right; height: Look.px(52); color: Look.mute; text: root.now.getFullYear() }
    Row {
        y: Look.px(62)
        Repeater {
            model: 7
            Say {
                required property int index
                width: root.cell; voice: "micro"; horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().standaloneDayName((index + root.first) % 7, Locale.ShortFormat)
            }
        }
    }
    Grid {
        y: Look.px(86); columns: 7
        Repeater {
            model: root.lead + root.days
            Item {
                id: slot
                required property int index
                readonly property int day: index - root.lead + 1
                readonly property bool today: day === root.now.getDate()
                readonly property bool gone: day < root.now.getDate()
                width: root.cell; height: Look.px(38)
                Slab { visible: slot.day > 0; anchors.fill: parent; anchors.margins: Look.px(2); lean: 0.2; color: slot.today ? Look.voltA : slot.gone ? "transparent" : Look.panel }
                Say {
                    visible: slot.day > 0; anchors.centerIn: parent; voice: slot.today ? "act" : "body"; size: slot.today ? 17 : 14
                    text: slot.day; color: slot.today ? Look.onVolt : slot.gone ? Look.mute : Look.paper
                }
            }
        }
    }
}
