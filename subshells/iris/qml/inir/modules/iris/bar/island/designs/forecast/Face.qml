pragma ComponentBehavior: Bound
import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.widgets

// Forecast · Hours: the time, then the next hours as the weather app's strip: now first, each hour its sky in colour
// and its temperature. It moves on once an hour, never each minute. Without weather the entry is the day. Short of room
// it shows fewer of the hours asked for, then lets go of their names: the Island never cuts one.
Item {
    id: root
    property var island: null
    readonly property var modes: ["idle", "clock"]
    readonly property real d: IrisStyle.density
    readonly property real h: root.island?.compactHeight ?? 42
    readonly property date now: DateTime.clock.date
    readonly property color mark: root.island?.clockAccent ?? IrisStyle.accent
    readonly property real figure: root.island?.figureSize ?? IrisStyle.typeHeadline
    readonly property string face: root.island?.nothingLook ? IrisStyle.fontDot : IrisStyle.figureFace(root.figure)
    readonly property real contentWidth: row.implicitWidth
    // A slim strip lays each hour on one line.
    readonly property bool stacks: root.h >= Math.round(34 * root.d)

    readonly property var options: Config.options?.iris?.bar?.faces?.forecast ?? ({})
    // Hours shown, now included (iris.bar.faces.forecast.hours).
    readonly property int count: [2, 3, 4].includes(Number(root.options.hours)) ? Number(root.options.hours) : 3
    readonly property bool labels: root.options.labels !== false
    readonly property bool colour: root.options.colour !== false
    readonly property bool twelve: /ap/i.test(String(Config.options?.time?.format ?? "hh:mm"))
    readonly property bool sky: Weather.enabled && Weather.hasData && !String(Weather.data?.temp ?? "--").startsWith("--")
    function degrees(text: var): string {
        const figure = String(text ?? "").match(/-?\d+(?:[.,]\d+)?/)
        return figure ? Math.round(parseFloat(figure[0].replace(",", "."))) + "°" : ""
    }
    // Each sky in the colour it is known by: the sun yellow, rain and hail sky blue, a storm's bolt yellow; cloud, fog,
    // snow and the night stay in the text's own grey.
    function tintOf(glyph: string): color {
        if (!root.colour)
            return IrisStyle.textSecondary
        if (/clear_day|partly_cloudy_day|thunder/.test(glyph))
            return IrisStyle.identity.yellow
        if (/rain|hail/.test(glyph))
            return IrisStyle.identity.sky
        return IrisStyle.textSecondary
    }

    // Slots already follow the forecast location. The first is the current hour.
    readonly property var cells: {
        if (!root.sky) return []
        const cells = [{
            label: Translation.tr("Now"),
            glyph: Icons.getWeatherIcon(Weather.data?.wCode, Weather.isNightNow()) ?? "cloud",
            temp: Weather.withRain(root.degrees(Weather.data?.temp), true)
        }]
        for (const slot of Array.from(Weather.data?.hourly ?? []).slice(1, root.count)) {
            const hour = parseInt(String(slot.label).slice(0, 2))
            if (!Number.isFinite(hour)) continue
            cells.push({
                label: Translation.locale.toString(new Date(2000, 0, 1, hour), root.twelve ? "h AP" : "HH"),
                glyph: Icons.getWeatherIcon(slot.code, slot.isNight) ?? "cloud",
                temp: [root.degrees(slot.temp), Weather.probability(slot)].filter(Boolean).join(" · ")
            })
        }
        return cells
    }

    // What the Island gives the face, and how many hours fit in it with their names or without.
    readonly property real room: root.island?.faceRoom ?? Math.round(291 * root.d)
    readonly property real glyphSize: Math.round((root.stacks ? 14 : 13) * root.d)
    FontMetrics {
        id: labelMetrics
        font.family: IrisStyle.fontMain
        font.pixelSize: IrisStyle.typeCaption
        font.weight: IrisStyle.weight(Font.Bold)
        font.features: ({ "tnum": 1 })
    }
    FontMetrics {
        id: tempMetrics
        font.family: IrisStyle.fontMain
        font.pixelSize: root.stacks ? IrisStyle.typeMeta : IrisStyle.typeFootnote
        font.weight: IrisStyle.weight(Font.DemiBold)
        font.features: ({ "tnum": 1 })
    }
    function cellWidth(cell: var, named: bool): real {
        const sky = root.glyphSize + Math.round(2 * root.d) + Math.ceil(tempMetrics.advanceWidth(String(cell.temp)))
        if (!named)
            return sky
        const label = Math.ceil(labelMetrics.advanceWidth(String(cell.label)))
        return root.stacks ? Math.max(label, sky) : label + Math.round(5 * root.d) + sky
    }
    readonly property var fitting: {
        if (labelMetrics.font.pixelSize <= 0 || tempMetrics.font.pixelSize <= 0)
            return { count: root.cells.length, named: root.labels }
        const lead = clock.implicitWidth + 2 * row.spacing + 1
        const take = named => {
            let used = lead
            let n = 0
            for (const cell of root.cells) {
                const add = (n > 0 ? strip.spacing : 0) + root.cellWidth(cell, named)
                if (n > 0 && used + add > root.room)
                    break
                used += add
                n++
            }
            return n
        }
        if (root.labels) {
            const named = take(true)
            if (named >= Math.min(2, root.cells.length))
                return { count: named, named: true }
        }
        return { count: take(false), named: false }
    }
    readonly property var shownCells: root.cells.slice(0, root.fitting.count)

    // A new hour slides the strip in; the time beside it stays put.
    readonly property string hour: Weather.data?.hourly?.[0]?.label ?? ""
    onHourChanged: if (IrisStyle.motionEnabled && root.sky) comes.restart()
    ParallelAnimation {
        id: comes
        SmoothedAnimation { target: arrival; property: "y"; from: Math.round(6 * root.d); to: 0; duration: IrisStyle.duration(360); velocity: -1 }
        SmoothedAnimation { target: strip; property: "opacity"; from: 0; to: 1; duration: IrisStyle.duration(360); velocity: -1 }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Math.round(10 * root.d)
        IrisClock {
            id: clock
            anchors.verticalCenter: parent.verticalCenter
            pixelSize: root.figure
            family: root.face
            separatorColor: root.mark
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: Math.round(root.h * 0.46)
            color: IrisStyle.hairlineStrong
        }
        Row {
            id: strip
            visible: root.cells.length > 0
            anchors.verticalCenter: parent.verticalCenter
            spacing: Math.round(12 * root.d)
            transform: Translate { id: arrival }
            Repeater {
                model: root.shownCells
                Grid {
                    id: cell
                    required property var modelData
                    required property int index
                    columns: root.stacks ? 1 : 2
                    columnSpacing: Math.round(5 * root.d)
                    rowSpacing: 0
                    horizontalItemAlignment: Grid.AlignHCenter
                    verticalItemAlignment: Grid.AlignVCenter
                    IrisText {
                        visible: root.fitting.named
                        text: cell.modelData.label
                        font.pixelSize: IrisStyle.typeCaption
                        font.weight: IrisStyle.weight(cell.index === 0 ? Font.Bold : Font.Medium)
                        font.features: ({ "tnum": 1 })
                        color: cell.index === 0 ? IrisStyle.text : IrisStyle.textTertiary
                    }
                    Row {
                        spacing: Math.round(2 * root.d)
                        MaterialSymbol {
                            anchors.verticalCenter: parent.verticalCenter
                            text: cell.modelData.glyph
                            fill: 1
                            iconSize: root.glyphSize
                            color: root.tintOf(cell.modelData.glyph)
                        }
                        IrisText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: cell.modelData.temp
                            font.pixelSize: root.stacks ? IrisStyle.typeMeta : IrisStyle.typeFootnote
                            font.weight: IrisStyle.weight(Font.DemiBold)
                            font.features: ({ "tnum": 1 })
                            color: IrisStyle.text
                        }
                    }
                }
            }
        }
        // No weather: the day, as Ledger keeps it.
        Grid {
            visible: root.cells.length === 0
            anchors.verticalCenter: parent.verticalCenter
            columns: root.stacks ? 1 : 2
            columnSpacing: Math.round(6 * root.d)
            verticalItemAlignment: Grid.AlignVCenter
            IrisText {
                text: IrisFaceData.capitalized(Translation.locale.toString(root.now, "dddd"))
                font.pixelSize: root.stacks ? IrisStyle.typeMeta : IrisStyle.typeFootnote
                font.weight: IrisStyle.weight(Font.DemiBold)
                color: IrisStyle.text
            }
            IrisText {
                text: Translation.locale.toString(root.now, "d MMMM")
                font.pixelSize: IrisStyle.typeCaption
                font.weight: IrisStyle.weight(Font.Medium)
                color: IrisStyle.textSecondary
            }
        }
    }
}
