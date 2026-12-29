pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style
import "Skies.js" as Skies

// The desktop as a town: a building for each open window, a block for each workspace, the sky there is outside, and as
// much traffic in the street as goes through the network. A press on a building goes to its window.
Pane {
    id: root
    // Everything stands on half cells, near enough square.
    readonly property int across: root.cols
    readonly property int down: root.rows * 2
    readonly property real unit: Tui.ch / 2
    readonly property int ground: root.down - 2     // the street takes the last two

    // ── Who lives here ──────────────────────────────────────────────────
    readonly property var away: Array.from(MinimizedWindows.minimizedIds ?? [])
    readonly property var windows: {
        const order = {}, spaces = Array.from(NiriService.allWorkspaces ?? []), all = Array.from(NiriService.windows ?? [])
        // With the keys on this very surface, the window that had them last.
        const last = all.some(win => win.is_focused) ? -1 : spaces.find(space => space.is_focused)?.active_window_id ?? -1
        spaces.slice().sort((a, b) => String(a.output).localeCompare(String(b.output)) || a.idx - b.idx).forEach((space, i) => order[space.id] = i)
        return all.map(win => ({ id: win.id, app: String(win.app_id ?? ""), title: String(win.title ?? ""), focused: win.is_focused === true || win.id === last, urgent: win.is_urgent === true,
            dark: root.away.includes(win.id), block: root.away.includes(win.id) ? 1000 : order[win.workspace_id] ?? 999 })).sort((a, b) => a.block - b.block || a.id - b.id)
    }
    function hash(text: string): int { let sum = 7; for (let i = 0; i < text.length; i++) sum = (sum * 31 + text.charCodeAt(i)) % 100003; return sum }
    readonly property var buildings: {
        const count = root.windows.length
        if (count === 0) return []
        const blocks = new Set(root.windows.map(win => win.block)).size
        // As wide as there is room for, and an odd number of cells so that its windows sit in the middle.
        const room = Math.floor((root.across - 2 - (blocks - 1) * 2 + 1) / count) - 1
        const tall = root.ground - Math.max(4, Math.round(root.down * 0.3))
        const list = []
        let x = 0, block = root.windows[0].block
        for (const win of root.windows) {
            const seed = root.hash(win.app + win.id)
            const wide = Math.max(3, Math.min(room - (room % 2 === 0 ? 1 : 0), (room > 15 ? 11 : 7) + seed % 3 * 2))
            if (win.block !== block) { x += 2; block = win.block }
            const share = win.focused ? 1 : 0.42 + (seed % 7) * 0.075
            const high = Math.max(3, Math.round(tall * share))
            list.push({ win: win, seed: seed, x: x, w: wide, h: high, y: root.ground - high, hue: root.hash(win.app) % 6 })
            x += wide + 1
        }
        const over = Math.max(1, Math.floor((root.across - x + 1) / 2))
        return list.map(item => Object.assign(item, { x: item.x + over })).filter(item => item.x + item.w <= root.across)
    }

    // ── What the sky does ───────────────────────────────────────────────
    readonly property bool told: Weather.enabled && Weather.hasData
    readonly property bool night: Weather.isNightNow()
    readonly property var sky: root.told ? Skies.of(Weather.data?.wCode, root.night) : null
    readonly property bool wet: root.sky === Skies.skies.rain || root.sky === Skies.skies.storm
    readonly property bool white: root.sky === Skies.skies.snow
    readonly property int clouds: root.wet || root.white || root.sky === Skies.skies.cloud ? 4 : root.sky === Skies.skies.partly ? 2 : 0
    // On paper a lamp is lighter than its wall, not darker; and a palette without a yellow lights with the accent.
    readonly property bool paper: Tui.bg.hslLightness > 0.5
    readonly property color sun: Tui.yellow.hslSaturation < 0.15 ? Tui.accent : Tui.yellow
    // The sun by its own hours, the moon from dusk to dawn.
    readonly property real way: {
        const now = DateTime.clock.date
        return root.night ? ((now.getHours() + now.getMinutes() / 60 + 5) % 24) / 11 : Weather.sunProgress > 0 && Weather.sunProgress < 1 ? Weather.sunProgress : 0.5
    }

    status: root.buildings[root.at] && (root.active || root.pointed) ? AppSearch.appName(root.buildings[root.at].win.app) : root.windows.length > 0 ? String(root.windows.length) : ""
    rawStatus: true
    hints: root.windows.length > 0 ? "←→ " + Translation.tr("Window") + "  ⏎ " + Translation.tr("Go") : ""
    help: root.pointed && root.buildings[root.at] ? root.buildings[root.at].win.title : Translation.tr("Each open window is a building. The sky is the one outside, and the traffic is your network's.")
    wants: 14

    property int at: 0
    property bool pointed: false
    onBuildingsChanged: { root.at = Math.max(0, Math.min(root.at, root.buildings.length - 1)); still.requestPaint() }
    Component.onCompleted: { root.at = Math.max(0, root.buildings.findIndex(item => item.win.focused)); if (root.moves) NetworkTraffic.want(root) }
    onMovesChanged: root.moves ? NetworkTraffic.want(root) : NetworkTraffic.release(root)
    Component.onDestruction: NetworkTraffic.release(root)
    function use(item: var): void { if (!item) return; MinimizedWindows.reach(item.win.id); root.done() }
    function key(event: var): bool {
        const by = event.key === Qt.Key_Left || event.key === Qt.Key_H ? -1 : event.key === Qt.Key_Right || event.key === Qt.Key_L ? 1 : 0
        if (by !== 0 && root.buildings.length > 1) { root.pointed = true; root.at = (root.at + by + root.buildings.length) % root.buildings.length; return true }
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.use(root.buildings[root.at]); return root.buildings.length > 0 }
        return false
    }

    // ── What moves ──────────────────────────────────────────────────────
    readonly property bool moves: root.live && root.visible && Tui.motion > 0 && !GameMode.active
    property int tick: 0
    Timer { interval: root.desk ? 400 : 180; repeat: true; running: root.moves; onTriggered: root.tick++ }
    // From nobody at 2 KB/s to a jam at 20 MB/s.
    function cars(rate: real): int { return Math.max(0, Math.min(Math.floor(root.across / 8), Math.round((Math.log(Math.max(1, rate)) / Math.LN10 - 3.3) * 1.6))) }

    // The sky, the far town and the buildings, painted again only when one of them changes.
    Canvas {
        id: still
        width: root.across * Tui.cw
        height: root.rows * Tui.ch
        readonly property var watched: [root.buildings, root.sun, root.night, root.sky, Math.round(root.way * 40), Tui.bg, Tui.accent, Tui.fg, Tui.hues, width, height, root.at, root.pointed, root.active]
        onWatchedChanged: still.requestPaint()
        onAvailableChanged: still.requestPaint()
        onVisibleChanged: still.requestPaint()
        Accessible.ignored: true
        onPaint: {
            const ctx = still.getContext("2d")
            ctx.reset()
            const box = (x, y, w, h, tone) => {
                const left = Math.round(x * Tui.cw), top = Math.round(y * root.unit)
                ctx.fillStyle = tone
                ctx.fillRect(left, top, Math.round((x + w) * Tui.cw) - left, Math.round((y + h) * root.unit) - top)
            }
            const far = root.down - 3
            // Stars where they always are.
            if (root.night && root.clouds < 4) for (let i = 0; i < root.across * root.ground / 34; i++) {
                const seed = root.hash("star" + i * 7)
                ctx.fillStyle = seed % 5 === 0 ? Tui.fg : Tui.dim
                ctx.fillRect(Math.round(seed % root.across * Tui.cw + 3), Math.round((seed >> 5) % Math.max(1, Math.round(root.ground * 0.7)) * root.unit + 3), 2, 2)
            }
            // The sun, or the moon with a bite.
            if (root.clouds < 4) {
                const size = root.ground >= 18 ? 6 : 4
                const x = Math.round(2 + root.way * (root.across - size - 4)), y = Math.max(0, Math.round((1 - Math.sin(Math.min(1, root.way) * Math.PI)) * root.ground * 0.45))
                const tone = root.night && !root.paper ? Tui.fg : root.sun
                const disc = (x, y, tone) => { box(x + size / 2 - 1, y, 2, size, tone); if (size > 4) box(x + 1, y + 1, size - 2, size - 2, tone); box(x, y + size / 2 - 1, size, 2, tone) }
                disc(x, y, tone)
                if (root.night) disc(x + 2, y - 1, Tui.bg)
            }
            const mist = ColorUtils.mix(Tui.soft, Tui.bg, 0.4)
            for (let i = 0; i < root.clouds; i++) {
                const seed = root.hash("cloud" + i * 13), x = (seed % 7 + i * root.across / root.clouds) % Math.max(1, root.across - 9), y = 1 + seed % 3
                box(x + 2, y, 4, 1, mist)
                box(x, y + 1, 9, 1, mist)
            }
            if (root.sky === Skies.skies.fog) for (let y = 2; y < root.ground; y += 3) box(y % 2 * 3, y, root.across - 6, 0.34, mist)
            // The rest of the town, always there.
            const behind = ColorUtils.mix(Tui.line, Tui.bg, 0.45)
            for (let x = 0, i = 0; x < root.across; i++) {
                const seed = root.hash("far" + i * 3), w = 3 + seed % 4, h = Math.max(2, Math.round(root.ground * (0.16 + seed % 5 * 0.05)))
                box(x, root.ground - h, w, h, behind)
                x += w
            }
            root.buildings.forEach((item, i) => {
                const here = i === root.at && (root.pointed || root.active)
                const hue = item.win.urgent ? Tui.red : item.win.focused ? Tui.accent : Tui.hues[item.hue]
                const wall = item.win.dark ? Tui.track : ColorUtils.mix(hue, Tui.bg, here ? 0.62 : item.win.focused ? 0.5 : root.night ? 0.26 : 0.4)
                const light = root.paper ? Tui.bg : item.win.focused ? Tui.fg : root.night ? Tui.yellow : ColorUtils.mix(Tui.fg, wall, 0.55)
                const off = root.paper ? ColorUtils.mix(Tui.fg, wall, 0.3) : ColorUtils.mix(Tui.bg, wall, 0.45)
                box(item.x, item.y, item.w, item.h, wall)
                // A roof of its own: a step, a tank or a mast.
                const roof = item.seed % 4
                if (item.y > 2 && item.w > 3) {
                    if (roof === 1) box(item.x + 1, item.y - 1, item.w - 2, 1, wall)
                    else if (roof === 2) box(item.x + item.w - 3, item.y - 1, 2, 1, wall)
                    if (roof === 3 || item.win.focused) box(item.x + Math.floor(item.w / 2) + 0.4, item.y - 2, 0.25, 2, wall)
                }
                for (let y = item.y + 1; y < root.ground - 1; y += 2) for (let x = item.x + 1; x < item.x + item.w - 1; x += 2) {
                    const lit = !item.win.dark && root.hash(item.seed + "." + x + "." + y) % 10 < (item.win.focused ? 9 : root.night ? 5 : 2)
                    box(x + 0.12, y + 0.12, 0.76, 0.76, lit ? light : off)
                }
                if (here) box(item.x, root.ground - 0.3, item.w, 0.3, Tui.accent)
            })
            box(0, root.ground, root.across, 2, Tui.track)
            for (let x = 1; x < root.across; x += 4) box(x, root.ground + 0.92, 1.6, 0.16, Tui.line)
        }
    }
    // The light on the mast of the window in use.
    Repeater {
        model: root.buildings.filter(item => (item.win.focused || item.win.urgent) && item.y > 2 && item.w > 3)
        Rectangle {
            required property var modelData
            visible: root.tick % 8 < 5
            x: Math.round((modelData.x + Math.floor(modelData.w / 2) + 0.4) * Tui.cw) - 1
            y: Math.round((modelData.y - 2) * root.unit) - 2
            width: 4
            height: 4
            color: Tui.red
        }
    }
    Repeater {
        model: root.wet || root.white ? Math.min(60, Math.round(root.across * root.ground / 30)) : 0
        Rectangle {
            required property int index
            readonly property int seed: root.hash("drop" + index * 11)
            readonly property int fall: Math.max(1, root.ground)
            x: Math.round((seed % root.across + (root.white ? Math.sin((root.tick + seed) / 5) * 0.6 : 0)) * Tui.cw + Tui.cw / 2)
            y: Math.round(((seed >> 3) + root.tick * (root.white ? 0.34 : 1.5)) % fall * root.unit)
            width: root.white ? 3 : 1
            height: root.white ? 3 : Math.round(root.unit * 0.7)
            color: root.white ? Tui.fg : ColorUtils.mix(Tui.hues[3], Tui.fg, 0.7)
        }
    }
    component Lane: Repeater {
        id: lane
        property bool back: false
        property real rate: 0
        model: root.cars(lane.rate)
        Rectangle {
            required property int index
            readonly property int seed: root.hash((lane.back ? "in" : "out") + index * 5)
            readonly property int length: root.across + 4
            readonly property real gone: (seed + root.tick * (0.7 + seed % 3 * 0.12)) % length
            x: Math.round((lane.back ? length - gone - 4 : gone - 3) * Tui.cw)
            y: Math.round((root.ground + (lane.back ? 1 : 0) + 0.2) * root.unit)
            width: Tui.cw * 2
            height: Math.round(root.unit * 0.6)
            color: Tui.hues[seed % 6]
            Rectangle { x: lane.back ? 0 : parent.width - width; width: 2; height: parent.height; color: Tui.fg }
        }
    }
    Item {
        anchors.fill: still
        clip: true
        Lane { back: true; rate: NetworkTraffic.down }
        Lane { rate: NetworkTraffic.up }
    }
    Repeater {
        model: root.buildings.length
        THand {
            id: door
            required property int index
            readonly property var item: root.buildings[door.index] ?? null
            enabled: !root.desk
            x: (door.item?.x ?? 0) * Tui.cw
            y: ((door.item?.y ?? 0) - 1) * root.unit
            width: ((door.item?.w ?? 0) + 1) * Tui.cw
            height: ((door.item?.h ?? 0) + 1) * root.unit
            onOverChanged: { if (door.over) { root.at = door.index; root.pointed = true } else if (root.at === door.index) root.pointed = false }
            onClicked: root.use(door.item)
            Accessible.role: Accessible.Button
            Accessible.name: door.item?.win.title ?? ""
        }
    }
}
