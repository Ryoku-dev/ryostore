import QtQuick
import "Sprites.js" as Sprites

// A drawing of Sprites.js in half cells, sixteen by twelve, that moves only while it is seen.
Canvas {
    id: root

    property string name: ""
    property color tone: Tui.accent
    readonly property var frames: Sprites.of(root.name)
    property int at: 0
    // Half cells to a dot: 0.5 is a thumbnail, 1.5 a poster.
    property real grain: 1
    readonly property var rows: root.frames[root.at % Math.max(1, root.frames.length)] ?? []
    readonly property var tones: ({ "#": root.tone, "o": Tui.soft, "-": Tui.line, "*": Tui.yellow, "r": Tui.red, "g": Tui.green, "c": Tui.cyan })

    width: Math.round(Tui.cw * 16 * root.grain)
    height: Math.round(Tui.ch * 6 * root.grain)
    onNameChanged: root.at = 0
    readonly property var watched: [root.rows, root.tones, root.width, root.height]
    onWatchedChanged: root.requestPaint()
    onAvailableChanged: root.requestPaint()
    onVisibleChanged: root.requestPaint()
    Accessible.ignored: true
    Timer {
        interval: 800
        repeat: true
        running: root.visible && root.frames.length > 1 && Tui.motion > 0
        onTriggered: root.at++
    }
    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        for (let y = 0; y < root.rows.length; y++) {
            const from = Math.round(y * root.height / 12), to = Math.round((y + 1) * root.height / 12)
            for (let x = 0; x < root.rows[y].length; x++) {
                const tone = root.tones[root.rows[y][x]]
                if (!tone) continue
                ctx.fillStyle = tone
                const left = Math.round(x * root.width / 16)
                ctx.fillRect(left, from, Math.round((x + 1) * root.width / 16) - left, to - from)
            }
        }
    }
}
