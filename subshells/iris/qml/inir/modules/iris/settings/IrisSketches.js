.pragma library

const desk = [
    { x: 0, y: 0, w: 1, h: 1, a: 0.07, r: 0.05 },
    { x: 0.16, y: 0.36, w: 0.68, h: 0.52, a: 0.1, r: 0.03 }
]

const layouts = {
    island: [{ x: 0.37, y: 0.05, w: 0.26, h: 0.12, r: 0.5, tone: "accent" }],
    left: [{ x: 0, y: 0, w: 0.36, h: 0.14, r: 0.05, tone: "accent" }],
    right: [{ x: 0.64, y: 0, w: 0.36, h: 0.14, r: 0.05, tone: "accent" }],
    full: [
        { x: 0, y: 0, w: 1, h: 0.1, a: 0.26 },
        { x: 0.04, y: 0.035, w: 0.1, h: 0.03, a: 0.45, r: 0.01 },
        { x: 0.82, y: 0.035, w: 0.14, h: 0.03, a: 0.45, r: 0.01 },
        { x: 0.37, y: 0, w: 0.26, h: 0.17, r: 0.05, tone: "accent" }
    ],
    capsule: [
        { x: 0.16, y: 0.05, w: 0.68, h: 0.14, r: 0.5, a: 0.3 },
        { x: 0.21, y: 0.095, w: 0.09, h: 0.05, r: 0.5, a: 0.5 },
        { x: 0.69, y: 0.095, w: 0.1, h: 0.05, r: 0.5, a: 0.5 },
        { x: 0.36, y: 0.07, w: 0.28, h: 0.1, r: 0.5, tone: "accent" }
    ],
    pods: [
        { x: 0.03, y: 0.05, w: 0.26, h: 0.12, r: 0.5, a: 0.3 },
        { x: 0.33, y: 0.05, w: 0.34, h: 0.12, r: 0.5, tone: "accent" },
        { x: 0.71, y: 0.05, w: 0.26, h: 0.12, r: 0.5, a: 0.3 }
    ],
    menubar: [
        { x: 0, y: 0, w: 1, h: 0.07, a: 0.24 },
        { x: 0.03, y: 0.025, w: 0.05, h: 0.02, a: 0.5, r: 0.01 },
        { x: 0.1, y: 0.025, w: 0.12, h: 0.02, a: 0.35, r: 0.01 },
        { x: 0.8, y: 0.025, w: 0.17, h: 0.02, a: 0.35, r: 0.01 },
        { x: 0.41, y: 0, w: 0.18, h: 0.12, r: 0.04, tone: "accent" }
    ]
}

function onEdge(shape, edge) {
    if (edge === "bottom") return Object.assign({}, shape, { y: 1 - shape.y - shape.h })
    if (edge !== "left" && edge !== "right") return shape
    const w = shape.h * 0.6
    const x = edge === "left" ? shape.y * 0.6 : 1 - shape.y * 0.6 - w
    return Object.assign({}, shape, { x: x, y: shape.x, w: w, h: shape.w })
}

function islandLayout(value, edge) {
    return desk.concat((layouts[value] ?? layouts.island).map(shape => onEdge(shape, edge)))
}

const pieceWidth = { window: 0.12, time: 0.06, media: 0.11, visualizer: 0.06, workspaces: 0.09, "|": 0.004 }

function piece(id, x) {
    if (id === "workspaces") return [0, 1, 2].map(i => ({ x: x + i * 0.034, y: 0.14, w: 0.022, h: 0.065, r: 0.5, a: i === 0 ? 0.75 : 0.35 }))
    if (id === "visualizer") return [0.5, 0.9, 0.65, 0.35].map((level, i) => ({ x: x + i * 0.016, y: 0.29 - 0.2 * level, w: 0.009, h: 0.2 * level, r: 0.5, a: 0.55 }))
    if (id === "media") return [{ x: x, y: 0.1, w: 0.035, h: 0.14, r: 0.008, a: 0.5 }, { x: x + 0.045, y: 0.15, w: 0.065, h: 0.05, r: 0.01, a: 0.35 }]
    if (id === "window" || id === "time") return [{ x: x, y: 0.15, w: pieceWidth[id], h: 0.05, r: 0.01, a: 0.4 }]
    if (id === "|") return [{ x: x, y: 0.09, w: 0.004, h: 0.16, a: 0.3 }]
    return [{ x: x, y: 0.11, w: 0.036, h: 0.12, r: 0.01, a: 0.42 }]
}

