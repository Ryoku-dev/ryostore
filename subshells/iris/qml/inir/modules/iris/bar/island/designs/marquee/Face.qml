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

// Marquee: the time, and beside it one fact at a time, the next rolling in with the minute: the next event, the sky, when
// the sun comes or goes, the date. The Island takes the fact's own length, so none leaves a hole after it. Which facts
// it may tell are the person's (iris.bar.faces.marquee).
IslandFace {
    id: root
    contentWidth: row.along

    readonly property var options: Config.options?.iris?.bar?.faces?.marquee ?? ({})
    readonly property var entry: root.options.events !== false ? IrisFaceData.nextEntry(root.minute * 60000, 180) : ({ title: "", when: "" })
    readonly property bool weatherReady: root.options.weather !== false && Weather.enabled && !String(Weather.data?.temp ?? "--").startsWith("--")
    // Each fact in words, and in the few letters a body on its side has room for.
    readonly property var facts: {
        const now = new Date(root.minute * 60000)
        const night = Weather.isNightNow()
        const list = []
        if (root.entry.title.length > 0) list.push({ glyph: "event", text: root.entry.title, note: root.entry.when,
            brief: root.entry.start > 0 ? IrisFaceData.clockText(new Date(root.entry.start)) : root.weekday })
        if (root.weatherReady) {
            const degrees = Math.round(parseFloat((String(Weather.data?.temp ?? "").match(/-?\d+(?:[.,]\d+)?/) ?? ["0"])[0].replace(",", "."))) + "°"
            list.push({ glyph: Icons.getWeatherIcon(Weather.data?.wCode, night) ?? "cloud",
                text: degrees, note: Weather.withRain(Weather.data?.description, true), brief: degrees })
        }
        const sun = IrisFaceData.dayShare(night ? Weather.data?.sunrise : Weather.data?.sunset)
        if (sun >= 0 && root.options.sun !== false) {
            const at = new Date(now)
            at.setHours(0, Math.round(sun * 1440), 0, 0)
            list.push({ glyph: "wb_twilight", text: night ? Translation.tr("Sunrise") : Translation.tr("Sunset"), note: IrisFaceData.clockText(at), brief: IrisFaceData.clockText(at) })
        }
        list.push({ glyph: "calendar_today", text: IrisFaceData.capitalized(Translation.locale.toString(now, "dddd d")), note: "", brief: Translation.locale.toString(now, "d") })
        return list
    }
    readonly property var fact: root.facts[root.minute % root.facts.length]
    readonly property string factKey: root.fact.glyph + root.fact.text + root.fact.note
    property var leaving: null
    property var held: root.fact
    property real at: 1
    onFactKeyChanged: {
        if (IrisStyle.motionEnabled) {
            root.leaving = root.held
            roll.restart()
        }
        root.held = root.fact
    }
    SmoothedAnimation { id: roll; target: root; property: "at"; from: 0; to: 1; duration: IrisStyle.duration(420); velocity: -1 }

    component Line: Grid {
        id: line
        property var fact: null
        columns: root.upright ? 1 : String(line.fact?.note ?? "").length > 0 ? 3 : 2
        spacing: Math.round((root.upright ? 2 : 6) * root.d)
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
        MaterialSymbol {
            text: line.fact?.glyph ?? ""
            iconSize: Math.round(16 * root.d)
            fill: 1
            color: root.mark
        }
        IrisText {
            width: Math.min(implicitWidth, Math.round((root.upright ? root.h / root.d - 6 : 130) * root.d))
            text: (root.upright ? line.fact?.brief : line.fact?.text) ?? ""
            elide: Text.ElideRight
            font.pixelSize: root.upright ? IrisStyle.typeCaption : IrisStyle.typeMeta
            font.weight: IrisStyle.weight(Font.DemiBold)
            font.features: ({ "tnum": 1 })
            color: IrisStyle.text
        }
        IrisText {
            visible: !root.upright && text.length > 0
            text: line.fact?.note ?? ""
            font.pixelSize: IrisStyle.typeMeta
            font.weight: IrisStyle.weight(Font.Medium)
            font.features: ({ "tnum": 1 })
            color: IrisStyle.textSecondary
        }
    }

    IslandFaceLine {
        id: row
        face: root
        IslandFaceClock { face: root }
        IslandFaceRule { face: root }
        Item {
            id: stage
            width: root.upright ? Math.round(root.h - 4 * root.d) : current.implicitWidth
            height: root.upright ? current.implicitHeight : Math.round(root.h - 8 * root.d)
            clip: root.at < 1
            Line {
                visible: root.at < 1
                x: root.upright ? Math.round((stage.width - width) / 2) : 0
                y: Math.round((stage.height - height) / 2)
                transform: Translate { y: -root.at * stage.height }
                opacity: 1 - root.at
                fact: root.leaving
            }
            Line {
                id: current
                x: root.upright ? Math.round((stage.width - width) / 2) : 0
                y: Math.round((stage.height - height) / 2)
                transform: Translate { y: (1 - root.at) * stage.height }
                fact: root.held
            }
        }
    }
}
