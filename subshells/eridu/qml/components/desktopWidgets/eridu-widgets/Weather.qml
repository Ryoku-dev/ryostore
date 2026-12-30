import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

Plate {
    id: root
    readonly property var w: Ryoku.Weather
    readonly property bool ok: w.available
    readonly property var days: ok && opts.forecast !== false ? w.daily.slice(0, 3) : []
    readonly property var signs: ({ sun: "sunny", cloud: "cloud", fog: "foggy", rain: "rainy", snow: "weather_snowy", storm: "thunderstorm" })
    implicitWidth: Look.px(480); implicitHeight: Look.px(days.length ? 262 : 172)
    Accessible.role: Accessible.StaticText
    Accessible.name: ok ? w.city + " " + w.temp + " " + w.conditionText : I18n.tr("No forecast yet")

    Empty { visible: !root.ok; anchors.fill: parent; text: I18n.tr("No forecast yet"); size: 30 }
    Item {
        visible: root.ok; anchors.fill: parent
        Say { id: temp; voice: "stamp"; size: 82; height: Look.px(94); elide: Text.ElideNone; text: root.w.temp }
        Icon { anchors { right: parent.right; rightMargin: Look.px(8); verticalCenter: temp.verticalCenter } name: root.signs[root.w.glyph] || "cloud"; size: 70; color: Look.voltA }
        Say { y: Look.px(92); width: parent.width; voice: "act"; size: 19; text: root.w.conditionText }
        Say { y: Look.px(118); width: parent.width; color: Look.steel; size: 13; text: root.w.city + "  ·  " + I18n.tr("Feels like %1°").arg(root.w.feels) }
        Row {
            anchors.bottom: parent.bottom; spacing: Look.px(8)
            Repeater {
                model: root.days
                Capsule {
                    required property var modelData
                    width: (root.width - Look.px(36 + 16)) / 3; height: Look.px(80); radius: Look.px(18); rim: Look.px(3); fill: Look.panel
                    Column {
                        anchors.centerIn: parent
                        Say { voice: "micro"; anchors.horizontalCenter: parent.horizontalCenter; text: modelData.weekday }
                        Say { voice: "act"; size: 20; anchors.horizontalCenter: parent.horizontalCenter; text: modelData.hi + "°" }
                        Say { size: 13; color: Look.mute; anchors.horizontalCenter: parent.horizontalCenter; text: modelData.lo + "°" }
                    }
                }
            }
        }
    }
}