function widthOf(id) { return id === "island" ? 0.22 : pieceWidth[id] ?? 0.036 }

function zone(ids, from, towards) {
    const gap = 0.014
    const out = []
    let x = from
    for (const id of towards > 0 ? ids : ids.slice().reverse()) {
        const w = widthOf(id)
        const left = towards > 0 ? x : x - w
        out.push(...(id === "island" ? [{ x: left, y: 0.04, w: w, h: 0.4, r: 0.5, tone: "accent" }] : piece(id, left)))
        x = towards > 0 ? x + w + gap : x - w - gap
    }
    return out
}

function barArrangement(zones) {
    const centre = zones[2] ?? []
    const span = centre.reduce((sum, id) => sum + widthOf(id), 0) + 0.014 * Math.max(0, centre.length - 1)
    return [
        { x: 0, y: 0, w: 1, h: 1, a: 0.07, r: 0.03 },
        { x: 0.1, y: 0.62, w: 0.8, h: 0.38, a: 0.1, r: 0.02 },
        { x: 0, y: 0, w: 1, h: 0.34, a: 0.2 }
    ].concat(zone(zones[0] ?? [], 0.025, 1), zone(zones[1] ?? [], 0.23, 1), zone(centre, 0.5 - span / 2, 1), zone(zones[3] ?? [], 0.77, -1), zone(zones[4] ?? [], 0.975, -1))
}

// Where a thing lands on the screen, drawn on it: the Dock or the Island on an edge, a notice in a corner, how a picture
// fills. Null when the choice is not a place.
const spot = {
    top: [0.5, 0], topCenter: [0.5, 0], bottom: [0.5, 1], bottomCenter: [0.5, 1], left: [0, 0.5], right: [1, 0.5],
    topLeft: [0, 0], topRight: [1, 0], bottomLeft: [0, 1], bottomRight: [1, 1], island: [0.5, 0]
}
function at(where, w, h, edge) {
    const p = spot[where]
    return { x: edge + p[0] * (1 - w - 2 * edge), y: edge * 1.6 + p[1] * (1 - h - 3.2 * edge), w: w, h: h }
}
function along(where, long, thick, edge) {
    return where === "left" || where === "right" ? at(where, thick * 0.62, long * 1.15, edge) : at(where, long, thick, edge)
}
function rounded(shape, r, rest) { return Object.assign(shape, { r: r }, rest) }

