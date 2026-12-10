import QtQuick
import "../parts"
import "../lib/format.js" as Format
import "../lib/system.js" as System
import "../lib/draw.js" as Draw

// Date, time and weather.
BarItem {
    id: root

    property bool weather: true
    // the day and date beside the time
    property bool date: true
    property bool ruler: false
    readonly property string day: Format.shortDayName(root.backend.now.toLocaleDateString(root.look.locale, "ddd"))
    readonly property string dateText: root.backend.now.toLocaleDateString(root.look.locale,
        root.look.tr("ddd MM.dd").replace("ddd", "'" + root.day.replace(/'/g, "") + "'"))
    readonly property string time: root.backend.now.toLocaleTimeString(root.look.locale,
        root.backend.is24h ? "HH:mm" : "h:mm AP")

    objectName: "clock"
    panel: "clock"
    pad: look.px(22)

    // the Galdr ruler under the clock of the full bar
    Mark {
        parent: root
        visible: root.look.galdr && root.ruler
        x: Math.round((root.width - root.look.px(170)) / 2)
        y: root.height - root.look.px(7)
        scale: root.look.unit
        transformOrigin: Item.TopLeft
        d: Draw.ticks(170, 48, 0, 7) + Draw.ticks(170, 12, 3, 4)
        fill: root.look.alpha(root.look.text, 0.24)
    }

    Row {
        spacing: root.look.px(root.look.galdr ? 16 : root.look.ink ? 20 : 24)
        height: root.look.px(32)

        Meta {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.date
            look: root.look
            label: root.dateText
            font.pixelSize: root.look.type(10)
            renderType: root.look.barRender
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.look.px(8)
            Item {
                width: root.look.galdr ? Math.max(root.look.px(104), timeText.implicitWidth + root.look.px(36))
                    : timeText.implicitWidth
                height: root.look.px(32)
                Plate {
                    anchors.fill: parent
                    visible: root.look.galdr
                    chamfer: root.look.px(9)
                    fill: root.look.text
                }
                Title {
                    id: timeText
                    objectName: "clockTime"
                    anchors.centerIn: parent
                    look: root.look
                    text: root.time
                    color: root.look.galdr ? root.look.surface : root.look.text
                    font.pixelSize: root.look.type(root.look.galdr ? 27 : root.look.ink ? 23 : 19)
                    renderType: root.look.barRender
                    font.letterSpacing: root.look.ink ? 2 : root.look.galdr ? 1 : 0
                }
            }
            Rectangle {
                visible: root.look.brutal
                width: root.look.px(5)
                height: width
                y: root.look.px(20)
                color: root.look.accent
            }
        }
        Meta {
            objectName: "clockWeather"
            anchors.verticalCenter: parent.verticalCenter
            visible: root.weather && root.backend.weatherAvailable
            look: root.look
            label: root.backend.temperatureNow + "°" + (root.look.brutal ? ""
                : " " + root.look.tr(System.condition(root.backend.weatherCode)))
            color: root.look.brutal ? root.look.text : root.look.muted
            font.pixelSize: root.look.type(root.look.brutal ? 12 : 10)
            renderType: root.look.barRender
        }
    }
}
