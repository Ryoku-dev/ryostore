pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

WaffleWidgetFace {
    id: root

    readonly property var sky: Weather.data ?? ({})
    readonly property bool ready: Weather.enabled && !String(root.sky.temp ?? "--").startsWith("--")
    readonly property bool night: Weather.isNightNow()
    readonly property var facts: [
        { name: Translation.tr("Feels like"), value: root.sky.tempFeelsLike ?? "" },
        { name: Translation.tr("Humidity"), value: root.sky.humidity ?? "" },
        { name: Translation.tr("Wind"), value: root.sky.wind ?? "" },
        { name: Translation.tr("Sunrise"), value: root.sky.sunrise ?? "" },
        { name: Translation.tr("Sunset"), value: root.sky.sunset ?? "" },
        { name: Translation.tr("Rain"), value: root.sky.precip ?? "" }
    ]
    readonly property var forecast: Array.from(root.sky.forecast ?? []).slice(0, 4)

    function glyph(code: var, night: bool): string {
        const n = Number(code)
        if (n === 113) return night ? "moon" : "sun"
        if (n === 116) return "partly_cloudy"
        if ([119,122,143,248,260].includes(n)) return "cloud"
        if ([179,182,185,227,230,317,320,323,326,329,332,335,338,350,362,365,368,371,374,377,392,395].includes(n)) return "snow"
        return "rain"
    }

    FaceBlank {
        visible: !root.ready
        face: root
        glyph: Weather.enabled ? "timer" : "sun"
        title: Weather.enabled ? Translation.tr("Waiting for the forecast") : Translation.tr("Weather is off")
        detail: Weather.enabled ? Translation.tr("It appears once it arrives") : Translation.tr("Turn it on in the shell's settings")
    }

    Item {
        anchors.fill: parent
        visible: root.ready
        Item {
            id: current
            width: root.medium ? Math.floor(parent.width * 0.52) : parent.width
            height: root.large ? Math.round(parent.height * 0.47) : parent.height

            Rectangle {
                id: weatherMark
                anchors.right: parent.right
                anchors.top: parent.top
                width: root.dp(root.large ? 52 : 34)
                height: width
                radius: root.dp(8)
                color: Qt.alpha(root.accent, root.clear ? 0.10 : 0.13)
                FaceIcon {
                    anchors.centerIn: parent
                    size: Math.round(parent.width * 0.68)
                    text: root.glyph(root.sky.wCode, root.night)
                    color: root.accent
                }
            }
            FaceDisplay {
                id: temperature
                anchors.top: parent.top
                width: Math.max(0, weatherMark.x - root.dp(8))
                text: root.widget.temperatureText ?? root.sky.temp
                size: root.figureSize(text, parent.width - weatherMark.width - root.dp(6), Math.min(root.dp(root.small ? 64 : root.large ? 90 : 60), Math.max(1, (details.y - root.dp(5)) * 0.79)))
                color: root.foreground
            }
            FaceText {
                anchors.top: weatherMark.bottom
                anchors.topMargin: root.dp(3)
                anchors.right: parent.right
                text: Weather.rainChance
                Accessible.name: Weather.rainLabel
                font.pixelSize: root.dp(root.large ? 16 : 12)
                font.weight: Font.DemiBold
                color: root.foreground
            }
            Column {
                id: details
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: root.dp(3)
                FaceText {
                    width: parent.width
                    text: Weather.describeWeather(root.sky.wCode, root.night)
                    font.pixelSize: root.dp(root.large ? 22 : 15)
                    font.weight: Font.DemiBold
                    color: root.foreground
                }
                FaceText {
                    width: parent.width
                    visible: String(root.sky.tempMax ?? "").length > 0 && String(root.sky.tempMin ?? "").length > 0
                    text: root.sky.tempMax + "  /  " + root.sky.tempMin
                    font.pixelSize: root.dp(13)
                    figures: true
                    color: root.foregroundSecondary
                }
                FaceText {
                    width: parent.width
                    visible: Weather.showVisibleCity || Weather.stale
                    text: Weather.stale ? Weather.updatedLabel : Weather.visibleCity
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: Math.max(1, root.dp(10))
                    font.pixelSize: root.dp(12)
                    color: root.foregroundSecondary
                }
            }
        }

        Grid {
            id: metrics
            visible: !root.small
            anchors.left: root.medium ? current.right : parent.left
            anchors.leftMargin: root.medium ? root.dp(12) : 0
            anchors.right: parent.right
            anchors.top: root.large ? current.bottom : parent.top
            anchors.topMargin: root.large ? root.dp(12) : 0
            columns: root.large ? 3 : 1
            rowSpacing: root.dp(root.large ? 9 : 6)
            columnSpacing: root.dp(6)
            Repeater {
                model: root.large ? root.facts : root.facts.slice(0, 3)
                delegate: Column {
                    id: fact
                    required property var modelData
                    width: Math.floor((metrics.width - metrics.columnSpacing * (metrics.columns - 1)) / metrics.columns)
                    spacing: root.dp(1)
                    FaceText {
                        width: parent.width
                        text: fact.modelData.name
                        font.pixelSize: root.dp(11)
                        color: root.foregroundSecondary
                    }
                    FaceText {
                        width: parent.width
                        text: fact.modelData.value
                        font.pixelSize: root.dp(root.large ? 15 : 14)
                        font.weight: Font.Medium
                        figures: true
                        color: root.foreground
                    }
                }
            }
        }
        Row {
            id: outlook
            visible: root.large && root.forecast.length > 0
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: root.dp(6)
            Repeater {
                model: root.large ? root.forecast : []
                delegate: Column {
                    id: day
                    required property var modelData
                    width: Math.floor((outlook.width - outlook.spacing * Math.max(0, root.forecast.length - 1)) / Math.max(1, root.forecast.length))
                    spacing: root.dp(2)
                    FaceText {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: day.modelData.dayName ?? ""
                        font.pixelSize: root.dp(11)
                        color: root.foregroundSecondary
                    }
                    FaceIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.glyph(day.modelData.code, false)
                        size: root.dp(22)
                        color: root.foreground
                    }
                    FaceText {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: Weather.probability(day.modelData) || "—"
                        color: root.foreground
                        font.pixelSize: root.dp(11)
                        font.weight: Font.DemiBold
                    }
                    FaceText {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: (day.modelData.hi ?? "") + " / " + (day.modelData.lo ?? "")
                        font.pixelSize: root.dp(11)
                        color: root.foreground
                    }
                }
            }
        }
    }
}
