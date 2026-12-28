.pragma library

// The free contour of a resting body: a rounded box, open on the sides welded to a screen edge or a wall. The faces that
// draw on the Island's rim (Aura, Comet, Lumen, Glyph) read it, so their light runs where the body really ends.

const order = ["top", "right", "bottom", "left"]

// Points clockwise. A whole rim starts at the middle of its top; an open one where it leaves the weld.
function outline(w, h, r, weld) {
    const welded = order.map(side => (weld ?? []).includes(side))
    r = Math.max(0, Math.min(r, w / 2, h / 2))
    // Each corner stands after its side: top's is the top right one.
    const corners = [[w - r, r], [w - r, h - r], [r, h - r], [r, r]]
    const square = [[w, 0], [w, h], [0, h], [0, 0]]
    const ends = [[[r, 0], [w - r, 0]], [[w, r], [w, h - r]], [[w - r, h], [r, h]], [[0, h - r], [0, r]]]
    const steps = 14
    const points = []
    function turn(i) {
        for (let k = 1; k <= steps; k++) {
            const a = (i - 1) * Math.PI / 2 + k / steps * Math.PI / 2
            points.push([corners[i][0] + r * Math.cos(a), corners[i][1] + r * Math.sin(a)])
        }
    }
    const open = welded.includes(true)
    if (!open) {
        points.push([w / 2, 0], ends[0][1])
        for (let i = 0; i < 4; i++) {
            turn(i)
            points.push(i < 3 ? ends[i + 1][1] : [w / 2, 0])
        }
    } else {
        let first = 0
        for (let i = 0; i < 4; i++)
            if (!welded[i] && welded[(i + 3) % 4]) first = i
        points.push(square[(first + 3) % 4])
        for (let n = 0; n < 4; n++) {
            const i = (first + n) % 4
            const last = welded[(i + 1) % 4]
            points.push(last ? square[i] : ends[i][1])
            if (last) break
            turn(i)
        }
    }
    const sums = [0]
    for (let i = 1; i < points.length; i++)
        sums.push(sums[i - 1] + Math.hypot(points[i][0] - points[i - 1][0], points[i][1] - points[i - 1][1]))
    return { points: points, sums: sums, total: sums[sums.length - 1], open: open }
}

// The point a share of the way along; a whole rim wraps, an open one stops at its ends.
function pointOn(edge, t) {
    t = edge.open ? Math.max(0, Math.min(1, t)) : ((t % 1) + 1) % 1
    const s = t * edge.total
    let i = 1
    while (i < edge.points.length - 1 && edge.sums[i] < s) i++
    const span = edge.sums[i] - edge.sums[i - 1]
    const k = span > 0 ? (s - edge.sums[i - 1]) / span : 0
    const a = edge.points[i - 1], b = edge.points[i]
    return { x: a[0] + (b[0] - a[0]) * k, y: a[1] + (b[1] - a[1]) * k }
}

// A stretch of it as points, from one share to another.
function run(edge, from, to, steps) {
    const out = []
    for (let i = 0; i <= steps; i++) {
        const p = pointOn(edge, from + (to - from) * i / steps)
        out.push(Qt.point(p.x, p.y))
    }
    return out
}
