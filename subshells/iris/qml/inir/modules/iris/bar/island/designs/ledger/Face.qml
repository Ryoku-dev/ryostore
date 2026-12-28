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

// Ledger · Agenda: the time, then what is next in plain words. The rule between them fills through the last hour before
// an event and empties as a running one ends. Nothing ahead, the entry is the day.
IslandFace {
    id: root
    contentWidth: row.along

    // How far ahead it looks for the next event (iris.bar.faces.ledger.ahead, minutes): 3, 12 or 24 hours.
    readonly property int ahead: [180, 720, 1440].includes(Number(Config.options?.iris?.bar?.faces?.ledger?.ahead)) ? Number(Config.options.iris.bar.faces.ledger.ahead) : 720
    readonly property var entry: IrisFaceData.nextEntry(root.minute * 60000, root.ahead)
    readonly property bool named: root.entry.title.length > 0
    readonly property bool close: root.named && (root.entry.running || (root.entry.left > 0 && root.entry.left <= 30))
    readonly property real share: root.entry.running ? root.entry.left / Math.max(1, (root.entry.end - root.entry.start) / 60000)
        : root.named && root.entry.left > 0 ? Math.max(0, 1 - root.entry.left / 60) : 0
    readonly property string lead: root.named ? root.entry.title : IrisFaceData.capitalized(Translation.locale.toString(root.now, "dddd"))
    readonly property string gloss: root.entry.when || Translation.locale.toString(root.now, "d MMMM")

    // A new entry slides in; the rest of the face stays put.
    onLeadChanged: if (IrisStyle.motionEnabled) comes.restart()
    ParallelAnimation {
        id: comes
        SmoothedAnimation { target: arrival; property: "y"; from: Math.round(8 * root.d); to: 0; duration: IrisStyle.duration(360); velocity: -1 }
        SmoothedAnimation { target: entryText; property: "opacity"; from: 0; to: 1; duration: IrisStyle.duration(360); velocity: -1 }
    }

    IslandFaceLine {
        id: row
        face: root
        IslandFaceClock { face: root }
        IslandFaceRule { face: root; gauge: true; share: root.share }
        Grid {
            id: entryText
            visible: !root.upright
            columns: root.stacks ? 1 : 2
            columnSpacing: Math.round(6 * root.d)
            transform: Translate { id: arrival }
            verticalItemAlignment: Grid.AlignVCenter
            IrisText {
                width: Math.min(implicitWidth, Math.round(150 * root.d))
                text: root.lead
                elide: Text.ElideRight
                font.pixelSize: root.stacks ? IrisStyle.typeMeta : IrisStyle.typeFootnote
                font.weight: IrisStyle.weight(Font.DemiBold)
                color: IrisStyle.text
            }
            IrisText {
                text: root.gloss
                font.pixelSize: IrisStyle.typeCaption
                font.weight: IrisStyle.weight(Font.Medium)
                font.features: ({ "tnum": 1 })
                color: root.close ? root.mark : IrisStyle.textSecondary
            }
        }
        // On its side the entry is its mark and its hour; the day is its stamp.
        IslandFaceStamp { visible: root.upright && !root.named; face: root }
        Column {
            visible: root.upright && root.named
            spacing: Math.round(2 * root.d)
            MaterialSymbol {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.entry.running ? "timelapse" : "event"
                fill: 1
                iconSize: Math.round(16 * root.d)
                color: root.close ? root.mark : IrisStyle.text
            }
            IrisText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.entry.start > 0 ? IrisFaceData.clockText(new Date(root.entry.running ? root.entry.end : root.entry.start)) : root.weekday
                font.pixelSize: IrisStyle.typeCaption
                font.weight: IrisStyle.weight(Font.DemiBold)
                font.features: ({ "tnum": 1 })
                color: root.close ? root.mark : IrisStyle.textSecondary
            }
        }
    }
}
