import QtQuick

// The last readings of something, drawn in cells: braille dots, blocks, a line, or thin bars. Newest at the right.
Canvas {
    id: root

    property var values: []
    property string kind: Tui.graph
    property color tone: Tui.graphTone
    property bool heat: Tui.heat
    property real most: 1
    // Hangs from the top instead of standing on the floor.
    property bool upside: false

    readonly property var palette: [root.tone, Tui.green, Tui.yellow, Tui.red, Tui.track, root.heat, root.kind, Tui.cw, Tui.ch, root.width, root.height]
    onPaletteChanged: root.redraw()
    onValuesChanged: root.weigh()
    onMostChanged: root.weigh()
    onVisibleChanged: root.redraw()

    // It is painted when a dot of it changes, thirty times a second at most, and never unseen: a sound sends sixty
    // readings a second, and asking for a paint out of sight still redraws the whole window.
    readonly property bool dots: root.kind === "braille" || root.kind === "line"
    readonly property int up: root.dots ? 4 : 8
    property var levels: []
    property bool late: false
    Timer { id: pace; interval: 33; onTriggered: if (root.late) { root.late = false; root.weigh() } }
    function redraw(): void { root.levels = []; if (root.visible) { root.weigh(); root.requestPaint() } }
    function weigh(): void {
        if (!root.visible) return
        if (pace.running && root.levels.length > 0) { root.late = true; return }
        const count = Tui.cols(root.width) * (root.dots ? 2 : 1), most = Tui.rows(root.height) * root.up
        const list = root.values ?? [], from = list.length - count, top_ = root.most > 0 ? root.most : 1
        const now = []
        for (let i = 0; i < count; i++) {
            const v = Number(list[from + i])
            now.push(isNaN(v) ? 0 : Math.max(0, Math.min(most, Math.round(v / top_ * most))))
        }
        if (now.length === root.levels.length && now.every((level, i) => level === root.levels[i])) return
        root.levels = now
        root.requestPaint()
        pace.restart()
    }

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const cols = Tui.cols(root.width)
        const rows = Tui.rows(root.height)
        if (cols < 1 || rows < 1) return
        const dots = root.dots
        const across = dots ? 2 : 1
        const up = root.up
        const wide = Tui.cw / across
        const tall = Tui.ch / up
        const count = cols * across
        const levels = rows * up
        const levelAt = i => root.levels[i] ?? 0
        const colourAt = row => {
            const share = row / Math.max(1, levels - 1)
            return !root.heat ? root.tone : share > 0.8 ? Tui.red : share > 0.5 ? Tui.yellow : Tui.green
        }
        const yOf = level => root.upside ? level * tall : root.height - (level + 1) * tall
        // The floor, so an empty graph is still a graph.
        ctx.fillStyle = Tui.track
        for (let i = 0; i < count; i++) {
            if (levelAt(i) > 0) continue
            const y = yOf(0)
            if (dots) ctx.fillRect(Math.round(i * wide + wide * 0.3), Math.round(y + tall * 0.25), 1, 1)
            else ctx.fillRect(Math.round(i * wide), Math.round(root.upside ? 0 : root.height - 1), Math.ceil(wide) - 1, 1)
        }
        if (root.kind === "braille") {
            const size = Math.max(1, Math.floor(Math.min(wide, tall) * 0.62))
            for (let level = 0; level < levels; level++) {
                ctx.fillStyle = colourAt(level)
                for (let i = 0; i < count; i++)
                    if (levelAt(i) > level)
                        ctx.fillRect(Math.round(i * wide + (wide - size) / 2), Math.round(yOf(level) + (tall - size) / 2), size, size)
            }
            return
        }
        if (root.kind === "line") {
            let before = levelAt(0)
            for (let i = 0; i < count; i++) {
                const now = levelAt(i)
                if (now === 0 && before === 0) continue
                ctx.fillStyle = colourAt(now)
                const low = Math.min(now, before)
                const high = Math.max(now, before)
                const y = yOf(Math.max(0, high - 1))
                ctx.fillRect(Math.round(i * wide), Math.round(y), Math.ceil(wide), 2)
                if (high - low > 1) ctx.fillRect(Math.round(i * wide), Math.round(y), 1, Math.round((high - low) * tall))
                before = now
            }
            return
        }
        const inset = root.kind === "bars" ? Math.max(1, Math.floor(wide * 0.3)) : 0
        for (let i = 0; i < count; i++) {
            const now = levelAt(i)
            if (now === 0) continue
            for (let row = 0; row * up < now; row++) {
                const part = Math.min(up, now - row * up)
                ctx.fillStyle = colourAt(row * up + part)
                const height = Math.round(part * tall)
                const y = root.upside ? row * Tui.ch : root.height - row * Tui.ch - height
                ctx.fillRect(Math.round(i * wide), Math.round(y), Math.ceil(wide) - inset, height)
            }
        }
    }
}
