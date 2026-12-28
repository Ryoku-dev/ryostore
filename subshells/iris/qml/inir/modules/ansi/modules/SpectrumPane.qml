import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ansi.style

// The sound in the room, as columns of cells.
Pane {
    id: root
    property bool quiet: false
    readonly property string own: String(root.pick("ansi.graph", "auto"))
    readonly property string look: Tui.graphs.includes(root.own) ? root.own : Tui.graph
    readonly property int bars: Math.max(4, Math.min(100, root.look === "braille" || root.look === "line" ? root.cols * 2 : root.cols))
    CavaProcess { id: sound; active: root.live && root.visible; sampleCount: root.bars }
    TGraph {
        anchors.fill: parent
        kind: root.look
        most: Math.max(1, sound.normalizationCeiling)
        values: {
            const points = sound.points
            if (points.length === 0) return []
            const want = root.bars
            const out = []
            for (let i = 0; i < want; i++) out.push(points[Math.min(points.length - 1, Math.floor(i * points.length / want))])
            return out
        }
    }
    TEmpty {
        anchors.centerIn: parent
        visible: !root.quiet && !sound.audioSignalActive
        cols: root.cols
        rows: root.rows - 1
        say: Translation.tr("Silence")
        drawing: "speaker"
    }
}
