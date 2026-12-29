import QtQuick
import inir.modules.common.widgets
import inir.modules.waffle.looks
Item {
    id: root
    property string text: ""
    property real size: Looks.dp(18)
    property color color: Looks.colors.fg
    property real weight: 1.9
    width: size
    height: size
    implicitWidth: size
    implicitHeight: size
    readonly property string fluent: ({
        sun: "weather-sunny", moon: "weather-moon",
        rain: "weather-rain", snow: "weather-snow", cloud: "weather-cloudy",
        partly_cloudy: "weather-partly-cloudy-day",
        play_arrow: "play", pause: "pause", skip_next: "next", skip_previous: "previous",
        volume_up: "speaker", volume_off: "speaker-mute"
    })[text] ?? ""
    readonly property string symbol: ({ sun: "sunny", moon: "dark_mode",
        partly_cloudy: "partly_cloudy_day", rain: "rainy", snow: "weather_snowy",
        battery: "battery_full", bell: "notifications", image_add: "image-add", leaf: "eco",
        music: "music_note", page: "article", restart: "restart_alt" })[text] ?? text
    FluentIcon {
        anchors.fill: parent
        visible: root.fluent !== ""
        icon: root.fluent
        monochrome: true
        color: root.color
        implicitSize: root.size
    }
    MaterialSymbol {
        anchors.centerIn: parent
        visible: root.fluent === "" && root.text !== ""
        text: root.symbol
        iconSize: root.size
        color: root.color
    }
}
