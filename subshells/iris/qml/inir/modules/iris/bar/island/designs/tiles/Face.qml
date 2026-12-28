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

// Tiles · Pair: hour and minutes as two halves of one bar, the hour lit, a hair between them; a figure rolls over when it
// changes. The day sits beside them as a small date stamp. Which tile is lit and the stamp are the person's
// (iris.bar.faces.tiles).
IslandFace {
    id: root
    contentWidth: row.along

    readonly property var parts: IrisFaceData.clockParts(DateTime.timeDisplay)
    // Along the edge a tile takes the body's depth; on its side it takes the body's width, and a figure's height.
    readonly property real tileH: root.upright ? Math.round(root.figure * 1.7) : Math.round(root.h - (root.stacks ? 12 : 6) * root.d)
    readonly property real tileW: root.upright ? Math.round(root.h - 12 * root.d) : Math.round(root.figure * 1.7)
    readonly property color lit: root.nothingLook ? IrisStyle.text : root.mark
    readonly property var options: Config.options?.iris?.bar?.faces?.tiles ?? ({})
    readonly property string lights: ["hour", "minutes", "both"].includes(String(root.options.lit)) ? String(root.options.lit) : "hour"
    readonly property int outer: Math.min(IrisStyle.radiusTile, Math.round(root.tileH * 0.42))

    // The figure on a tile: the new one rolls up as the old one leaves.
    component Roller: Item {
        id: roller
        property string value
        property color ink
        property string shown: value
        property string leaving: ""
        property real at: 1
        implicitWidth: incoming.implicitWidth
        implicitHeight: incoming.implicitHeight
        clip: true
        onValueChanged: {
            if (!IrisStyle.motionEnabled) { shown = value; at = 1; return }
            leaving = shown
            shown = value
            turn.restart()
        }
        SmoothedAnimation { id: turn; target: roller; property: "at"; from: 0; to: 1; duration: IrisStyle.duration(360); velocity: -1 }
        IrisText {
            visible: roller.at < 1
            transform: Translate { y: -roller.at * roller.height }
            text: roller.leaving
            font: incoming.font
            color: roller.ink
        }
        IrisText {
            id: incoming
            transform: Translate { y: (1 - roller.at) * roller.height }
            text: roller.shown
            font.pixelSize: root.figure
            font.family: root.figureFace
            font.weight: IrisStyle.weight(Font.Bold)
            font.features: ({ "tnum": 1 })
            color: roller.ink
        }
    }
    component Tile: Rectangle {
        id: tile
        property bool on: false
        property bool first: false
        property string value: ""
        property string period: ""
        width: Math.max(root.tileW, root.upright ? 0 : said.width + Math.round(16 * root.d))
        height: root.tileH
        color: tile.on ? root.lit : IrisStyle.fillQuiet
        topLeftRadius: tile.first ? root.outer : IrisStyle.radiusMicro
        bottomRightRadius: tile.first ? IrisStyle.radiusMicro : root.outer
        topRightRadius: tile.first === root.upright ? root.outer : IrisStyle.radiusMicro
        bottomLeftRadius: tile.first === root.upright ? IrisStyle.radiusMicro : root.outer
        Row {
            id: said
            anchors.centerIn: parent
            spacing: Math.round(2 * root.d)
            Roller {
                anchors.verticalCenter: parent.verticalCenter
                value: tile.value
                ink: tile.on ? IrisStyle.onTintFor(root.lit) : IrisStyle.text
            }
            IrisText {
                visible: tile.period.length > 0
                anchors.verticalCenter: parent.verticalCenter
                text: tile.period
                font.pixelSize: IrisStyle.typeCaption
                font.weight: IrisStyle.weight(Font.Bold)
                color: tile.on ? IrisStyle.onTintFor(root.lit) : IrisStyle.textSecondary
            }
        }
    }

    IslandFaceLine {
        id: row
        face: root
        Grid {
            columns: root.upright ? 1 : 2
            spacing: Math.max(1, Math.round(2 * root.d))
            Tile { first: true; on: root.lights !== "minutes"; value: root.parts.hours }
            Tile { on: root.lights !== "hour"; value: root.parts.minutes; period: root.upright ? "" : root.parts.period }
        }
        IslandFaceStamp { visible: root.options.day !== false; face: root }
    }
}