function scene(path, value) {
    value = String(value)
    const pill = rounded(along("top", 0.2, 0.09, 0.035), 0.5, { a: 0.5 })
    if (path === "iris.dock.position") {
        const where = value === "auto" ? "bottom" : value
        if (!spot[where]) return null
        const dock = rounded(along(where, 0.46, 0.15, 0.035), 0.06, { tone: "accent" })
        const upright = where === "left" || where === "right"
        const apps = [0, 1, 2, 3].map(i => upright
            ? { x: dock.x + dock.w * 0.24, y: dock.y + dock.h * (0.1 + i * 0.215), w: dock.w * 0.52, h: dock.h * 0.14, r: 0.02, a: 0.9, on: true }
            : { x: dock.x + dock.w * (0.08 + i * 0.225), y: dock.y + dock.h * 0.24, w: dock.w * 0.14, h: dock.h * 0.52, r: 0.02, a: 0.9, on: true })
        return (value === "auto" ? [pill] : []).concat([dock], apps)
    }
    if (path === "iris.bar.position" && spot[value]) return [rounded(along(value, 0.34, 0.13, 0.035), 0.5, { tone: "accent" })]
    if (path === "iris.notifications.position" && spot[value]) {
        if (value === "island") return [rounded({ x: 0.27, y: 0.056, w: 0.46, h: 0.3 }, 0.06, { tone: "accent" }),
            { x: 0.32, y: 0.12, w: 0.09, h: 0.17, r: 0.03, a: 0.9, on: true }, { x: 0.45, y: 0.14, w: 0.2, h: 0.045, r: 0.02, a: 0.9, on: true }, { x: 0.45, y: 0.225, w: 0.14, h: 0.04, r: 0.02, a: 0.55, on: true }]
        const card = rounded(at(value, 0.38, 0.26, 0.045), 0.04, { tone: "accent" })
        return [pill, card, { x: card.x + 0.035, y: card.y + 0.055, w: 0.07, h: 0.14, r: 0.02, a: 0.9, on: true },
            { x: card.x + 0.13, y: card.y + 0.07, w: 0.18, h: 0.045, r: 0.02, a: 0.9, on: true }, { x: card.x + 0.13, y: card.y + 0.15, w: 0.12, h: 0.04, r: 0.02, a: 0.55, on: true }]
    }
    if (path === "iris.orbit.hotCornerAt") {
        const where = value === "auto" ? "topLeft" : value
        if (!spot[where]) return null
        const p = spot[where]
        return [0.44, 0.22].map((w, i) => ({ x: p[0] - w / 2, y: p[1] - w * 0.83, w: w, h: w * 1.66, r: 0.5, tone: "accent", a: i ? 1 : 0.4 }))
    }
    if (path === "background.transition.direction" && spot[value]) {
        const side = value === "left" ? { x: 0, y: 0, w: 0.44, h: 1 } : value === "right" ? { x: 0.56, y: 0, w: 0.44, h: 1 }
            : value === "top" ? { x: 0, y: 0, w: 1, h: 0.44 } : { x: 0, y: 0.56, w: 1, h: 0.44 }
        return [Object.assign(side, { tone: "accent", a: 0.86 })]
    }
    return null
}

// A player card: its cover, whole, as a disc, or coming apart toward the words.
function cover(value) {
    const words = [{ x: 0.56, y: 0.36, w: 0.34, h: 0.08, r: 0.02, a: 0.85 }, { x: 0.56, y: 0.53, w: 0.22, h: 0.06, r: 0.02, a: 0.45 }]
    const card = { x: 0.04, y: 0.12, w: 0.92, h: 0.76, r: 0.08, a: 0.1 }
    if (value === "round") return [card, { x: 0.12, y: 0.25, w: 0.31, h: 0.5, r: 0.5, tone: "accent" }].concat(words)
    if (value === "tile") return [card, { x: 0.12, y: 0.25, w: 0.31, h: 0.5, r: 0.05, tone: "accent" }].concat(words)
    const out = [card, { x: 0.04, y: 0.12, w: 0.22, h: 0.76, r: 0.08, tone: "accent" }]
    for (let col = 0; col < 7; col++) for (let row = 0; row < 9; row++) {
        const left = 1 - col / 7, size = 0.034 * (0.35 + 0.65 * left)
        if (col > 3 && (row * 5 + col * 3) % 7 > 7 * left + 1) continue
        out.push({ x: 0.262 + col * 0.04, y: 0.15 + row * 0.079 + (0.052 - size * 1.5) / 2, w: size, h: size * 1.6, r: 0.5, tone: "accent", a: 0.35 + 0.65 * left })
    }
    return out.concat(words)
}

// A step in time as a path: 0..1 across, 0..1 up (a spring passes 1 and comes back).
function bezierPath(c) {
    const out = []
    for (let i = 0; i <= 40; i++) {
        const t = i / 40, u = 1 - t
        out.push({ x: 3 * u * u * t * c[0] + 3 * u * t * t * c[2] + t * t * t, y: 3 * u * u * t * c[1] + 3 * u * t * t * c[3] + t * t * t })
    }
    return out
}
function springPath(response, bounce, longest) {
    const zeta = Math.max(0.2, 1 - bounce), omega = 2 * Math.PI / (response * 0.62)
    const out = []
    for (let i = 0; i <= 60; i++) {
        const t = i / 60 * longest
        let y
        if (zeta < 1) {
            const damped = omega * Math.sqrt(1 - zeta * zeta)
            y = 1 - Math.exp(-zeta * omega * t) * (Math.cos(damped * t) + zeta * omega / damped * Math.sin(damped * t))
        } else y = 1 - Math.exp(-omega * t) * (1 + omega * t)
        out.push({ x: t / longest, y: y })
    }
    return out
}
