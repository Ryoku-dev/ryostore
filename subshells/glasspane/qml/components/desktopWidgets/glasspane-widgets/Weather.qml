pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import shell.services as R
import "../../../shared" as S

ColumnLayout {
    id: root
    required property var colors
    property bool compact: false
    spacing: 8
    function weatherGlyph(code,day) {
        if(code===0) return day ? "sunny" : "dark_mode"
        if(code<=2) return "partly_cloudy_day"
        if(code<=48) return "cloud"
        if(code>=95) return "thunderstorm"
        if(code>=71 && code<=77 || code>=85 && code<=86) return "ac_unit"
        return "rainy"
    }
    RowLayout {
        Layout.fillWidth: true
        Text { text: "Weather"; color: root.colors.muted; font.family: root.colors.font; font.pixelSize: 12; font.weight: Font.Medium }
        Item { Layout.fillWidth: true }
        S.Tile { visible: R.Weather.status==="error"; colors: root.colors; glyph: "refresh"; hint: "Retry weather"; implicitWidth: 26; implicitHeight: 24; onClicked: R.Weather.retry() }
        Text { text: R.Weather.city || "Weather"; color: root.colors.muted; font.pixelSize: 11; Layout.maximumWidth: 150; elide: Text.ElideRight }
    }
    RowLayout {
        Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
        S.Glyph {
            text: R.Weather.available ? root.weatherGlyph(R.Weather.current.code,R.Weather.isDay) : "cloud"
            font.pixelSize: root.compact ? 43 : 60
            color: R.Weather.available && R.Weather.current.code===0 && R.Weather.isDay ? "#eab54d" : root.colors.accent
        }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 0
            Text { text: R.Weather.available ? R.Weather.temp : "—"; color: root.colors.ink; font.family: root.colors.font; font.pixelSize: root.compact ? 35 : 44; font.weight: Font.Light }
            Text { Layout.fillWidth: true; text: R.Weather.available ? R.Weather.condition : R.Weather.status==="loading" ? "Loading weather" : "Weather unavailable"; color: root.colors.ink; font.pixelSize: 12; elide: Text.ElideRight }
            Text { visible: R.Weather.available; text: "Feels like "+R.Weather.feels+"°"; color: root.colors.muted; font.pixelSize: 11 }
        }
    }
    Rectangle { visible: !root.compact; Layout.fillWidth: true; height: 1; color: root.colors.border }
    Item {
        id: forecast
        visible: !root.compact
        Layout.fillWidth: true
        Layout.preferredHeight: 56
        Row {
            anchors.fill: parent
            Repeater {
                model: R.Weather.daily.slice(0,3)
                delegate: Item {
                    required property var modelData
                    width: forecast.width/3
                    height: forecast.height
                    Column {
                        anchors.centerIn: parent
                        spacing: 3
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.day || ""; color: root.colors.muted; font.pixelSize: 11 }
                        S.Glyph { anchors.horizontalCenter: parent.horizontalCenter; text: root.weatherGlyph(Number(modelData.code ?? 3),true); font.pixelSize: 19; color: root.colors.accent }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.hi+"°  "+modelData.lo+"°"; color: root.colors.ink; font.pixelSize: 12 }
                    }
                }
            }
        }
        Text { visible: R.Weather.daily.length===0; anchors.centerIn: parent; text: "Forecast unavailable"; color: root.colors.muted; font.pixelSize: 11 }
    }
}
