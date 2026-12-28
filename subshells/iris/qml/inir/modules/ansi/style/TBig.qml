import QtQuick
import "Letters.js" as Letters

// Words tall as a poster, built from half cells the way a terminal builds them. Rows of five, one more for each step up.
Canvas {
    id: root

    property string text: ""
    property color tone: Tui.figureTone
    property string kind: Tui.digits
    // Half cells per dot.
    property int size: 1
    readonly property int unitW: Tui.cw * root.size
    readonly property int unitH: Math.round(Tui.ch / 2) * root.size
    readonly property var glyphs: Array.from(root.text.toUpperCase()).map(c => Letters.of(c))
    readonly property int dots: root.glyphs.reduce((sum, glyph) => sum + glyph[0].length + 1, -1)
    // The biggest size that fits a room.
    function fit(width: real, height: real): int {
        return Math.max(1, Math.min(Math.floor(width / Math.max(1, root.dots * Tui.cw)), Math.floor(height / (Math.round(Tui.ch / 2) * 5))))
    }

    // Here and not a closure per letter in onPaint: Qt 6.12.0 could crash making its scope.
    function lit(glyph: var, x: int, y: int): bool {
        return y >= 0 && y < 5 && x >= 0 && x < glyph[0].length && glyph[y][x] === "#"
    }

    width: Math.max(1, root.dots * root.unitW)
    height: root.unitH * 5
    readonly property var watched: [root.text, root.tone, root.kind, root.unitW, root.unitH]
    onWatchedChanged: root.requestPaint()
    onAvailableChanged: root.requestPaint()
    onVisibleChanged: root.requestPaint()
    Accessible.role: Accessible.StaticText
    Accessible.name: root.text

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const w = root.unitW
        const h = root.unitH
        let left = 0
        ctx.fillStyle = root.tone
        ctx.strokeStyle = root.tone
        for (const glyph of root.glyphs) {
            for (let y = 0; y < 5; y++) {
                for (let x = 0; x < glyph[0].length; x++) {
                    if (!root.lit(glyph, x, y)) continue
                    const px = (left + x) * w
                    const py = y * h
                    if (root.kind === "dots") {
                        const r = Math.min(w, h) * 0.36
                        ctx.beginPath()
                        ctx.arc(px + w / 2, py + h / 2, r, 0, Math.PI * 2)
                        ctx.fill()
                    } else if (root.kind === "outline") {
                        const t = Math.max(1, Math.round(w / 7))
                        if (!root.lit(glyph, x, y - 1)) ctx.fillRect(px, py, w, t)
                        if (!root.lit(glyph, x, y + 1)) ctx.fillRect(px, py + h - t, w, t)
                        if (!root.lit(glyph, x - 1, y)) ctx.fillRect(px, py, t, h)
                        if (!root.lit(glyph, x + 1, y)) ctx.fillRect(px + w - t, py, t, h)
                        if (root.lit(glyph, x - 1, y) && root.lit(glyph, x, y - 1) && !root.lit(glyph, x - 1, y - 1)) ctx.fillRect(px, py, t, t)
                        if (root.lit(glyph, x + 1, y) && root.lit(glyph, x, y - 1) && !root.lit(glyph, x + 1, y - 1)) ctx.fillRect(px + w - t, py, t, t)
                        if (root.lit(glyph, x - 1, y) && root.lit(glyph, x, y + 1) && !root.lit(glyph, x - 1, y + 1)) ctx.fillRect(px, py + h - t, t, t)
                        if (root.lit(glyph, x + 1, y) && root.lit(glyph, x, y + 1) && !root.lit(glyph, x + 1, y + 1)) ctx.fillRect(px + w - t, py + h - t, t, t)
                    } else if (root.kind === "thin") {
                        const t = Math.max(2, Math.round(w / 4))
                        const cx = px + Math.round((w - t) / 2)
                        const cy = py + Math.round((h - t) / 2)
                        ctx.fillRect(cx, cy, t, t)
                        if (root.lit(glyph, x + 1, y)) ctx.fillRect(cx, cy, w, t)
                        if (root.lit(glyph, x, y + 1)) ctx.fillRect(cx, cy, t, h)
                    } else if (root.kind === "shade") {
                        // Lit from above: solid rows, then thinner and thinner dots.
                        const step = Math.max(2, Math.round(w / 4))
                        for (let sy = 0; sy < h; sy += step)
                            for (let sx = 0; sx < w; sx += step) {
                                const depth = (y * h + sy) / (h * 5)
                                const odd = ((sx + sy) / step) % 2
                                if (depth < 0.42 || (depth < 0.74 && !odd) || (!odd && (sy / step) % 2 === 0))
                                    ctx.fillRect(px + sx, py + sy, Math.min(step, w - sx), Math.min(step, h - sy))
                            }
                    } else {
                        ctx.fillRect(px, py, w, h)
                    }
                }
            }
            left += glyph[0].length + 1
        }
    }
}
