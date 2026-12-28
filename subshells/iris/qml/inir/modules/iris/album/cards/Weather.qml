pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// The weather: what it is now printed large on the page's melted picture, the hours under it, and three facts.
Column {
    id: root
    property var card: null
    readonly property real d: IrisStyle.density
    readonly property bool known: Weather.enabled && /[0-9]/.test(String(Weather.data?.temp ?? ""))
    readonly property string glyph: Icons.getWeatherIcon(Weather.data?.wCode, Weather.isNightNow()) ?? "cloud"
    readonly property var hours: Array.from(Weather.data?.hourly ?? [])
    function degrees(value: var): string { return String(value ?? "").replace(/°[CF]$/, "°") }
    spacing: 0

    // Printed on the melted picture itself: the figure large, the sky's own mark across from it.
    Item {
        width: parent.width
        height: now.height + Math.round(10 * root.d)
        Column {
            id: now
            width: parent.width
            AlbumWords {
                width: parent.width - refresh.width
                voice: "detail"
                text: Weather.showVisibleCity && Weather.visibleCity ? Weather.visibleCity : Translation.tr("Now")
            }
            AlbumWords {
                visible: root.known
                text: root.degrees(Weather.data?.temp)
                voice: "page"
                font.pixelSize: Math.round(48 * root.d)
            }
            AlbumWords {
                width: root.known ? parent.width - sky.width : parent.width
                wrapMode: root.known ? Text.NoWrap : Text.WordWrap
                text: root.known ? Weather.withRain(Weather.data?.description, true)
                    : !Weather.enabled ? Translation.tr("Enable weather in Settings to see your forecast.")
                    : Weather.hasRunningRequests() ? Translation.tr("Fetching your forecast…") : Translation.tr("Weather unavailable. Try refreshing.")
            }
        }
        MaterialSymbol {
            id: sky
            anchors.right: parent.right
            anchors.bottom: now.bottom
            visible: root.known
            text: root.glyph
            fill: 1
            iconSize: Math.round(56 * root.d)
            color: IrisTone.ink
        }
        AlbumMark {
            id: refresh
            anchors.right: parent.right
            anchors.rightMargin: -refresh.air
            y: -Math.round(6 * root.d)
            size: Math.round(17 * root.d)
            ink: IrisTone.ink2
            enabled: Weather.enabled && !Weather.hasRunningRequests()
            glyph: "refresh"
            label: Translation.tr("Refresh weather")
            onClicked: Weather.forceRefresh()
        }
    }
    AlbumSlab {
        ruled: true
        visible: root.known && root.hours.length > 0
        width: parent.width
        Flickable {
            id: strip
            // Whole hours only: as many as fit, the rest a scroll away.
            readonly property int shown: Math.max(1, Math.min(root.hours.length, Math.floor(strip.width / (48 * root.d))))
            width: parent.width
            height: row.height
            contentWidth: row.width
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            IrisScrollFeel {}
            Row {
                id: row
                Repeater {
                    model: root.hours
                    Column {
                        id: hour
                        required property var modelData
                        required property int index
                        readonly property bool first: hour.index === 0
                        // Now is the sky the page opens with, whatever the hour's forecast said of it.
                        readonly property string glyph: hour.first ? root.glyph : Icons.getWeatherIcon(hour.modelData.code, hour.modelData.isNight) ?? "cloud"
                        width: strip.width / strip.shown
                        spacing: Math.round(4 * root.d)
                        Accessible.name: hour.modelData.label + ", " + hour.modelData.temp
                        AlbumWords { anchors.horizontalCenter: parent.horizontalCenter; voice: "small"; level: hour.first ? 1 : 3; text: hour.first ? Translation.tr("Now") : hour.modelData.label; font.features: ({ "tnum": 1 }) }
                        MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; text: hour.glyph; fill: 1; iconSize: Math.round(18 * root.d); color: hour.first ? IrisTone.ink : IrisTone.ink2 }
                        AlbumWords { anchors.horizontalCenter: parent.horizontalCenter; text: hour.modelData.temp; font.features: ({ "tnum": 1 }) }
                        AlbumWords { anchors.horizontalCenter: parent.horizontalCenter; voice: "small"; text: Weather.probability(hour.modelData) }
                    }
                }
            }
        }
    }
    AlbumSlab {
        ruled: root.hours.length > 0
        visible: root.known
        width: parent.width
        Row {
            width: parent.width
            Repeater {
                model: [
                    { label: Translation.tr("Feels like"), value: root.degrees(Weather.data?.tempFeelsLike) },
                    { label: Translation.tr("High and low"), value: root.degrees(Weather.data?.tempMax) + " / " + root.degrees(Weather.data?.tempMin) },
                    { label: Translation.tr("Humidity"), value: String(Weather.data?.humidity ?? "") }
                ]
                Column {
                    required property var modelData
                    width: parent.width / 3
                    AlbumWords { width: parent.width; voice: "small"; text: parent.modelData.label }
                    AlbumWords { text: parent.modelData.value; font.features: ({ "tnum": 1 }) }
                }
            }
        }
    }
}
