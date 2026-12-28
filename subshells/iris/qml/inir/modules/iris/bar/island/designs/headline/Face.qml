pragma ComponentBehavior: Bound
import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.widgets
import inir.modules.iris.bar.island

// Headline: the time as a poster sets it, one tall condensed figure; beside it the place in spaced capitals over the
// sky in heavy condensed capitals, then the temperature in the clock's accent. Without weather, the day and the date.
// The person may keep the day and the date over the sky, and drop the temperature (iris.bar.faces.headline).
IslandFace {
    id: root
    contentWidth: row.along
    readonly property var options: Config.options?.iris?.bar?.faces?.headline ?? ({})
    readonly property bool sky: root.options.beside !== "date" && Weather.enabled && Weather.hasData
    readonly property var parts: IrisFaceData.clockParts(DateTime.timeDisplay)
    readonly property bool warm: root.sky && root.options.temperature !== false
    readonly property string condensed: "Google Sans Flex" // iris-literal: the poster figure needs a width axis

    component Poster: Text {
        property real wide: 25
        property real heavy: 800
        color: IrisStyle.text
        font.family: root.condensed
        font.variableAxes: ({ "wdth": wide, "wght": heavy, "opsz": 72 })
        font.features: ({ "tnum": 1 })
        renderType: Text.QtRendering
    }

    IslandFaceLine {
        id: row
        face: root
        Poster {
            visible: !root.upright
            text: DateTime.timeDisplay
            font.pixelSize: Math.round(root.h * 0.6)
        }
        // On its side the hour stands over the minutes, as tall as the body is wide.
        Column {
            visible: root.upright
            spacing: -Math.round(root.h * 0.14)
            Poster { text: root.parts.hours.padStart(2, "0"); font.pixelSize: Math.round(root.h * 0.66) }
            Poster { text: root.parts.minutes; font.pixelSize: Math.round(root.h * 0.66); color: root.mark }
        }
        Column {
            visible: !root.upright
            spacing: -Math.round(1 * root.d)
            IrisText {
                visible: root.stacks
                text: (root.sky && Weather.showVisibleCity ? Weather.visibleCity
                    : Translation.locale.dayName(root.now.getDay(), Locale.LongFormat)).toUpperCase()
                color: IrisStyle.textSecondary
                font.pixelSize: Math.max(9, Math.round(root.h * 0.19))
                font.weight: IrisStyle.weight(Font.DemiBold)
                font.letterSpacing: 0.8 * root.d
            }
            Poster {
                wide: 40
                heavy: 760
                text: (root.sky ? Weather.withRain(Weather.data.description, true) : Translation.locale.toString(root.now, "d MMMM")).toUpperCase()
                font.pixelSize: Math.round(root.h * (root.stacks ? 0.3 : 0.4))
            }
        }
        IslandFaceStamp { visible: root.upright && !root.warm; face: root }
        Poster {
            visible: root.warm
            heavy: 760
            text: Math.round(parseFloat(String(Weather.data.temp))) + "°"
            color: root.upright ? IrisStyle.textSecondary : root.mark
            font.pixelSize: Math.round(root.h * (root.upright ? 0.38 : 0.5))
        }
    }
}
