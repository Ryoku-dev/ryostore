pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.frame
import inir.modules.iris.pieces
import inir.modules.iris.state
import inir.modules.iris.settings

Item {
    id: root
    readonly property string irisPlace: "cards"

    required property var modelData
    readonly property string screenName: root.modelData?.name ?? ""
    readonly property bool occupied: root.anyFloating || root.drag !== null || landing.running || root.cardPresent
    property bool suppressed: false
    property bool zonedBar: false
    property var barTarget: null
    property var editOccluders: []
    function coveredByEditor(x: real, y: real, w: real, h: real): bool {
        return root.editOccluders.some(r => r && r.width > 0 && r.height > 0
            && x < r.x + r.width && x + w > r.x && y < r.y + r.height && y + h > r.y)
    }
    readonly property real d: IrisStyle.density
    readonly property var options: Config.options?.iris?.bubbles ?? ({})
    readonly property var islandSlots: IrisPieces.slotIds
    readonly property var extraKinds: IrisPieces.extraIds
    readonly property var allSlots: root.islandSlots.concat(root.extraKinds.map(kind => "extra-" + kind),
        IrisPieces.appPieceIds(), root.trayAppSlots)
    // Floating bubbles only on the screens the person chose (IrisFrame owns which): elsewhere no bubble, line or plate
    // stands, so the frame draws no strip for them either.
    function bubblesOn(name: string): bool { return IrisFrame.bubblesOn(name) }
    readonly property bool bubblesHere: root.bubblesOn(root.screenName)
    onBubblesHereChanged: absorbedPublish.restart()
    // A keybind's card or menu opens on the focused screen, or on the first one that shows bubbles.
    readonly property bool answersBubbles: {
        const focused = GlobalStates.focusedScreen?.name ?? ""
        if (root.bubblesOn(focused)) return root.screenName === focused
        return (Quickshell.screens.find(s => root.bubblesOn(s?.name ?? ""))?.name ?? "") === root.screenName
    }
    function isExtra(slot: string): bool { return slot.startsWith("extra-") }
    function isApp(slot: string): bool { return IrisPieces.isApp(slot) }
    readonly property bool trayAppsFace: String(Config.options?.iris?.tray?.face ?? "apps") === "apps"
    readonly property var trayApps: !root.trayAppsFace ? [] : SystemTray.items.values.filter(item => item && item.id
        && (!(Config.options?.iris?.tray?.hidePassive ?? false) || item.status !== Status.Passive))
    readonly property var trayAppSlots: root.trayApps.map((item, index) => "trayApp:" + index)
    function isTrayApp(slot: string): bool { return slot.startsWith("trayApp:") }
    function trayItemOf(slot: string): var { return root.trayApps[Number(slot.slice(8))] ?? null }
    readonly property string trayOwner: {
        const owners = ["extra-tray"].concat(root.islandSlots)
        return owners.find(slot => root.baseKindOf(slot) === "tray" && root.configuredPlace(slot) !== "island"
            && !root.absorption.bySlot[slot]) ?? ""
    }
    function ownerSlot(slot: string): string { return root.isTrayApp(slot) && root.trayOwner.length > 0 ? root.trayOwner : slot }
    readonly property bool trayAppsShown: root.trayApps.length > 0 && root.trayOwner.length > 0
    readonly property string trayPlace: root.trayOwner.length > 0 ? root.configuredPlace(root.trayOwner) : ""
    readonly property bool trayGrouped: root.trayAppsShown
        && (root.trayPlace.startsWith("edge:") || !root.zones.some(z => z.zone === root.trayPlace))
    readonly property bool trayStacks: root.trayPlace === "edge:left" || root.trayPlace === "edge:right"
    function optionsFor(slot: string): var {
        slot = root.ownerSlot(slot)
        if (root.isApp(slot)) return IrisPieces.appEntry(IrisPieces.appIdOf(slot))
        return root.isExtra(slot) ? root.options?.extras?.[slot.slice(6)] : root.options?.[slot]
    }
    function configPath(slot: string): string {
        slot = root.ownerSlot(slot)
        return IrisPieces.configPath(root.isExtra(slot) ? slot.slice(6) : slot)
    }
    function placeName(slot: string): string {
        return root.absorption.bySlot[slot] ? "island" : root.configuredPlace(slot)
    }
    function configuredPlace(slot: string): string {
        slot = root.ownerSlot(slot)
        const o = root.optionsFor(slot)
        if (root.isApp(slot)) return String(o?.place ?? IrisPieces.defaultPlace)
        if (root.isExtra(slot)) return IrisFrame.extraOn(root.options?.extras, slot.slice(6)) && !IrisPieces.listedOnIsland(slot.slice(6))
            ? String(o?.place ?? IrisPieces.defaultPlace) : "island"
        return String(o?.place ?? "island")
    }
    function kindOf(slot: string): string {
        if (root.isTrayApp(slot)) return root.trayAppsShown ? "trayApp" : ""
        if (slot === root.trayOwner && root.trayAppsShown) return ""
        return root.baseKindOf(slot)
    }
    function baseKindOf(slot: string): string {
        if (root.isTrayApp(slot)) return ""
        if (root.isApp(slot)) return "app"
        if (!root.isExtra(slot)) {
            const kind = String(root.kinds[slot] ?? "")
            return kind === "workspaces" && !CompositorService.isNiri ? "" : kind
        }
        const kind = slot.slice(6)
        return IrisPieces.available(kind) ? kind : ""
    }
    readonly property bool anyFloating: root.allSlots.some(slot => root.placeName(slot) !== "island")
    readonly property var kinds: IrisState.bubbleKinds?.[root.screenName] ?? ({})
    readonly property var island: IrisState.islandGeometry?.[root.screenName] ?? null
    readonly property var drag: IrisState.bubbleDrag && IrisState.bubbleDrag.screen === root.screenName
        ? IrisState.bubbleDrag : null
    readonly property bool carryingIsland: root.drag?.slot === "island"
    readonly property real size: Math.round((root.island?.bubble ?? Math.round(40 * root.d)) * Math.max(0.6, Math.min(1.4, Number(root.options?.scale ?? 100) / 100)))
    readonly property real margin: Math.round(Math.max(0, Number(root.options?.edgeGap ?? 20)) * root.d) + IrisFrame.band
    readonly property real snapDistance: Math.round(110 * root.d)
    readonly property real attachDistance: Math.round(80 * root.d)
    readonly property bool barred: Boolean(root.options?.cluster ?? true)
    readonly property real looseGap: Math.round(8 * root.d)
    readonly property real barGap: Math.round(4 * root.d)
    readonly property real barPad: Math.round(6 * root.d)
    readonly property real absorbRange: root.size * 1.6
    property var liveCentres: ({})
    function publishCentre(slot: string, x: real, y: real): void {
        const next = Object.assign({}, root.liveCentres)
        next[slot] = Qt.point(x, y)
        root.liveCentres = next
    }
    function liveCentre(slot: string): point {
        return root.liveCentres[slot] ?? root.placeOf(slot)
    }
    readonly property var spans: {
        const out = {}
        for (const zone of Object.keys(root.lines)) out[zone] = root.spanOf(zone)
        if (root.trayGrouped) out.tray = root.spanOf("tray")
        return out
    }
    function barSpan(zone: string): var { return root.spans[zone] ?? null }
    function spanOf(zone: string): var {
        const line = root.lineFor(zone)
        if (line.length < 2) return null
        const stacks = zone === "tray" ? root.trayStacks : root.stacks(zone)
        let lo = Infinity;
        let hi = -Infinity;
        let crossSum = 0;
        for (const slot of line) {
            const rest = root.placeOf(slot)
            const main = stacks ? rest.y : rest.x
            lo = Math.min(lo, main)
            hi = Math.max(hi, main)
            crossSum += stacks ? rest.x : rest.y
        }
        return { lo: lo, hi: hi, cross: crossSum / line.length, stacks: stacks }
    }
    function absorbOf(slot: string): real {
        const span = root.barSpan(root.plateKey(slot))
        if (!span) return 0
        const live = root.liveCentres[slot]
        if (!live) return 1
        const main = span.stacks ? live.y : live.x
        const cross = span.stacks ? live.x : live.y
        const away = Math.max(span.lo - main, main - span.hi, Math.abs(cross - span.cross))
        if (away <= 0) return 1
        return Math.max(0, 1 - away / root.absorbRange)
    }

    visible: root.occupied && !root.suppressed

    readonly property bool attached: IrisFrame.piecesAttached
    // Where each place's line starts. Two tables: `baseZones` from the places people set, the carried bubble left out
    // (what a drop is measured against), and `zones`, which also counts the place it is about to land on, so a corner
    // line it starts already pushes the side line there one step along while it is carried.
    // What the Island and the Dock absorb is read from the places as set (`configZones`): carrying a bubble never moves them.
    // Counted apart from the tables: those follow the Island's geometry, the counts only what people set.
    function placeCounts(except: string): var {
        const out = {}
        for (const slot of root.allSlots) {
            if (slot === except || root.baseKindOf(slot).length === 0) continue
            const zone = root.configuredPlace(slot)
            out[zone] = (out[zone] ?? 0) + 1
        }
        return out
    }
    readonly property var configCounts: root.placeCounts("")
    readonly property var baseCounts: root.lifted.length === 0 ? root.configCounts : root.placeCounts(root.lifted)
    readonly property var configZones: { const counts = root.configCounts; return root.zoneTable(zone => counts[zone] ?? 0) }
    readonly property var baseZones: {
        if (root.lifted.length === 0) return root.configZones
        const counts = root.baseCounts
        return root.zoneTable(zone => counts[zone] ?? 0)
    }
    readonly property var zones: {
        const landing = root.previewZone
        if (landing.length === 0) return root.baseZones
        const counts = root.baseCounts
        return root.zoneTable(zone => (zone === landing ? 1 : 0) + (counts[zone] ?? 0))
    }
    function zoneTable(count: var): var {
        const half = root.size / 2
        const edgeOn = wall => (root.attached ? IrisFrame.pieceInsetOn(wall) : root.margin + IrisFrame.wallOn(wall) - IrisFrame.band) + half
        const g = root.island
        const clearance = root.size / 2 + Math.round(10 * root.d)
        const side = g?.edge ?? (g?.bottomEdge ? "bottom" : "top")
        const top = g && side === "top"
            ? Math.max(edgeOn("top"), g.fullWidth ? g.y + g.height + clearance : g.y + g.bubble / 2) : edgeOn("top")
        const bottom = g && side === "bottom"
            ? Math.min(root.height - edgeOn("bottom"), g.fullWidth ? g.y - clearance : g.y + g.height - g.bubble / 2)
            : root.height - edgeOn("bottom")
        const left = g && side === "left"
            ? Math.max(edgeOn("left"), g.fullWidth ? g.x + g.width + clearance : g.x + g.width / 2) : edgeOn("left")
        const right = g && side === "right"
            ? Math.min(root.width - edgeOn("right"), g.fullWidth ? g.x - clearance : g.x + g.width / 2) : root.width - edgeOn("right")
        // An Island moved into a corner (a side layout, a theme) owns that corner: the plate there
        // starts beside it, on the same row, instead of landing on top of it.
        const along = g && !g.fullWidth && (side === "top" || side === "bottom") ? root.ownerSpan("island", side) : null
        const gapBeside = half + Math.round(10 * root.d)
        // A corner plate meets its side wall the way it meets its own edge.
        const wallFor = edgeSide => Math.max(edgeOn("left"), edgeOn(edgeSide))
        const leftOf = edgeSide => g && side === "left" ? left : wallFor(edgeSide)
        const rightOf = edgeSide => g && side === "right" ? right : root.width - Math.max(edgeOn("right"), edgeOn(edgeSide))
        const cornerLeftOf = edgeSide => along && along.lo < leftOf(edgeSide) + half ? Math.max(leftOf(edgeSide), along.hi + gapBeside) : leftOf(edgeSide)
        const cornerRightOf = edgeSide => along && along.hi > rightOf(edgeSide) - half ? Math.min(rightOf(edgeSide), along.lo - gapBeside) : rightOf(edgeSide)
        // On a side edge the corner it stands in is its own the same way: the top or bottom line starts beside it, and the side
        // line past its far end.
        const upright = g && !g.fullWidth && (side === "left" || side === "right") ? { lo: g.y, hi: g.y + g.height } : null
        const holdsTop = upright && upright.lo < top + half, holdsBottom = upright && upright.hi > bottom - half
        const besideLeft = (held, x) => held && side === "left" ? Math.max(x, g.x + g.width + gapBeside) : x
        const besideRight = (held, x) => held && side === "right" ? Math.min(x, g.x - gapBeside) : x
        // A side line starts a bubble's step clear of its corner only when the top or bottom line there holds it; alone, the
        // corner is its own (read from the places people set: what the Island absorbs depends on these points). Then it
        // carries that line on round the corner: its bubbles stand on the corner bubble's axis, one line step after it,
        // so the two read as one body with the frame (his 11-07 "pancita": two bodies side by side bulged where they met).
        const pad = zone => root.barred && count(zone) > 1 ? root.barPad : 0
        // Floating, the side line keeps a gap's air from the corner line's body instead.
        const bodyHalf = zone => root.barred && count(zone) > 1 ? root.acrossHalf(zone) : root.size / 2
        const clear = zone => count(zone) === 0 ? 0 : (root.onIslandRow(zone) ? 0 : pad(zone)) + (root.barred && root.attached
            ? root.size + root.barGap : bodyHalf(zone) + root.looseGap + pad(zone.split("-")[1] + "-" + zone.split("-")[0]) + root.size / 2)
        const armX = (corner, base, inward) => count(corner) > 0 ? base + inward * (pad(corner) - pad(corner.split("-")[1] + "-" + corner.split("-")[0])) : base
        const at = {
            "top-left": { x: side === "top" ? cornerLeftOf("top") : besideLeft(holdsTop, leftOf("top")), y: top },
            "top-right": { x: side === "top" ? cornerRightOf("top") : besideRight(holdsTop, rightOf("top")), y: top },
            "left": { x: left, y: root.height / 2 },
            "right": { x: right, y: root.height / 2 },
            "bottom-left": { x: side === "bottom" ? cornerLeftOf("bottom") : besideLeft(holdsBottom, leftOf("bottom")), y: bottom },
            "bottom-right": { x: side === "bottom" ? cornerRightOf("bottom") : besideRight(holdsBottom, rightOf("bottom")), y: bottom },
            "left-top": { x: armX("top-left", left, 1), y: holdsTop && side === "left" ? upright.hi + gapBeside : top + clear("top-left") },
            "left-bottom": { x: armX("bottom-left", left, 1), y: holdsBottom && side === "left" ? upright.lo - gapBeside : bottom - clear("bottom-left") },
            "right-top": { x: armX("top-right", right, -1), y: holdsTop && side === "right" ? upright.hi + gapBeside : top + clear("top-right") },
            "right-bottom": { x: armX("bottom-right", right, -1), y: holdsBottom && side === "right" ? upright.lo - gapBeside : bottom - clear("bottom-right") }
        }
        return IrisPieces.zones.map(zone => ({ zone: zone, x: at[zone].x, y: at[zone].y }))
    }
    function slotCentre(slot: string): point {
        const g = root.island
        if (!g) return Qt.point(root.width / 2, root.margin + root.size / 2)
        const step = g.bubble + g.gap
        if (g.vertical) {
            const cx = g.x + g.width / 2
            if (slot === "left") return Qt.point(cx, g.y - g.gap - g.bubble / 2)
            if (slot === "utility") return Qt.point(cx, g.y + g.height + (g.auxiliarySlot - 1) * step + g.gap + g.bubble / 2)
            return Qt.point(cx, g.y + g.height + g.gap + g.bubble / 2)
        }
        const cy = g.bottomEdge ? g.y + g.height - g.bubble / 2 : g.y + g.bubble / 2
        if (slot === "left") return Qt.point(g.x - g.gap - g.bubble / 2, cy)
        if (slot === "utility") return Qt.point(g.x + g.width + (g.auxiliarySlot - 1) * step + g.gap + g.bubble / 2, cy)
        return Qt.point(g.x + g.width + g.gap + g.bubble / 2, cy)
    }
    function islandCentre(): point {
        const g = root.island
        if (!g || g.width <= 0) return Qt.point(root.width / 2, root.margin + root.size / 2)
        return Qt.point(g.x + g.width / 2, g.y + g.height / 2)
    }
    function islandReach(x: real, y: real): real {
        const g = root.island
        if (!g || g.width <= 0 || g.height <= 0) return Infinity
        return Math.hypot(Math.max(g.x - x, 0, x - (g.x + g.width)), Math.max(g.y - y, 0, y - (g.y + g.height)))
    }
    function clampPoint(x: real, y: real): point {
        const lo = root.margin + root.size / 2
        return Qt.point(Math.max(lo, Math.min(root.width - lo, x)), Math.max(lo, Math.min(root.height - lo, y)))
    }
    // Tables, rebuilt only when their inputs change: recomputed per call they cost O(n^3) per plate on every drag event.
    // A line's order, nearest its anchor first, is what drops wrote (`iris.bubbles.order`); a line never dropped on keeps
    // the pieces' own order, and a piece placed from Settings joins at its far end.
    readonly property var lineOrder: Array.from(root.options?.order ?? [])
    function ordered(zone: string, members: var): var {
        const order = Array.from(root.lineOrder.find(entry => entry?.place === zone)?.slots ?? [])
        if (order.length === 0) return members
        const rank = slot => { const at = order.indexOf(slot); return at < 0 ? order.length + members.indexOf(slot) : at }
        return members.slice().sort((a, b) => rank(a) - rank(b))
    }
    // A carried bubble leaves its line, which closes up, and the line it would land on opens a gap where it would fall:
    // what shows while it is carried is where it lands.
    readonly property string dropId: "drop:"
    readonly property string lifted: root.drag && !root.carryingIsland && !root.isTrayApp(String(root.drag.slot))
        && root.allSlots.includes(String(root.drag.slot)) ? String(root.drag.slot) : ""
    readonly property string previewZone: root.lifted.length > 0 && (root.target?.index ?? -1) >= 0 ? String(root.target.zone) : ""
    readonly property int previewIndex: root.previewZone.length > 0 ? root.target.index : -1
    function lineZone(slot: string): string {
        if (slot.length === 0 || slot !== root.lifted) return root.placeName(slot)
        // Let go anywhere but a line, it is read from where it was just written.
        return root.previewZone.length > 0 ? root.previewZone : root.drag?.released ? root.placeName(slot) : "lifted"
    }
    readonly property var baseLines: {
        const out = {}
        for (const slot of root.allSlots) {
            if (root.kindOf(slot).length === 0 || slot === root.lifted) continue
            const zone = root.placeName(slot)
            if (!out[zone]) out[zone] = []
            out[zone].push(slot)
        }
        for (const zone in out) if (!zone.startsWith("edge:")) out[zone] = root.ordered(zone, out[zone])
        return out
    }
    readonly property var lines: {
        if (root.lifted.length === 0 || root.kindOf(root.lifted).length === 0) return root.baseLines
        const out = Object.assign({}, root.baseLines)
        const zone = root.lineZone(root.lifted)
        const line = (out[zone] ?? []).slice()
        line.splice(root.previewIndex < 0 ? line.length : Math.min(root.previewIndex, line.length), 0, root.lifted)
        out[zone] = line
        return out
    }
    // Where a bubble dropped into `zone` at `index` comes to rest, measured on the lines as they are without it.
    function dropPoint(zone: string, index: int): point {
        const line = (root.baseLines[zone] ?? []).slice()
        line.splice(Math.min(index, line.length), 0, root.dropId)
        return root.linePoint(root.dropId, zone, line, root.dropTables[zone] ?? root.baseZones)
    }
    // Each line measured with the carried bubble already in it: a line that grows to two takes its pad, and the side line
    // carried on from a corner keeps the corner bubble's axis, so a ring stands where the bubble comes to rest.
    readonly property var dropTables: {
        const out = {}
        if (!root.dragging) return out
        const counts = root.baseCounts
        for (const z of root.baseZones) out[z.zone] = root.zoneTable(zone => (zone === z.zone ? 1 : 0) + (counts[zone] ?? 0))
        return out
    }
    function lineOf(zone: string): var { return root.lines[zone] ?? [] }
    function stacks(zone: string): bool { return IrisFrame.vertical(IrisFrame.edgeOf(zone)) }
    readonly property real edgeLine: (root.attached ? IrisFrame.pieceInset : root.margin) + root.size / 2
    function edgePoint(side: string, fx: real, fy: real): point {
        const lo = root.edgeLine + Math.max(IrisFrame.cornerRadius, root.size / 2)
        const along = (value, span) => Math.max(lo, Math.min(span - lo, value * span))
        if (side === "top") return Qt.point(along(fx, root.width), root.edgeLine)
        if (side === "bottom") return Qt.point(along(fx, root.width), root.height - root.edgeLine)
        if (side === "left") return Qt.point(root.edgeLine, along(fy, root.height))
        return Qt.point(root.width - root.edgeLine, along(fy, root.height))
    }

    readonly property var dockBodyNow: {
        const shapes = IrisState.dockBody?.[root.screenName] ?? []
        return (Array.isArray(shapes) ? shapes : []).find(shape => shape?.id === "dock") ?? null
    }
    property var dockHeld: null
    onDockBodyNowChanged: {
        const b = root.dockBodyNow
        if (!b) return
        const vertical = IrisFrame.vertical(IrisFrame.dockEdge)
        const lo = vertical ? b.y : b.x
        const length = vertical ? b.height : b.width
        const held = root.dockHeld
        if (held && held.edge === IrisFrame.dockEdge && Math.abs(held.lo - lo) < 1 && Math.abs(held.length - length) < 1) return
        root.dockHeld = { edge: IrisFrame.dockEdge, lo: lo, length: length }
    }
    readonly property bool dockOn: Config.options?.iris?.dock?.enable ?? true
    readonly property string islandSideName: root.island ? String(root.island.edge ?? (root.island.bottomEdge ? "bottom" : "top")) : ""
    function ownerSpan(owner: string, side: string): var {
        const vertical = IrisFrame.vertical(side)
        if (owner === "island") {
            const g = root.island
            if (g.fullWidth) return { lo: -Infinity, hi: Infinity }
            const lo = vertical ? g.y : g.x
            const step = (g.bubble ?? root.size) + (g.gap ?? 0)
            return { lo: lo - step, hi: lo + (vertical ? g.height : g.width) + Math.max(1, g.auxiliarySlot ?? 1) * step }
        }
        const held = root.dockHeld
        if (held && held.edge === side) return { lo: held.lo, hi: held.lo + held.length }
        const span = vertical ? root.height : root.width
        const guess = ((TaskbarApps.apps ?? []).length + 2) * (IrisFrame.dockIcon + 12 * root.d)
        return { lo: (span - guess) / 2, hi: (span + guess) / 2 }
    }
    function ownerOf(side: string): string {
        if (side.length === 0) return ""
        if (root.island && root.islandSideName === side) return "island"
        if (root.dockOn && IrisFrame.dockEdge === side) return "dock"
        return ""
    }
    readonly property var absorption: {
        const bySlot = {}
        const island = []
        const islandStart = []
        const islandSlots = []
        const dock = []
        // Pieces that melt into an edge each carry a notch of `edgeFuse` radius. Sitting
        // closer than that makes the field fuse the notches into one trough instead of
        // giving each piece its own, so the gap has to clear the fuse, not a quarter of it.
        const gapOn = wall => Math.round(12 * root.d + (IrisFrame.meltsOn(wall) ? root.edgeFuseOn(wall) * 0.85 : 0))
        const half = root.size / 2
        const owned = root.allSlots.filter(slot => !root.isTrayApp(slot))
        for (const slot of owned) {
            const place = root.configuredPlace(slot)
            if (place === "island" || place === "free" || root.baseKindOf(slot).length === 0) continue
            const side = IrisFrame.edgeOf(place)
            let owner = root.ownerOf(side)
            // A full bar holds both corners of its edge: a plate there melts into the bar instead of
            // parking against its end.
            if (owner.length === 0 && (root.island?.fullWidth ?? false) && root.islandSideName.length > 0
                    && ["top-left", "top-right", "bottom-left", "bottom-right"].includes(place) && place.includes(root.islandSideName))
                owner = "island"
            if (owner.length === 0) continue
            if (owner === "island" && root.zonedBar && !root.isExtra(slot)) continue
            const vertical = IrisFrame.vertical(side)
            const members = place.startsWith("edge:") ? [slot]
                : root.ordered(place, owned.filter(other => root.configuredPlace(other) === place && root.baseKindOf(other).length > 0))
            let lo = Infinity
            let hi = -Infinity
            for (const member of members) {
                const p = root.linePoint(member, place, members, root.configZones)
                lo = Math.min(lo, (vertical ? p.y : p.x) - half)
                hi = Math.max(hi, (vertical ? p.y : p.x) + half)
            }
            const block = root.ownerSpan(owner, side)
            if (hi + gapOn(side) <= block.lo || lo - gapOn(side) >= block.hi) continue
            bySlot[slot] = owner
            if (root.isApp(slot)) continue
            if (owner === "island") {
                // It joins the end of the bar it was nearest to.
                const at = root.linePoint(slot, place, members, root.configZones)
                const nearStart = IrisFrame.vertical(root.islandSideName) ? at.y < root.height / 2 : at.x < root.width / 2
                if (root.isExtra(slot) && nearStart) islandStart.push(slot.slice(6))
                if (root.isExtra(slot)) island.push(slot.slice(6))
                else islandSlots.push(slot)
            } else {
                dock.push({ slot: slot, kind: root.isExtra(slot) ? slot.slice(6) : root.baseKindOf(slot) })
            }
        }
        return { bySlot: bySlot, island: island, islandStart: islandStart, islandSlots: islandSlots, dock: dock }
    }
    onAbsorptionChanged: absorbedPublish.restart()
    // Publishing moves the Island and the Dock, which feed the zones this is computed from.
    Timer { id: absorbedPublish; interval: 0; onTriggered: { root.publishAbsorbed(); root.returnAbsorbedApps() } }
    function returnAbsorbedApps(): void {
        if (root.drag || landing.running || root.dockHeld?.edge !== IrisFrame.dockEdge) return
        for (const slot in root.absorption.bySlot)
            if (root.isApp(slot) && root.absorption.bySlot[slot] === "dock") IrisPieces.removeApp(IrisPieces.appIdOf(slot))
    }
    Component.onDestruction: {
        if (root.screenName.length === 0) return
        IrisFrame.publishOpen("card:" + root.screenName, root.screenName, null)
        DesktopArrange.setBodies(root.screenName, "iris", [])
        const next = Object.assign({}, IrisState.absorbed ?? {})
        delete next[root.screenName]
        IrisState.absorbed = next
    }
    function publishAbsorbed(): void {
        if (root.screenName.length === 0) return
        // A screen without bubbles hands the Island nothing to absorb.
        const here = root.bubblesHere
        const value = { island: here ? root.absorption.island : [], islandStart: here ? root.absorption.islandStart : [],
            islandSlots: here ? root.absorption.islandSlots : [], dock: here ? root.absorption.dock : [] }
        const current = IrisState.absorbed?.[root.screenName]
        if (JSON.stringify(current ?? null) === JSON.stringify(value)) return
        const next = Object.assign({}, IrisState.absorbed ?? {})
        next[root.screenName] = value
        IrisState.absorbed = next
    }
    readonly property var restPoints: {
        const out = {}
        for (const slot of root.allSlots) out[slot] = root.rawPlaceOf(slot)
        return out
    }
    function placeOf(slot: string): point { return root.restPoints[slot] ?? root.rawPlaceOf(slot) }
    // A plate on the Island's own row sits on the Island's centre line and takes the Island's thickness: a row of
    // bodies of other heights than the object it belongs to reads as the wrong weight.
    function onIslandRow(zone: string): bool {
        const g = root.island
        const side = zone === "tray" ? IrisFrame.edgeOf(root.trayPlace) : IrisFrame.edgeOf(zone)
        return g !== null && g !== undefined && !g.fullWidth && side.length > 0 && side === root.islandSideName
    }
    function acrossHalf(zone: string): real {
        const full = root.size / 2 + root.barPad
        if (!root.onIslandRow(zone)) return full
        // Its pieces sit on the satellites' line (bubble / 2 in from the edge); the plate reaches from there to the
        // Island's far side, so both end on one line, melted or floating.
        const g = root.island
        const thick = g.vertical ? Number(g.width ?? root.size) : Number(g.height ?? root.size)
        return Math.max(root.size / 2 + Math.round(2 * root.d), thick - Number(g.bubble ?? root.size) / 2)
    }
    function linePoint(slot: string, zone: string, line: var, table: var): point {
        if (zone.startsWith("edge:")) {
            const o = root.optionsFor(slot)
            return root.edgePoint(zone.slice(5), Number(o?.fx ?? 0.5), Number(o?.fy ?? 0.5))
        }
        const found = table.find(z => z.zone === zone)
        if (!found) {
            const o = root.optionsFor(slot)
            return root.clampPoint(Number(o?.fx ?? 0.5) * root.width, Number(o?.fy ?? 0.5) * root.height)
        }
        const index = Math.max(0, line.indexOf(slot))
        const bar = root.barred && line.length > 1
        const step = root.size + (bar ? root.barGap : root.looseGap)
        const inset = bar ? root.barPad : 0
        const across = root.onIslandRow(zone) ? 0 : inset
        const words = zone.split("-")
        const x = found.x + (words.includes("left") ? 1 : -1) * (root.stacks(zone) ? across : inset)
        const y = zone.startsWith("top") ? found.y + across
            : zone.startsWith("bottom") ? found.y - across : found.y
        // The middle of a side centres its line; a line from a corner runs away from it.
        if (root.stacks(zone)) return Qt.point(x, words.length < 2 ? y + (index - (line.length - 1) / 2) * step
            : y + (words[1] === "top" ? index : -index) * step)
        return Qt.point(x + (words.includes("left") ? index : -index) * step, y)
    }
    function trayLinePoint(slot: string): point {
        const base = root.linePoint(root.trayOwner, root.trayPlace, [root.trayOwner], root.zones)
        const count = root.trayAppSlots.length
        const step = root.size + (root.barred && count > 1 ? root.barGap : root.looseGap)
        const offset = (root.trayAppSlots.indexOf(slot) - (count - 1) / 2) * step
        if (root.trayStacks) {
            const half = (count - 1) / 2 * step
            const y = Math.max(root.edgeLine + half, Math.min(root.height - root.edgeLine - half, base.y))
            return Qt.point(base.x, y + offset)
        }
        const half = (count - 1) / 2 * step
        const x = Math.max(root.edgeLine + half, Math.min(root.width - root.edgeLine - half, base.x))
        return Qt.point(x + offset, base.y)
    }
    function rawPlaceOf(slot: string): point {
        if (root.isTrayApp(slot) && root.trayGrouped) return root.trayLinePoint(slot)
        const zone = root.lineZone(slot)
        return root.linePoint(slot, zone, zone.startsWith("edge:") ? [slot] : root.lineOf(zone), root.zones)
    }
    readonly property var rects: {
        if (!root.bubblesHere) return root.allSlots.map(() => null)
        const centres = root.allSlots.map(slot => root.placeName(slot) !== "island" && root.kindOf(slot).length > 0 ? root.placeOf(slot) : null)
        return root.stepAside(centres).map(centre => centre
            ? { x: Math.round(centre.x - root.size / 2), y: Math.round(centre.y - root.size / 2), size: root.size } : null)
    }
    // Open, the Island steps the bubbles on its row aside, past its own satellites, instead of growing over them (10-25).
    function stepAside(centres: var): var {
        const g = root.island
        const open = Number(IrisState.islandOpenWidth?.[root.screenName] ?? 0)
        if (!g || open <= 0 || g.fullWidth || g.vertical) return centres
        const bubble = Number(g.bubble ?? root.size) + Number(g.gap ?? 0)
        const sats = Array.from(g.satellites ?? [])
        const air = Math.round(10 * root.d) + root.size / 2
        const mid = g.x + g.width / 2
        const lo = mid - open / 2 - (sats.includes(-1) ? bubble : 0) - air
        const hi = mid + open / 2 + Math.max(0, ...sats) * bubble + air
        const reach = Number(g.bubble ?? root.size) * 1.5
        const row = c => g.bottomEdge ? Math.abs(c.y - (g.y + g.height)) < reach + root.size : Math.abs(c.y - g.y) < reach + root.size
        const out = centres.slice()
        const inside = centres.map((c, i) => ({ c: c, i: i })).filter(e => e.c && row(e.c) && e.c.x > lo - root.size / 2 && e.c.x < hi + root.size / 2)
        const step = root.size + Math.round(8 * root.d)
        const left = inside.filter(e => e.c.x < mid).sort((a, b) => b.c.x - a.c.x)
        const right = inside.filter(e => e.c.x >= mid).sort((a, b) => a.c.x - b.c.x)
        left.forEach((e, k) => out[e.i] = Qt.point(lo - k * step, e.c.y))
        right.forEach((e, k) => out[e.i] = Qt.point(hi + k * step, e.c.y))
        return out
    }
    // What of iRiS rests on this output, for arranging widgets beside it (DesktopArrange.bodies): the Island with the
    // bubbles at its sides, the floating bubbles and their bars, the Dock. Written at rest and never while arranging,
    // when the Dock steps aside and the Island turns into the edit head.
    readonly property var dockBody: (IrisState.dockBody?.[root.screenName] ?? []).find?.(b => b?.id === "dock") ?? null
    readonly property bool arranging: GlobalStates.widgetEditMode
    onIslandChanged: {
        bodiesSettle.restart()
    }
    onRectsChanged: bodiesSettle.restart()
    onPlatesChanged: bodiesSettle.restart()
    onDockBodyChanged: bodiesSettle.restart()
    onArrangingChanged: if (!root.arranging) bodiesSettle.restart()
    Timer {
        id: bodiesSettle
        interval: 300
        onTriggered: if (!root.arranging) DesktopArrange.setBodies(root.screenName, "iris", root.restBodies())
    }
    function restBodies(): var {
        const out = []
        const sw = root.modelData?.width ?? 0
        const sh = root.modelData?.height ?? 0
        // Mostly off the screen (a Dock hidden until the pointer comes) is nothing a widget has to keep clear of.
        const seen = b => {
            const w = Math.min(sw, b.x + b.w) - Math.max(0, b.x)
            const h = Math.min(sh, b.y + b.h) - Math.max(0, b.y)
            return w > 0 && h > 0 && w * h >= 0.6 * b.w * b.h
        }
        const isl = root.island
        if (isl && isl.width > 1 && isl.height > 1) {
            out.push({ id: "island", name: Translation.tr("Island"), x: Math.round(isl.x), y: Math.round(isl.y),
                w: Math.round(isl.width), h: Math.round(isl.height), radius: Math.round(isl.radius ?? isl.height / 2),
                joins: String(isl.joins ?? ""), fuse: Math.round(isl.fuse ?? 0) })
            const b = Math.round(isl.bubble ?? 0)
            const gap = Math.round(isl.gap ?? 0)
            if (b > 1 && !isl.vertical) {
                for (const at of isl.satellites ?? []) {
                    const x = at < 0 ? isl.x - gap - b : isl.x + isl.width - b + (gap + b) * at
                    out.push({ id: "island" + at, name: Translation.tr("Bubble"), x: Math.round(x),
                        y: Math.round(isl.y + (isl.height - b) / 2), w: b, h: b, radius: Math.round(b / 2) })
                }
            }
        }
        root.allSlots.forEach((slot, i) => {
            const r = root.rects[i]
            if (r && !root.tuckGone(root.sideOf(slot))) out.push({ id: "bubble-" + slot, name: Translation.tr("Bubble"), x: r.x, y: r.y, w: r.size, h: r.size,
                radius: Math.round(IrisStyle.pieceRadius(r.size)) })
        })
        for (const plate of root.plates.filter(plate => !root.tuckGone(root.plateSide(plate))))
            out.push({ id: "bubbles-" + plate.zone, name: Translation.tr("Bubbles"), x: plate.x, y: plate.y,
                w: plate.width, h: plate.height, radius: Math.round(Math.min(plate.width, plate.height) / 2) })
        const dock = root.dockBody
        if (dock && dock.width > 1 && dock.height > 1)
            out.push({ id: "dock", name: Translation.tr("Dock"), x: dock.x, y: dock.y, w: dock.width, h: dock.height,
                radius: Math.round(dock.radius ?? 0), joins: dock.joins === "frame" || dock.joins === "dockEdge" ? IrisFrame.dockEdge : "",
                fuse: Math.round(dock.fuse ?? 0) })
        return out.filter(seen)
    }
    readonly property var plates: {
        const out = []
        if (!root.barred || !root.bubblesHere) return out
        for (const zone of root.zones) {
            const line = root.lineOf(zone.zone)
            if (line.length < 2) continue
            const first = root.placeOf(line[0])
            const last = root.placeOf(line[line.length - 1])
            const along = root.size / 2 + root.barPad
            const across = root.acrossHalf(zone.zone)
            const hx = root.stacks(zone.zone) ? across : along
            const hy = root.stacks(zone.zone) ? along : across
            const x = Math.round(Math.min(first.x, last.x) - hx)
            const y = Math.round(Math.min(first.y, last.y) - hy)
            out.push({
                zone: zone.zone,
                x: x,
                y: y,
                width: Math.round(Math.max(first.x, last.x) + hx) - x,
                height: Math.round(Math.max(first.y, last.y) + hy) - y,
                stacks: root.stacks(zone.zone)
            })
        }
        if (root.trayGrouped && root.trayAppSlots.length > 1 && root.drag?.slot !== root.trayOwner) {
            const first = root.placeOf(root.trayAppSlots[0])
            const last = root.placeOf(root.trayAppSlots[root.trayAppSlots.length - 1])
            const along = root.size / 2 + root.barPad
            const across = root.acrossHalf("tray")
            const hx = root.trayStacks ? across : along
            const hy = root.trayStacks ? along : across
            const x = Math.round(Math.min(first.x, last.x) - hx)
            const y = Math.round(Math.min(first.y, last.y) - hy)
            out.push({ zone: "tray", side: IrisFrame.edgeOf(root.trayPlace), x: x, y: y,
                width: Math.round(Math.max(first.x, last.x) + hx) - x,
                height: Math.round(Math.max(first.y, last.y) + hy) - y, stacks: root.trayStacks })
        }
        return out
    }
    function plateAt(zone: string): var { return root.plates.find(plate => plate.zone === zone) ?? null }
    function plateKey(slot: string): string {
        return root.isTrayApp(slot) && root.trayGrouped ? "tray" : root.lineZone(slot)
    }
    function plateFor(slot: string): var { return root.plateAt(root.plateKey(slot)) }
    function menuToward(slot: string): string {
        const place = root.placeName(slot)
        const side = IrisFrame.edgeOf(place)
        if (side === "top") return "down"
        if (side === "bottom") return "up"
        if (side === "left") return "right"
        if (side === "right") return "left"
        const at = root.placeOf(slot)
        return at.y > root.height / 2 ? "up" : "down"
    }
    function lineFor(key: string): var {
        if (key === "tray") return root.trayGrouped ? root.trayAppSlots : []
        return root.lineOf(key)
    }
    function plateShape(zone: string): var {
        const span = root.barSpan(zone)
        if (!span) return null
        const line = root.lineFor(zone)
        const main = point => span.stacks ? point.y : point.x
        let lo = Infinity;
        let hi = -Infinity;
        let held = 0;
        const arriving = []
        for (const slot of line) {
            const at = main(root.liveCentre(slot))
            const absorbed = root.absorbOf(slot)
            if (absorbed >= 1) {
                lo = Math.min(lo, at)
                hi = Math.max(hi, at)
                held++
            } else {
                arriving.push({ absorbed: absorbed, at: at })
            }
        }
        if (held === 0) { lo = span.lo; hi = span.hi }
        for (const piece of arriving) {
            const edge = piece.at < lo ? lo : hi
            const reached = edge + (piece.at - edge) * piece.absorbed
            lo = Math.min(lo, reached)
            hi = Math.max(hi, reached)
        }
        const along = root.size / 2 + root.barPad
        const across = root.acrossHalf(zone)
        const hx = span.stacks ? across : along
        const hy = span.stacks ? along : across
        const x = Math.round((span.stacks ? span.cross : lo) - hx)
        const y = Math.round((span.stacks ? lo : span.cross) - hy)
        return {
            x: x,
            y: y,
            width: Math.round((span.stacks ? span.cross : hi) + hx) - x,
            height: Math.round((span.stacks ? hi : span.cross) + hy) - y
        }
    }
    readonly property real edgeFuse: root.edgeFuseOn("")
    function edgeFuseOn(side: string): real {
        return IrisFrame.joinOn(side) === "notch" ? IrisStyle.edgeFuseFor(root.size + 2 * root.barPad, Number(root.options?.notchCurve ?? 100)) : IrisStyle.fuse
    }
    function meltInto(shape: var, side: string, sides: var): var {
        if (!root.attached || side.length === 0) return Object.assign(shape, { fuse: IrisStyle.fuse, joins: "" })
        if (!IrisFrame.meltsOn(side)) return Object.assign(shape, { fuse: IrisStyle.fuse, joins: IrisFrame.framed ? "frame" : "" })
        const reach = Math.min(shape.width, shape.height) / 2 + 1
        // A corner body also melts into the second wall it rests on: its rounded corner inside that fillet reads as a bump.
        const inset = IrisFrame.framed ? IrisFrame.band : 0
        const walls = [side].concat(["top", "bottom", "left", "right"]
            .filter(wall => wall !== side && root.gapTo(shape, wall, inset) <= 1))
        const grown = Object.assign({}, shape, { fuse: root.edgeFuseOn(side), paints: true,
            joins: IrisFrame.framed ? "frame" : walls.map(wall => "pieceEdge:" + wall) })
        for (const wall of walls) {
            if (wall === "top") { grown.y -= reach; grown.height += reach }
            else if (wall === "bottom") grown.height += reach
            else if (wall === "left") { grown.x -= reach; grown.width += reach }
            else if (wall === "right") grown.width += reach
            if (!IrisFrame.framed && !sides.includes(wall)) sides.push(wall)
        }
        return grown
    }
    function gapTo(shape: var, wall: string, inset: real): real {
        if (wall === "top") return shape.y - inset
        if (wall === "bottom") return root.height - inset - shape.y - shape.height
        if (wall === "left") return shape.x - inset
        return root.width - inset - shape.x - shape.width
    }
    function edgeBody(side: string): var {
        const deep = Math.max(8, root.edgeFuseOn(side))
        const k = root.edgeFuseOn(side)
        if (side === "top") return { x: -2 * k, y: -deep - 1, width: root.width + 4 * k, height: deep, radius: 0, paints: true, fuse: 0, id: "pieceEdge:top" }
        if (side === "bottom") return { x: -2 * k, y: root.height + 1, width: root.width + 4 * k, height: deep, radius: 0, paints: true, fuse: 0, id: "pieceEdge:bottom" }
        if (side === "left") return { x: -deep - 1, y: -2 * k, width: deep, height: root.height + 4 * k, radius: 0, paints: true, fuse: 0, id: "pieceEdge:left" }
        return { x: root.width + 1, y: -2 * k, width: deep, height: root.height + 4 * k, radius: 0, paints: true, fuse: 0, id: "pieceEdge:right" }
    }
    // A line in a corner runs out of the frame's curve: its body reaches the corner's other wall, where meltInto welds it
    // into both, so the contour is one from the curve to the farthest bubble (`iris.bubbles.fromCorner`). Never into a
    // wall the Island or the Dock holds.
    readonly property bool fromCorner: root.attached && (root.options?.fromCorner ?? true)
    function towardCorner(shape: var, zone: string, lone: bool): var {
        if (!root.fromCorner || !IrisPieces.cornerZones.includes(zone)) return shape
        // Floating off its own edge it floats off the side one too: run to the wall, its round end was cut by the screen.
        if (!IrisFrame.meltsOn(IrisFrame.edgeOf(zone))) return shape
        const words = zone.split("-")
        const wall = IrisFrame.vertical(words[0]) ? words[1] : words[1] === "left" ? "left" : "right"
        // The Island or the Dock on that wall keeps its stretch of it: the line reaches the corner only clear of them.
        const owner = root.ownerOf(wall)
        if (owner.length > 0) {
            const span = root.ownerSpan(owner, wall)
            const across = IrisFrame.vertical(wall)
            const lo = across ? shape.y : shape.x
            const hi = lo + (across ? shape.height : shape.width)
            // Along that wall the corner is at the end the zone's first word names: `right-top` runs up to the top wall's right end.
            const corner = words[0] === "top" || words[0] === "left" ? 0 : across ? root.height : root.width
            if (span.lo < Math.max(hi, corner) + root.size && span.hi > Math.min(lo, corner) - root.size) return shape
        }
        const inset = IrisFrame.framed ? IrisFrame.band : 0
        const grown = Object.assign({}, shape)
        // A bubble alone there is a line of one: a line's depth and round, so its corner draws the contour a line does.
        if (lone) {
            const hx = root.stacks(zone) ? root.acrossHalf(zone) : root.size / 2 + root.barPad
            const hy = root.stacks(zone) ? root.size / 2 + root.barPad : root.acrossHalf(zone)
            grown.x = Math.round(shape.x + shape.width / 2 - hx)
            grown.y = Math.round(shape.y + shape.height / 2 - hy)
            grown.width = Math.round(2 * hx)
            grown.height = Math.round(2 * hy)
            grown.radius = IrisStyle.pieceRadius(Math.min(grown.width, grown.height))
        }
        if (wall === "left") { grown.width += grown.x - inset; grown.x = inset }
        else if (wall === "right") grown.width = root.width - inset - grown.x
        else if (wall === "top") { grown.height += grown.y - inset; grown.y = inset }
        else grown.height = root.height - inset - grown.y
        return Object.assign(grown, { runsTo: wall })
    }
    // Two lines out of one corner (a row on the top wall run to the right one, a column on the right wall run up to the
    // top) cross there, each welded to its walls alone: the elbow between them stayed a square notch, and the frame's
    // light (holo, the music frame) turned on its point (his 11-16 capture). The second joins the first, so the elbow is
    // a fillet of its own round; the join it gives up is the one to the wall the first lies along, hidden under it.
    function weldElbows(cornered: var): void {
        for (let i = 0; i < cornered.length; i++) for (let j = i + 1; j < cornered.length; j++) {
            const a = cornered[i], b = cornered[j]
            if (a.body.runsTo !== b.side || b.body.runsTo !== a.side) continue
            const p = a.body, q = b.body
            if (Math.max(p.x, q.x) > Math.min(p.x + p.width, q.x + q.width) + 1
                    || Math.max(p.y, q.y) > Math.min(p.y + p.height, q.y + q.height) + 1) continue
            const own = !q.joins ? [] : Array.isArray(q.joins) ? q.joins : [q.joins]
            const kept = own.filter(name => name !== "pieceEdge:" + a.side)
            q.joins = kept.length > 0 ? [kept[0], p.id] : p.id
        }
    }
    // A line lying wholly inside another that shares its corner (a bubble on the bottom wall under a column on the side)
    // draws nothing of its own: two bodies there lean into each other, one reads as one surface.
    function holds(outer: var, inner: var): bool {
        return inner.x >= outer.x - 1.5 && inner.y >= outer.y - 1.5
            && inner.x + inner.width <= outer.x + outer.width + 1.5 && inner.y + inner.height <= outer.y + outer.height + 1.5
    }
    // Two bodies on one axis, as wide as each other and touching (a corner's bubble and the side line carried on from it),
    // are one body: drawn as two, the smooth union bulges where their edges run side by side (his 11-07 "pancita").
    // `alias` names the body each joined one became, for a card that grows out of it.
    function joinRuns(lines: var): var {
        // Measured inside the frame: what stands past its inner edge melts into the wall either way.
        const inset = root.attached && IrisFrame.framed ? IrisFrame.band : 0
        const inside = shape => {
            const x = Math.max(inset, shape.x), y = Math.max(inset, shape.y)
            return Object.assign({}, shape, { x: x, y: y, width: Math.min(root.width - inset, shape.x + shape.width) - x,
                height: Math.min(root.height - inset, shape.y + shape.height) - y })
        }
        const joins = root.barred || root.attached
        const out = lines.map(line => ({ shape: joins ? inside(line.shape) : line.shape, side: line.side, ids: [line.shape.id] }))
        const near = 3
        const reach = root.looseGap + near
        const run = (a, b, along) => {
            const lo = along ? "y" : "x", span = along ? "height" : "width"
            const at = along ? "x" : "y", wide = along ? "width" : "height"
            return Math.abs(a[at] - b[at]) <= near && Math.abs(a[at] + a[wide] - b[at] - b[wide]) <= near
                && Math.max(a[lo], b[lo]) - Math.min(a[lo] + a[span], b[lo] + b[span]) <= reach
        }
        // Floating unclustered bubbles stand apart by choice (`iris.bubbles.cluster` off); on the frame they are one body anyway.
        for (let joined = joins; joined;) {
            joined = false
            for (let i = 0; i < out.length && !joined; i++) for (let j = i + 1; j < out.length && !joined; j++) {
                const a = out[i].shape, b = out[j].shape
                if (!run(a, b, true) && !run(a, b, false)) continue
                const x = Math.min(a.x, b.x), y = Math.min(a.y, b.y)
                const width = Math.max(a.x + a.width, b.x + b.width) - x, height = Math.max(a.y + a.height, b.y + b.height) - y
                const keep = a.width * a.height >= b.width * b.height ? out[i] : out[j]
                out[i] = { shape: Object.assign({}, keep.shape, { x: x, y: y, width: width, height: height,
                    radius: IrisStyle.pieceRadius(Math.min(width, height)), id: keep.shape.id }),
                    side: keep.side, ids: out[i].ids.concat(out[j].ids) }
                out.splice(j, 1)
                joined = true
            }
        }
        const alias = {}
        for (const line of out) for (const id of line.ids) alias[id] = line.shape.id
        return { lines: out, alias: alias }
    }
    // The surface a slot stands on, as the field draws it: its line (or itself, alone) run out to the corner it starts from.
    function surfaceOf(slot: string): var {
        const plate = root.plateFor(slot)
        if (plate) return root.towardCorner({ x: plate.x, y: plate.y, width: plate.width, height: plate.height }, plate.zone, false)
        const rect = root.rects[root.allSlots.indexOf(slot)]
        return rect ? root.towardCorner({ x: rect.x, y: rect.y, width: rect.size, height: rect.size }, root.placeName(slot), true) : null
    }
    // Everything on this output a body must keep off (IrisFrame.surfaces): one list, whoever opens the body.
    readonly property var standing: {
        const out = []
        const seen = {}
        for (let i = 0; i < root.allSlots.length; i++) {
            const slot = root.allSlots[i]
            if (!root.rects[i] || root.tuckGone(root.sideOf(slot))) continue
            const key = root.plateFor(slot) ? "plate:" + root.plateKey(slot) : slot
            if (seen[key]) continue
            seen[key] = true
            const shape = root.surfaceOf(slot)
            if (!shape) continue
            const plate = root.plateFor(slot)
            const rect = root.rects[i]
            out.push(Object.assign(shape, { fuse: root.edgeFuseOn(IrisFrame.edgeOf(root.placeName(slot))),
                core: plate ?? { x: rect.x, y: rect.y, width: rect.size, height: rect.size } }))
        }
        const island = root.island
        if (island && island.width > 0 && island.height > 0)
            out.push({ x: island.x, y: island.y, width: island.width, height: island.height })
        const dock = IrisState.dockBody?.[root.screenName] ?? []
        for (const shape of (Array.isArray(dock) ? dock : []))
            if (shape?.id === "dock") out.push({ x: shape.x, y: shape.y, width: shape.width, height: shape.height })
        const sidebars = Config.options?.iris?.sidebars ?? ({})
        // A side panel stands past whatever holds its wall (the band, the rail, the Dock); a panel switched off holds nothing.
        if (GlobalStates.sidebarLeftOpen && GlobalStates.sidebarLeftPresentationOutput === root.screenName
                && (sidebars?.left?.enable ?? true)) {
            const o = sidebars?.left ?? ({})
            const width = Math.max(300, Math.min(600, Number(o?.width ?? 380))) * root.d
            const notch = (o?.notch ?? false) && IrisFrame.insetOn("left", root.screenName) <= IrisFrame.band
            out.push({ x: 0, y: 0, width: IrisFrame.insetOn("left", root.screenName) + width + (notch ? 0 : 12 * root.d), height: root.height })
        }
        if (GlobalStates.sidebarRightOpen && GlobalStates.sidebarRightPresentationOutput === root.screenName
                && (sidebars?.right?.enable ?? true)) {
            const o = sidebars?.right ?? ({})
            const width = Math.max(300, Math.min(600, Number(o?.width ?? 380))) * root.d
            const notch = (o?.notch ?? false) && IrisFrame.insetOn("right", root.screenName) <= IrisFrame.band
            const depth = IrisFrame.insetOn("right", root.screenName) + width + (notch ? 0 : 12 * root.d)
            out.push({ x: root.width - depth, y: 0, width: depth, height: root.height })
        }
        return out
    }
    onStandingChanged: IrisFrame.publishSurfaces(root.screenName, root.standing)
    readonly property var fieldShapes: {
        void (card.x + card.y + card.width + card.height + card.progress)
        const out = []
        const sides = []
        const lines = []
        for (const plate of root.plates) {
            const side = root.plateSide(plate)
            if (root.tuckGone(side)) continue
            lines.push({ shape: root.tucked(root.towardCorner({ x: plate.x, y: plate.y, width: plate.width, height: plate.height,
                radius: IrisStyle.pieceRadius(Math.min(plate.width, plate.height)), id: "plate:" + plate.zone }, plate.zone, false), side),
                side: side })
        }
        for (let i = 0; i < root.allSlots.length; i++) {
            const slot = root.allSlots[i]
            const rect = root.rects[i]
            if (!rect || root.plateFor(slot)) continue
            const carriedSlot = root.ownerSlot(slot)
            if (root.drag?.slot === carriedSlot || (landing.running && landing.slot === carriedSlot)) continue
            const side = root.sideOf(slot)
            if (root.tuckGone(side)) continue
            lines.push({ shape: root.tucked(root.towardCorner({ x: rect.x, y: rect.y, width: rect.size, height: rect.size,
                radius: IrisStyle.pieceRadius(rect.size), id: "piece:" + slot }, root.placeName(slot), true), side),
                side: side })
        }
        const runs = root.joinRuns(lines)
        const alias = runs.alias
        const cornered = []
        runs.lines.forEach((line, i) => {
            const holder = runs.lines.find((other, j) => i !== j && root.holds(other.shape, line.shape) && (j < i || !root.holds(line.shape, other.shape)))
            if (holder) { for (const id in alias) if (alias[id] === line.shape.id) alias[id] = holder.shape.id }
            else {
                const body = root.meltInto(line.shape, line.side, sides)
                out.push(body)
                if (body.runsTo) cornered.push({ body: body, side: line.side })
            }
        })
        root.weldElbows(cornered)
        for (const side of sides) out.unshift(root.edgeBody(side))
        if (carried.shown && !root.carryingIsland) {
            const size = root.size * carried.scale
            out.push({ x: carried.at.x - size / 2, y: carried.at.y - size / 2,
                width: size, height: size, radius: IrisStyle.pieceRadius(size) })
        }
        if (root.cardPresent && card.width > 1) {
            const body = card.bodyRect
            if (body.width > 1 && body.height > 1) {
                const joinOrigin = IrisStyle.cardJoins
                const joinRise = joinOrigin && root.cardOriginId.length > 0
                    ? IrisStyle.ramp(card.progress, 0.08, 0.3) : 0
                out.push({ x: body.x, y: body.y, width: body.width, height: body.height,
                    radius: body.radius, paints: true, fuse: Math.round(IrisStyle.fuseDeep * joinRise), id: "card", glass: IrisStyle.surfaceGlass("cards"),
                    joins: joinRise > 0 ? (alias[root.cardOriginId] ?? root.cardOriginId) : "" })
            }
        }
        return out
    }
    // Every floating piece on its own, grouped or not, for the edit layer to outline.
    readonly property var pieceShapes: {
        if (!IrisState.edit) return []
        const out = []
        for (let i = 0; i < root.allSlots.length; i++) {
            const rect = root.rects[i]
            if (rect) out.push({ id: "piece:" + root.allSlots[i], x: rect.x, y: rect.y, width: rect.size, height: rect.size,
                radius: IrisStyle.pieceRadius(rect.size) })
        }
        return out
    }
    // What takes the pointer: an auto-hidden edge's reveal strip first (the input regions are counted), then what is out.
    readonly property var hitRects: {
        const out = []
        for (const edge of [tuckTop, tuckBottom, tuckLeft, tuckRight]) if (edge.strip) out.push(edge.strip)
        for (const plate of root.plates) if (root.tuckShown(root.plateSide(plate))) out.push(plate)
        for (let i = 0; i < root.allSlots.length; i++) {
            const rect = root.rects[i]
            if (!rect || root.plateFor(root.allSlots[i]) || !root.tuckShown(root.sideOf(root.allSlots[i]))) continue
            out.push({ x: rect.x, y: rect.y, width: rect.size, height: rect.size })
        }
        return out
    }

    // Auto-hide (iris.bubbles.autoHide): the bubbles on each edge tuck past it together and come back when the pointer
    // rests on that edge, the way the Island and the Dock do. A bubble placed freely over the desktop has no edge and stays.
    readonly property bool autoHide: Boolean(root.options?.autoHide ?? false) && root.bubblesHere
    readonly property bool workspaceEmpty: {
        if (!root.autoHide || !(root.options?.revealOnEmpty ?? true)) return false
        if (typeof CompositorService.workspaceEmptyOnOutput === "function")
            return CompositorService.workspaceEmptyOnOutput(root.screenName)
        if (!CompositorService.isNiri) return false
        const active = (NiriService.allWorkspaces ?? []).find(ws => ws.output === (root.screenName) && ws.is_active)
        return active !== undefined && !(NiriService.windows ?? []).some(w => w.workspace_id === active.id)
    }
    // The bubble whose menu is open: its edge stays out while the menu does.
    property string menuSlot: ""
    readonly property bool tuckHeld: root.workspaceEmpty || root.drag !== null || landing.running || root.cardPresent
        || root.controlSlot.length > 0 || root.menuSlot.length > 0 || IrisState.edit
    function sideOf(slot: string): string { return IrisFrame.edgeOf(root.placeName(slot)) }
    function plateSide(plate: var): string { return plate.side ?? IrisFrame.edgeOf(plate.zone) }
    // Per edge, what rests on it: how far it travels to leave the screen, and the stretch that brings it back.
    readonly property var edgeRest: {
        const out = {}
        if (!root.autoHide) return out
        const note = (side, x, y, w, h) => {
            if (side.length === 0) return
            const rest = out[side] ?? (out[side] = { depth: 0, lo: Infinity, hi: -Infinity, boxes: [] })
            const inner = side === "top" ? y + h : side === "bottom" ? root.height - y : side === "left" ? x + w : root.width - x
            rest.depth = Math.max(rest.depth, inner + Math.round(16 * root.d))
            const along = IrisFrame.vertical(side)
            rest.lo = Math.min(rest.lo, along ? y : x)
            rest.hi = Math.max(rest.hi, along ? y + h : x + w)
            rest.boxes.push({ x: x, y: y, width: w, height: h })
        }
        for (const plate of root.plates) note(root.plateSide(plate), plate.x, plate.y, plate.width, plate.height)
        root.allSlots.forEach((slot, i) => {
            const rect = root.rects[i]
            if (rect && !root.plateFor(slot)) note(root.sideOf(slot), rect.x, rect.y, rect.size, rect.size)
        })
        return out
    }
    function edgeTuck(side: string): var {
        return side === "top" ? tuckTop : side === "bottom" ? tuckBottom : side === "left" ? tuckLeft : side === "right" ? tuckRight : null
    }
    function tuckShown(side: string): bool { return root.edgeTuck(side)?.revealed ?? true }
    function tuckGone(side: string): bool { return root.edgeTuck(side)?.gone ?? false }
    function tuckShift(side: string): point {
        const shift = root.edgeTuck(side)?.shift ?? 0
        return side === "top" ? Qt.point(0, -shift) : side === "bottom" ? Qt.point(0, shift)
            : side === "left" ? Qt.point(-shift, 0) : Qt.point(side === "right" ? shift : 0, 0)
    }
    function tucked(shape: var, side: string): var {
        const shift = root.tuckShift(side)
        shape.x += shift.x
        shape.y += shift.y
        return shape
    }
    readonly property var goneSides: ["top", "bottom", "left", "right"].filter(side => root.tuckGone(side))
    onGoneSidesChanged: bodiesSettle.restart()
    // Where the pointer is on the chassis, from its one window-wide hover (IrisBar's canvasHover): a handler of the stage's
    // own over the whole output took the hover from the Island's edge strip beneath it.
    property bool pointerIn: false
    property point pointerAt: Qt.point(-1, -1)
    component EdgeTuck: Item {
        id: edge
        required property string side
        readonly property var rest: root.edgeRest[edge.side] ?? null
        property bool intent: false
        readonly property bool revealed: edge.rest === null || root.tuckHeld || edge.intent
        property real tuck: edge.revealed ? 0 : 1
        Behavior on tuck { NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.morphCurve } }
        readonly property bool gone: edge.tuck >= 1
        // The last depth stays while the bubbles come back after auto-hide is switched off.
        property real depth: 0
        onRestChanged: if (edge.rest) edge.depth = edge.rest.depth
        readonly property real shift: edge.depth * edge.tuck
        // The bubbles are off the screen while hidden: a strip along the edge, wider than their stretch, catches the pointer.
        readonly property var strip: {
            if (!edge.rest) return null
            const deep = Math.max(2, IrisFrame.band + 2)
            const slack = Math.round(40 * root.d)
            const along = IrisFrame.vertical(edge.side)
            const lo = Math.max(0, edge.rest.lo - slack)
            const hi = Math.min(along ? root.height : root.width, edge.rest.hi + slack)
            if (edge.side === "top") return { x: lo, y: 0, width: hi - lo, height: deep }
            if (edge.side === "bottom") return { x: lo, y: root.height - deep, width: hi - lo, height: deep }
            if (edge.side === "left") return { x: 0, y: lo, width: deep, height: hi - lo }
            return { x: root.width - deep, y: lo, width: deep, height: hi - lo }
        }
        readonly property bool near: {
            if (!edge.strip || !root.pointerIn) return false
            const at = root.pointerAt
            const inside = box => at.x >= box.x && at.x < box.x + box.width && at.y >= box.y && at.y < box.y + box.height
            return inside(edge.strip) || (edge.revealed && (edge.rest?.boxes ?? []).some(inside))
        }
        onNearChanged: {
            if (edge.near) {
                hideDelay.stop()
                if (!edge.intent) revealDwell.restart()
            } else {
                revealDwell.stop()
                hideDelay.restart()
            }
        }
        Timer { id: revealDwell; interval: 110; onTriggered: edge.intent = true }
        Timer { id: hideDelay; interval: 420; onTriggered: if (!edge.near) edge.intent = false }
    }
    EdgeTuck { id: tuckTop; side: "top" }
    EdgeTuck { id: tuckBottom; side: "bottom" }
    EdgeTuck { id: tuckLeft; side: "left" }
    EdgeTuck { id: tuckRight; side: "right" }

    function dockCatches(zone: string, x: real, y: real): bool {
        if (!root.dockOn) return false
        const b = root.dockBodyNow
        const reach = Math.round(24 * root.d)
        if (b && x > b.x - reach && x < b.x + b.width + reach && y > b.y - reach && y < b.y + b.height + reach) return true
        const side = IrisFrame.edgeOf(zone)
        if (side.length === 0 || root.ownerOf(side) !== "dock") return false
        const span = root.ownerSpan("dock", side)
        const along = IrisFrame.vertical(side) ? y : x
        const clear = root.size / 2 + Math.round(12 * root.d)
        return along + clear > span.lo && along - clear < span.hi
    }
    function dockTarget(x: real, y: real): var {
        const home = IrisState.dockHome
        if (home && home.screen === root.screenName && root.drag && home.appId === IrisPieces.appIdOf(root.drag.slot))
            return { zone: "dock", x: home.x, y: home.y }
        const b = root.dockBodyNow
        if (!b) return { zone: "dock", x: x, y: y }
        const vertical = IrisFrame.vertical(IrisFrame.dockEdge)
        const half = Math.min(b.width, b.height) / 2
        return { zone: "dock",
            x: vertical ? b.x + b.width / 2 : Math.max(b.x + half, Math.min(b.x + b.width - half, x)),
            y: vertical ? Math.max(b.y + half, Math.min(b.y + b.height - half, y)) : b.y + b.height / 2 }
    }
    function resolve(x: real, y: real): var {
        const place = root.resolvePlace(x, y)
        if (place && root.drag && !root.carryingIsland && root.isApp(root.drag.slot) && place.zone !== "island"
            && root.dockCatches(place.zone, place.x ?? x, place.y ?? y)) return root.dockTarget(x, y)
        return place
    }
    function resolvePlace(x: real, y: real): var {
        if (!root.drag) return null
        if (root.carryingIsland) {
            const sides = [{ zone: "top", d: y }, { zone: "bottom", d: root.height - y },
                { zone: "left", d: x }, { zone: "right", d: root.width - x }].sort((a, b) => a.d - b.d)
            return { zone: sides[0].zone }
        }
        if (!root.isExtra(root.drag.slot)) {
            const slot = root.slotCentre(root.drag.slot)
            if (Math.hypot(x - slot.x, y - slot.y) < root.attachDistance) return { zone: "island", x: slot.x, y: slot.y }
        } else if (root.zonedBar && IrisState.edit) {
            const target = root.barTarget?.(x, y)
            if (target) return { zone: "island", barZone: target.zone, before: target.before, x: x, y: y }
        } else if (root.islandReach(x, y) < root.attachDistance) {
            const centre = root.islandCentre()
            return { zone: "island", x: centre.x, y: centre.y }
        }
        const snapping = root.snapping
        let best = null
        // A line catches along all of it: each spot it could take (before its first bubble, between two, past its last) is
        // a target, and the nearest one is where the bubble goes.
        for (const z of snapping ? root.baseZones : []) {
            const count = (root.baseLines[z.zone] ?? []).length
            for (let index = 0; index <= count; index++) {
                const at = root.dropPoint(z.zone, index)
                const distance = Math.hypot(x - at.x, y - at.y)
                if (distance < root.snapDistance && (!best || distance < best.distance))
                    best = { zone: z.zone, index: index, x: at.x, y: at.y, distance: distance }
            }
        }
        if (best) return best
        if (snapping) {
            const reach = root.snapDistance * 0.6
            const sides = [
                { side: "top", distance: Math.abs(y - root.edgeLine) },
                { side: "bottom", distance: Math.abs(root.height - root.edgeLine - y) },
                { side: "left", distance: Math.abs(x - root.edgeLine) },
                { side: "right", distance: Math.abs(root.width - root.edgeLine - x) }
            ].sort((a, b) => a.distance - b.distance)
            const g = root.island
            const clear = at => !g || at.x + root.size / 2 + root.looseGap < g.x || at.x - root.size / 2 - root.looseGap > g.x + g.width
                || at.y + root.size / 2 + root.looseGap < g.y || at.y - root.size / 2 - root.looseGap > g.y + g.height
            if (sides[0].distance < reach) {
                const at = root.edgePoint(sides[0].side, x / Math.max(1, root.width), y / Math.max(1, root.height))
                if (clear(at)) return { zone: "edge:" + sides[0].side, x: at.x, y: at.y }
            }
        }
        const free = root.clampPoint(x, y)
        return { zone: "free", x: free.x, y: free.y }
    }
    readonly property bool snapping: root.options?.snap ?? true
    readonly property var target: root.drag ? root.resolve(root.drag.x, root.drag.y) : null

    function writeEntry(slot: string, place): void {
        slot = root.ownerSlot(slot)
        const updates = {}
        if ((place.index ?? -1) >= 0) {
            const line = (root.baseLines[place.zone] ?? []).filter(other => other !== slot)
            line.splice(Math.min(place.index, line.length), 0, slot)
            const order = root.lineOrder.filter(entry => entry && entry.place !== place.zone)
                .map(entry => ({ place: String(entry.place), slots: Array.from(entry.slots ?? []).map(String) }))
            order.push({ place: place.zone, slots: line })
            updates["iris.bubbles.order"] = order
        }
        if (root.isApp(slot)) {
            if (Object.keys(updates).length) Config.setNestedValues(updates)
            const appId = IrisPieces.appIdOf(slot)
            if (place.zone === "island" || place.zone === "dock") IrisPieces.removeApp(appId)
            else IrisPieces.placeApp(appId, place.zone,
                Math.round((place.x ?? 0) / Math.max(1, root.width) * 10000) / 10000,
                Math.round((place.y ?? 0) / Math.max(1, root.height) * 10000) / 10000)
            return
        }
        // A slot that resolves to no known path would write half of this and drop the
        // rest, which is how a piece disappears instead of moving.
        if (!root.allSlots.includes(slot)) {
            console.warn("IrisStage: refusing to place unknown slot", slot)
            return
        }
        const path = root.configPath(slot)
        updates[path + ".place"] = place.zone
        if (root.isExtra(slot)) {
            const kind = slot.slice(6)
            const onIsland = place.zone === "island"
            updates[path + ".enable"] = !onIsland
            // One piece, one place: the Island carries it in bar.pieces, or it floats as
            // an extra. Landing on the Island joins that list, leaving it drops out of it.
            const carried = Array.from(Config.options?.iris?.bar?.pieces ?? []).map(entry => String(entry))
            if (onIsland && place.barZone !== undefined) {
                const previous = IrisOptions.barZonesFor(root.screenName)
                const next = previous.map(list => list.filter(id => id !== kind))
                const list = next[place.barZone]
                const at = list.indexOf(String(place.before ?? ""))
                list.splice(at < 0 ? list.length : at, 0, kind)
                Object.assign(updates, IrisOptions.barZoneWrites(next, previous))
            } else if (onIsland && !carried.includes(kind)) {
                updates["iris.bar.pieces"] = carried.concat([kind])
            } else if (!onIsland) {
                if (carried.includes(kind)) updates["iris.bar.pieces"] = carried.filter(entry => entry !== kind)
                if (root.drag?.barOrigin) IrisOptions.barZonePaths.forEach((key, i) => {
                    const list = IrisOptions.configuredBarZones()[i]
                    if (list.includes(kind)) updates[key] = list.filter(id => id !== kind)
                })
            }
        }
        if (place.zone === "free" || place.zone.startsWith("edge:")) {
            updates[path + ".fx"] = Math.round(place.x / Math.max(1, root.width) * 10000) / 10000
            updates[path + ".fy"] = Math.round(place.y / Math.max(1, root.height) * 10000) / 10000
        }
        Config.setNestedValues(updates)
    }

    Component.onCompleted: { root.land(); root.publishAbsorbed(); bodiesSettle.restart(); IrisFrame.publishSurfaces(root.screenName, root.standing) }
    Connections {
        target: IrisState
        function onBubbleDragChanged(): void { root.land() }
    }
    function land(): void {
        const drag = root.drag
        if (!drag || !drag.released || landing.running) return
        const place = root.resolve(drag.x, drag.y)
        if (root.carryingIsland) {
            IrisState.bubbleDrag = null
            if (place.zone !== IrisFrame.islandEdge) {
                const layout = String(Config.options?.iris?.bar?.layout ?? "island")
                if (drag.barOrigin) {
                    const current = IrisOptions.barZonesFor(root.screenName)
                    const updates = IrisOptions.barZoneWrites(current, current)
                    updates["iris.bar.position"] = place.zone
                    if (["pods", "menubar"].includes(layout) && ["left", "right"].includes(place.zone))
                        updates["iris.bar.layout"] = "full"
                    Config.setNestedValues(updates)
                } else Config.setNestedValue("iris.bar.position", place.zone)
            }
            return
        }
        landing.slot = drag.slot
        landing.kind = drag.kind
        landing.fromX = drag.x
        landing.fromY = drag.y
        landing.attaching = place.zone === "island" || place.zone === "dock"
        // Onto the Dock the bubble grows into the Dock icon it becomes (the face's icon is its width less 12·d).
        landing.endScale = place.zone === "dock" ? IrisFrame.dockIcon / Math.max(1, root.size - 12 * root.d) : 1
        root.writeEntry(drag.slot, place)
        const lands = landing.attaching ? Qt.point(place.x, place.y) : root.placeOf(drag.slot)
        landing.toX = lands.x
        landing.toY = lands.y
        landing.restart()
    }
    SequentialAnimation {
        id: landing
        property string slot: ""
        property string kind: ""
        property real fromX: 0
        property real fromY: 0
        property real toX: 0
        property real toY: 0
        property bool attaching: false
        property real endScale: 1
        NumberAnimation {
            target: carried
            property: "travel"
            from: 0
            to: 1
            duration: IrisStyle.moveDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: IrisStyle.moveCurve
        }
        ScriptAction { script: IrisState.bubbleDrag = null }
    }

    component ZonePlate: Item {
        id: plate
        required property string zone
        readonly property var current: root.plateAt(plate.zone) ? root.plateShape(plate.zone) : null
        property real shapeX: 0
        property real shapeY: 0
        property real shapeWidth: 0
        property real shapeHeight: 0
        onCurrentChanged: {
            if (!plate.current) return
            plate.shapeX = plate.current.x
            plate.shapeY = plate.current.y
            plate.shapeWidth = plate.current.width
            plate.shapeHeight = plate.current.height
        }
        x: plate.shapeX
        y: plate.shapeY
        width: plate.shapeWidth
        height: plate.shapeHeight
        opacity: plate.current ? 1 : 0
        visible: plate.opacity > 0 && plate.width > 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }

    }
    ZonePlate { zone: IrisPieces.zones[0] }
    ZonePlate { zone: IrisPieces.zones[1] }
    ZonePlate { zone: IrisPieces.zones[2] }
    ZonePlate { zone: IrisPieces.zones[3] }
    ZonePlate { zone: IrisPieces.zones[4] }
    ZonePlate { zone: IrisPieces.zones[5] }
    ZonePlate { zone: IrisPieces.zones[6] }
    ZonePlate { zone: IrisPieces.zones[7] }
    ZonePlate { zone: IrisPieces.zones[8] }
    ZonePlate { zone: IrisPieces.zones[9] }
    ZonePlate { zone: "tray" }

    component FloatingBubble: Item {
        id: bubble
        z: 2
        required property string slot
        required property int pieceIndex
        readonly property string kind: root.kindOf(bubble.slot)
        readonly property var rect: root.rects[bubble.pieceIndex] ?? null
        readonly property bool floating: bubble.rect !== null
        readonly property string owner: root.ownerSlot(bubble.slot)
        readonly property var trayItem: bubble.kind === "trayApp" ? root.trayItemOf(bubble.slot) : null
        readonly property bool carried: root.drag?.slot === bubble.owner || (landing.running && landing.slot === bubble.owner)
        readonly property bool plated: bubble.floating && root.plateFor(bubble.slot) !== null
        readonly property real absorb: bubble.plated ? root.absorbOf(bubble.slot) : 0
        width: bubble.floating ? bubble.rect.size : 0
        height: width
        x: bubble.floating ? bubble.rect.x : 0
        y: bubble.floating ? bubble.rect.y : 0
        readonly property string side: root.sideOf(bubble.slot)
        readonly property point tuck: root.tuckShift(bubble.side)
        transform: Translate { x: bubble.tuck.x; y: bubble.tuck.y }
        visible: bubble.floating && !root.tuckGone(bubble.side)
        property bool placed: false
        readonly property bool menuUp: pieceMenu.active || trayMenu.opened
        onMenuUpChanged: {
            if (bubble.menuUp) root.menuSlot = bubble.slot
            else if (root.menuSlot === bubble.slot) root.menuSlot = ""
        }
        Component.onDestruction: {
            if (root.controlIntentSlot === bubble.slot) root.controlIntentSlot = ""
            if (root.menuSlot === bubble.slot) root.menuSlot = ""
        }
        Component.onCompleted: bubble.settle()
        onFloatingChanged: bubble.settle()
        function settle(): void {
            bubble.report()
            if (!bubble.floating) { bubble.placed = false; return }
            settleTimer.restart()
        }
        Timer { id: settleTimer; interval: 0; onTriggered: bubble.placed = bubble.floating }
        Behavior on x { enabled: bubble.placed; NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
        Behavior on y { enabled: bubble.placed; NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
        function report(): void {
            if (bubble.carried) return
            root.publishCentre(bubble.slot, bubble.x + bubble.width / 2, bubble.y + bubble.height / 2)
        }
        onXChanged: bubble.report()
        onYChanged: bubble.report()
        onCarriedChanged: bubble.report()
        readonly property bool yielded: root.placeName(bubble.slot) === "island"
            && (IrisFrame.placeBodies["spotlight"]?.screen ?? "") === root.screenName
        readonly property bool covered: IrisState.edit && root.coveredByEditor(bubble.x + bubble.tuck.x, bubble.y + bubble.tuck.y, bubble.width, bubble.height)
        opacity: bubble.carried || bubble.yielded || bubble.covered ? 0 : 1
        enabled: !bubble.covered
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }

        IrisBubbleFace {
            bodyless: true
            anchors.fill: parent
            screenName: root.screenName
            kind: bubble.kind
            appId: bubble.kind === "app" ? IrisPieces.appIdOf(bubble.slot) : ""
            trayItem: bubble.trayItem
            plated: bubble.plated
            absorb: bubble.absorb
            pressed: grip.pressed && !grip.lifting
            hovered: bubbleHover.hovered
            open: IrisState.edit ? IrisState.editSelection === bubble.owner : (root.cardOpen && root.cardSource === (bubble.rect?.source ?? "float-" + bubble.slot)) || bubble.menuUp
        }
        property real wheelAccumulator: 0
        HoverHandler {
            id: bubbleHover
            cursorShape: Qt.PointingHandCursor
            onHoveredChanged: {
                if (bubble.kind !== "controls" && (bubble.kind !== "battery" || root.opensCards)) return
                if (bubbleHover.hovered) root.controlIntentSlot = bubble.slot
                else if (root.controlIntentSlot === bubble.slot) root.controlIntentSlot = ""
            }
        }
        WheelHandler {
            enabled: !IrisState.edit && bubble.kind === "trayApp"
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => bubble.trayItem?.scroll(event.angleDelta.y || event.angleDelta.x, event.angleDelta.y === 0)
        }
        WheelHandler {
            enabled: !IrisState.edit && (bubble.kind === "sound" || bubble.kind === "mic")
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                bubble.wheelAccumulator += event.angleDelta.y || event.pixelDelta.y * 4
                const steps = Math.trunc(bubble.wheelAccumulator / 120)
                if (steps === 0) return
                bubble.wheelAccumulator -= steps * 120
                IrisState.quietLevels()
                if (bubble.kind === "mic") Audio.setSourceVolume(Math.max(0, Math.min(1, (Audio.micVolume ?? 0) + steps * 0.05)))
                else Audio.setSinkVolume(Math.max(0, Math.min(Math.max(1, Audio.ceiling), (Audio.value ?? 0) + steps * 0.05)))
            }
        }
        IrisBubbleGrip {
            id: grip
            anchors.fill: parent
            slot: bubble.owner
            kind: bubble.kind === "trayApp" ? "tray" : bubble.kind
            screenName: root.screenName
            holdLifts: !IrisState.edit
            pullDistance: IrisState.edit ? 6 * root.d : 0
            onTapped: {
                if (IrisState.edit) {
                    IrisState.editSelection = IrisState.editSelection === bubble.owner ? "" : bubble.owner
                    return
                }
                if (bubble.trayItem?.onlyMenu && bubble.trayItem?.hasMenu) { trayMenu.open(); return }
                root.activate(bubble.slot, bubble.kind, bubble.rect)
            }
        }
        Rectangle {
            id: editBadge
            visible: IrisState.edit && bubble.floating && !bubble.carried && (bubbleHover.hovered || IrisState.editSelection === bubble.owner || homeHover.hovered)
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: -Math.round(2 * root.d)
            anchors.topMargin: -Math.round(2 * root.d)
            width: Math.round(16 * root.d)
            height: width
            radius: IrisStyle.capsule(width)
            color: IrisStyle.danger
            border.width: Math.max(1, Math.round(root.d))
            border.color: IrisStyle.bodySurface
            scale: IrisState.edit ? 1 : 0
            MaterialSymbol {
                anchors.centerIn: parent
                text: "remove"
                fill: 1
                iconSize: Math.round(12 * root.d)
                color: IrisStyle.onTint
            }
            HoverHandler { id: homeHover }
            MouseArea {
                anchors.fill: parent
                anchors.margins: -Math.round(4 * root.d)
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: root.homeText(bubble.slot)
                onClicked: root.sendHome(bubble.slot)
            }
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: bubble.kind === "trayApp" ? Qt.RightButton | Qt.MiddleButton : Qt.RightButton
            onPressed: event => {
                if (bubble.kind === "trayApp" && event.button === Qt.MiddleButton) {
                    bubble.trayItem?.secondaryActivate()
                    return
                }
                if (bubble.kind === "trayApp" && bubble.trayItem?.hasMenu) {
                    trayMenu.open()
                    return
                }
                pieceMenu.model = root.pieceMenu(bubble.slot, bubble.kind, bubble.rect)
                pieceMenu.requestOpen()
            }
        }
        IrisDesktopMenu {
            id: pieceMenu
            anchorItem: bubble
            opensToward: root.menuToward(bubble.slot)
        }
        IrisTrayMenu {
            id: trayMenu
            handle: bubble.trayItem?.menu ?? null
            anchorItem: bubble
            opensToward: root.menuToward(bubble.slot)
            title: String(bubble.trayItem?.tooltipTitle || bubble.trayItem?.title || bubble.trayItem?.id || "")
            icon: bubble.trayItem ? TrayService.getSafeIcon(bubble.trayItem) : ""
            extra: [{ text: Translation.tr("Tray bubble…"), iconName: "widgets", keepOpen: true, action: () => {
                trayMenu.close()
                pieceMenu.model = root.pieceMenu(bubble.slot, "tray", bubble.rect)
                pieceMenu.requestOpen()
            } }]
        }
        Connections {
            target: IrisState
            enabled: bubble.floating
            function onBubbleMenuRequestChanged(): void {
                const want = IrisState.bubbleMenuRequest
                if (want.length === 0 || !root.answersBubbles) return
                if (want !== bubble.kind && want !== bubble.slot) return
                IrisState.bubbleMenuRequest = ""
                if (bubble.kind === "trayApp" && bubble.trayItem?.hasMenu) { trayMenu.open(); return }
                pieceMenu.model = root.pieceMenu(bubble.slot, bubble.kind, bubble.rect)
                pieceMenu.requestOpen()
            }
        }
    }
    Repeater {
        model: root.allSlots
        Loader {
            id: bubbleSlot
            required property int index
            required property string modelData
            z: 2
            active: root.bubblesHere && (root.rects[bubbleSlot.index] ?? null) !== null
            sourceComponent: FloatingBubble {
                slot: bubbleSlot.modelData
                pieceIndex: bubbleSlot.index
            }
        }
    }

    readonly property bool opensCards: String(root.options?.opens ?? "card") === "card"
    function toggleCard(slot: string, kind: string, rect: var): void {
        const source = rect?.source ?? "float-" + slot
        if (IrisState.bubbleCard?.source === source) { IrisState.bubbleCard = null; return }
        if (!rect) return
        IrisState.bubbleCard = { kind: kind, source: source, screen: root.screenName,
            x: rect.x, y: rect.y, width: rect.size, height: rect.size, radius: IrisStyle.pieceRadius(rect.size) }
    }
    Connections {
        target: IrisState
        function onBubbleCardRequestChanged(): void {
            const kind = IrisState.bubbleCardRequest
            if (kind.length === 0 || !root.answersBubbles) return
            const index = root.allSlots.findIndex((slot, i) => root.rects[i] !== null && root.kindOf(slot) === kind)
            if (index < 0) return
            IrisState.bubbleCardRequest = ""
            root.toggleCard(root.allSlots[index], kind, root.rects[index])
        }
    }

    property string controlSlot: ""
    property string controlIntentSlot: ""
    readonly property bool controlIntent: root.controlIntentSlot.length > 0
    function toggleControls(slot: string, rect: var): void {
        if (GlobalStates.controlPanelOpen && IrisState.morphOwner === "stage" && root.controlSlot === slot) {
            GlobalStates.controlPanelOpen = false
            return
        }
        if (GlobalStates.controlPanelOpen) GlobalStates.controlPanelOpen = false
        IrisState.bubbleCard = null
        root.controlSlot = slot
        root.publishOrigin(slot, rect)
        Qt.callLater(() => GlobalStates.controlPanelOpen = true)
    }
    Connections {
        target: IrisState
        function onBubbleCardChanged(): void {
            if (IrisState.bubbleCard && GlobalStates.controlPanelOpen) GlobalStates.controlPanelOpen = false
        }
    }
    Connections {
        target: GlobalStates
        function onControlPanelOpenChanged(): void {
            if (GlobalStates.controlPanelOpen && IrisState.bubbleCard) IrisState.bubbleCard = null
            if (!GlobalStates.controlPanelOpen) root.controlSlot = ""
        }
    }
    function publishOrigin(slot: string, rect: var): void {
        const zone = root.plateKey(slot)
        const plate = root.absorption.bySlot[slot] ? null : root.plateAt(zone)
        const stands = root.absorption.bySlot[slot] ? null : root.surfaceOf(slot)
        const inDock = String(rect?.source ?? "").startsWith("dock-")
        IrisState.morphOwner = "stage"
        IrisState.morphOrigin = { x: rect.x, y: rect.y, width: rect.size, height: rect.size,
            radius: IrisStyle.pieceRadius(rect.size), screen: root.screenName, owner: "stage",
            fieldId: inDock ? "dock" : plate ? "plate:" + zone : "piece:" + slot,
            obstacle: stands,
            nestFuse: root.edgeFuseOn(plate ? (plate.side ?? IrisFrame.edgeOf(plate.zone)) : IrisFrame.edgeOf(root.placeName(slot))) }
    }
    function activate(slot: string, kind: string, rect: var): void {
        if (IrisPieces.act(kind, root.screenName)) return
        const workspaceCard = kind === "workspaces"
            && String(root.optionsFor(slot)?.opens ?? "card") === "card"
        if ((workspaceCard || (kind !== "workspaces" && root.opensCards && IrisPieces.cardIds.includes(kind)))
                && (kind !== "media" || String(Config.options?.iris?.player?.bubbleOpens ?? "card") === "card")) {
            root.toggleCard(slot, kind, rect)
        } else if (kind === "media") {
            IrisState.islandPageRequest = "media"
        } else if (kind === "timer" || kind === "record") {
            IrisState.islandPageRequest = "activity"
        } else if (kind === "controls") {
            root.toggleControls(slot, rect)
        } else if (kind === "notifications" || kind === "calendar") {
            GlobalStates.openSidebarRight(root.screenName)
        } else if (kind === "focus") {
            Notifications.silent = !Notifications.silent
        } else if (kind === "battery") {
            root.toggleControls(slot, rect)
        } else if (kind === "weather" || kind === "clock") {
            IrisState.islandPageRequest = "desktop"
        } else if (kind === "tray" || kind === "tools") {
            IrisState.islandPageRequest = kind
        } else if (kind === "trayApp") {
            const item = root.trayItemOf(slot)
            if (item && !TrayService.smartToggle(item)) item.activate()
        } else if (kind === "app") {
            const appId = IrisPieces.appIdOf(slot)
            const app = (TaskbarApps.apps ?? []).find(a => a && a.appId === appId)
            const windows = app?.toplevels ?? []
            if (MinimizedWindows.countMinimizedForApp(appId) > 0) {
                MinimizedWindows.restoreLatestForApp(appId)
            } else if (windows.length > 0) {
                const current = CompositorService.isNiri
                    ? windows.findIndex(w => w.niriWindowId !== undefined && w.niriWindowId === (NiriService.activeWindow?.id ?? -1))
                    : windows.findIndex(w => w.activated)
                const next = windows[(current + 1) % windows.length]
                if (CompositorService.isNiri && next.niriWindowId !== undefined) NiriService.focusWindow(next.niriWindowId)
                else next.activate()
            } else {
                const entry = AppSearch.lookupDesktopEntry(appId)
                if (entry) AppSearch.launchEntry(entry)
            }
        } else if (kind === "workspaces") {
            NiriService.toggleOverview()
        } else if (kind === "sound") {
            Audio.toggleMute()
        } else if (kind === "mic") {
            Audio.toggleMicMute()
        }
    }

    function pieceLabel(slot: string, kind: string): string {
        slot = root.ownerSlot(slot)
        if (root.isApp(slot)) {
            const appId = IrisPieces.appIdOf(slot)
            return AppSearch.appName(appId)
        }
        return IrisPieces.labelOf(root.isExtra(slot) ? slot.slice(6) : slot)
    }
    readonly property var openGlyphs: ({ weather: "wb_sunny", notifications: "notifications", controls: "tune",
        sound: "volume_up", mic: "mic", tools: "timer", media: "play_circle", tray: "widgets",
        timer: "hourglass_top", record: "fiber_manual_record", app: "open_in_new",
        network: "wifi", bluetooth: "bluetooth", vitals: "monitoring", workspaces: "grid_view",
        updates: "deployed_code_update" })
    function openText(kind: string, slot: string): string {
        if (kind === "controls") return Translation.tr("Open Control Center")
        if (kind === "notifications") return Translation.tr("Open notifications")
        if (kind === "media") return Translation.tr("Open the player")
        if (kind === "workspaces") return String(root.optionsFor(slot)?.opens ?? "card") === "card"
            ? Translation.tr("Open workspace card") : Translation.tr("Open the overview")
        if (kind === "app") return Translation.tr("Open")
        return IrisPieces.cardIds.includes(kind) ? Translation.tr("Open its card") : Translation.tr("Open")
    }
    function homeText(slot: string): string {
        slot = root.ownerSlot(slot)
        if (root.isApp(slot)) return Translation.tr("Return to the Dock")
        return root.isExtra(slot) ? Translation.tr("Turn off") : Translation.tr("Return to the Island")
    }
    function sendHome(slot: string): void {
        slot = root.ownerSlot(slot)
        if (root.isApp(slot)) { IrisPieces.removeApp(IrisPieces.appIdOf(slot)); return }
        if (root.isExtra(slot)) { Config.setNestedValue(root.configPath(slot) + ".enable", false); return }
        Config.setNestedValue(root.configPath(slot) + ".place", "island")
    }
    function placeAt(slot: string, zone: string): void { root.writeEntry(slot, { zone: zone }) }
    function placeFreeAt(slot: string, fx: real, fy: real): void {
        root.writeEntry(slot, { zone: "free", x: fx * root.width, y: fy * root.height })
    }
    function pieceMenu(slot: string, kind: string, rect: var): var {
        slot = root.ownerSlot(slot)
        const options = root.optionsFor(slot)
        return [
            { text: root.openText(kind, slot), iconName: root.openGlyphs[kind] ?? "open_in_full",
                action: () => root.activate(slot, kind, rect) },
            { type: "separator" },
            { type: "place", place: root.placeName(slot), hasIsland: !root.isExtra(slot) && !root.isApp(slot),
                fx: Number(options?.fx ?? 0.5), fy: Number(options?.fy ?? 0.5),
                label: root.pieceLabel(slot, kind),
                action: zone => root.placeAt(slot, zone),
                freeAction: (fx, fy) => root.placeFreeAt(slot, fx, fy) },
            { type: "separator" },
            { text: root.homeText(slot), iconName: root.isApp(slot) ? "dock_to_bottom" : "keyboard_return",
                action: () => root.sendHome(slot) },
            { text: Translation.tr("Bubble settings…"), iconName: "tune",
                action: () => {
                    root.publishOrigin(slot, rect)
                    GlobalStates.openSettingsAt("iris", "bubbles")
                } }
        ]
    }

    // The rings a carried bubble can land in: one per line, where the bubble would come to rest past its last bubble
    // (never over one), and one where two lines start on the same spot (an empty corner). Off snapping, only the Island
    // catches it. The ring under the bubble slides to the spot it would take in that line.
    readonly property bool dragging: root.drag !== null
    readonly property string carriedSlot: String(root.drag?.slot ?? "")
    readonly property var hints: {
        if (!root.dragging || root.carryingIsland) return []
        const out = []
        // A ring over a bubble already resting there (an empty corner line whose spot a side line holds) is left out:
        // that line still catches there, and the ring shows once the bubble is over it.
        const resting = []
        for (const z of root.baseZones)
            for (const slot of root.baseLines[z.zone] ?? []) resting.push(root.linePoint(slot, z.zone, root.baseLines[z.zone], root.baseZones))
        const near = (list, at) => list.find(h => Math.hypot(h.x - at.x, h.y - at.y) < root.size * 0.75)
        if (root.snapping) for (const z of root.baseZones) {
            const at = root.dropPoint(z.zone, (root.baseLines[z.zone] ?? []).length)
            if (near(resting, at)) continue
            const same = near(out, at)
            if (same) same.zones.push(z.zone)
            else out.push({ zones: [z.zone], x: at.x, y: at.y })
        }
        if (root.island) {
            const at = root.isExtra(root.carriedSlot) ? root.islandCentre() : root.slotCentre(root.carriedSlot)
            out.push({ zones: ["island"], x: at.x, y: at.y })
        }
        return out
    }
    Repeater {
        model: root.hints
        delegate: Rectangle {
            id: hint
            required property var modelData
            readonly property bool active: hint.modelData.zones.includes(String(root.target?.zone ?? "")) && !root.drag?.released
            readonly property real cx: hint.active && hint.modelData.zones[0] !== "island" ? root.target.x : hint.modelData.x
            readonly property real cy: hint.active && hint.modelData.zones[0] !== "island" ? root.target.y : hint.modelData.y
            width: root.size + 10 * root.d
            height: width
            x: Math.round(hint.cx - width / 2)
            y: Math.round(hint.cy - height / 2)
            radius: IrisStyle.pieceRadius(width)
            color: hint.active ? IrisStyle.tintFillHover(IrisStyle.accent) : IrisStyle.veilLight
            border.width: 0
            opacity: root.drag?.released ? 0 : 1
            Behavior on x { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
            Behavior on y { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        }
    }
    Rectangle {
        readonly property bool shown: (String(root.target?.zone ?? "").startsWith("edge:") || root.target?.zone === "dock"
                || ((root.target?.index ?? -1) >= 0 && !root.hints.some(hint => hint.zones.includes(String(root.target.zone)))))
            && !(root.drag?.released ?? true)
        width: root.size + 10 * root.d
        height: width
        x: Math.round((root.target?.x ?? 0) - width / 2)
        y: Math.round((root.target?.y ?? 0) - height / 2)
        radius: IrisStyle.pieceRadius(width)
        visible: opacity > 0
        opacity: shown ? 1 : 0
        color: IrisStyle.tintFillHover(IrisStyle.accent)
        border.width: 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
    }
    Repeater {
        model: root.carryingIsland ? ["top", "bottom", "left", "right"] : []
        delegate: Rectangle {
            id: edgeHint
            required property string modelData
            readonly property bool active: root.target?.zone === edgeHint.modelData
            readonly property bool side: edgeHint.modelData === "left" || edgeHint.modelData === "right"
            readonly property real along: Math.round(Math.max(root.drag?.width ?? 0, 160 * root.d))
            width: edgeHint.side ? Math.round(root.size) : edgeHint.along
            height: edgeHint.side ? edgeHint.along : Math.round(root.size)
            x: edgeHint.modelData === "left" ? root.margin : edgeHint.modelData === "right" ? root.width - width - root.margin
                : Math.round((root.width - width) / 2)
            y: edgeHint.modelData === "top" ? root.margin : edgeHint.modelData === "bottom" ? root.height - height - root.margin
                : Math.round((root.height - height) / 2)
            radius: Math.min(width, height) / 2
            color: edgeHint.active ? IrisStyle.tintFill(IrisStyle.accent) : IrisStyle.veilLight
            border.width: 0
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        }
    }

    Item {
        id: carried
        property real travel: 0
        readonly property bool shown: (root.drag !== null && root.drag.slot !== "island") || landing.running
        readonly property string slot: landing.running ? landing.slot : String(root.drag?.slot ?? "")
        readonly property point at: landing.running
            ? Qt.point(landing.fromX + (landing.toX - landing.fromX) * carried.travel, landing.fromY + (landing.toY - landing.fromY) * carried.travel)
            : Qt.point(root.drag?.x ?? 0, root.drag?.y ?? 0)
        readonly property real px: carried.at.x
        readonly property real py: carried.at.y
        visible: carried.shown
        function report(): void {
            if (!carried.shown || carried.slot.length === 0) return
            root.publishCentre(carried.slot, carried.at.x, carried.at.y)
        }
        onAtChanged: carried.report()
        onShownChanged: carried.report()
        readonly property real absorb: landing.running && root.plateAt(root.placeName(carried.slot)) !== null
            ? root.absorbOf(carried.slot) : 0
        width: root.size
        height: root.size
        x: carried.at.x - width / 2
        y: carried.at.y - height / 2
        z: 10
        scale: landing.running ? 1.12 + (landing.endScale - 1.12) * carried.travel : 1.12

        IrisBubbleFace {
            anchors.fill: parent
            bodyless: true
            screenName: root.screenName
            absorb: carried.absorb
            kind: landing.running ? landing.kind : String(root.drag?.kind ?? "")
            appId: IrisPieces.isApp(carried.slot) ? IrisPieces.appIdOf(carried.slot) : ""
        }
    }
    Rectangle {
        visible: root.carryingIsland && !(root.drag?.released ?? false)
        width: Math.round(root.drag?.width ?? 160 * root.d)
        height: Math.round(root.size)
        x: (root.drag?.x ?? 0) - width / 2
        y: (root.drag?.y ?? 0) - height / 2
        radius: IrisStyle.capsule(height)
        color: IrisStyle.bodySurface
        opacity: 0.9
        scale: 1.04
    }
    readonly property var cardRequest: IrisState.bubbleCard
        && (IrisState.bubbleCard.screen ?? root.screenName) === root.screenName
        ? IrisState.bubbleCard : null
    property var cardAnchor: null
    onCardRequestChanged: if (root.cardRequest) root.cardAnchor = root.cardRequest
    readonly property string cardKind: String(root.cardAnchor?.kind ?? "")
    readonly property string cardSource: String(root.cardAnchor?.source ?? "")
    readonly property bool cardOpen: root.cardRequest !== null && root.cardKind.length > 0
    readonly property bool cardPresent: root.cardOpen || card.progress > 0
    readonly property bool cardKept: root.cardKind === "media"
        && (Config.options?.iris?.player?.cardPinned ?? false)
    readonly property bool cardArmed: root.cardOpen && card.armed && !root.cardKept
    function closeCard(): void { IrisState.bubbleCard = null }

    readonly property bool mediaKept: (Config.options?.iris?.player?.cardPinned ?? false)
        && MprisController.activePlayer !== null
        && root.answersBubbles
    function syncKeptCard(): void {
        const index = root.allSlots.findIndex((slot, i) => root.rects[i] !== null && root.kindOf(slot) === "media")
        if (root.mediaKept) {
            if (index >= 0 && IrisState.bubbleCard?.kind !== "media")
                root.toggleCard(root.allSlots[index], "media", root.rects[index])
        } else if (IrisState.bubbleCard?.kind === "media") {
            IrisState.bubbleCard = null
        }
    }
    onMediaKeptChanged: Qt.callLater(root.syncKeptCard)

    readonly property real cardPad: IrisStyle.cardPad
    readonly property bool cardFloats: root.cardSource.startsWith("float-")
    readonly property string islandEdge: IrisFrame.islandEdge
    readonly property bool barBottom: root.islandEdge === "bottom"
    readonly property bool islandSide: root.islandEdge === "left" || root.islandEdge === "right"
    readonly property real cardAnchorCX: (root.cardAnchor?.x ?? 0) + (root.cardAnchor?.width ?? 0) / 2
    readonly property real cardAnchorCY: (root.cardAnchor?.y ?? 0) + (root.cardAnchor?.height ?? 0) / 2
    function clampX(x: real): real {
        return Math.max(root.edgeClear("left"), Math.min(root.width - card.width - root.edgeClear("right"), x))
    }
    readonly property bool cardHangs: root.cardSource === "island-chassis"
    readonly property bool cardFromIslandPiece: root.cardSource.startsWith("island-piece-")
    readonly property real cardBandTop: root.cardAnchor?.bandY ?? root.cardAnchor?.y ?? 0
    readonly property real cardBandHeight: root.cardAnchor?.bandHeight ?? root.cardAnchor?.height ?? 0
    readonly property real cardEdge: Math.round(8 * root.d) + IrisFrame.band
    // How far a card stands off the piece it grew from. 0 keeps them welded.
    readonly property real cardGap: IrisStyle.cardGap
    // A card hung from the Island either melts into it (sunk by the weld) or stands off by the air every other body keeps
    // (`cardPlacement`): sunk without melting, the two met along a straight seam, two parts fitted together.
    readonly property real cardHangOffset: IrisStyle.cardJoins ? -IrisStyle.weld : Math.max(IrisFrame.bodyAir, root.cardGap)
    readonly property bool cardFromSatellite: root.cardSource.startsWith("island-") && !root.cardHangs && !root.cardFromIslandPiece
    readonly property var cardOrigin: {
        const a = root.cardAnchor
        if (a && root.cardFromIslandPiece && a.bandY !== undefined)
            return Object.assign({}, a, { obstacle: root.islandSide
                ? { x: a.bandX ?? a.x, y: a.y, width: a.bandWidth ?? a.width, height: a.height }
                : { x: a.x, y: a.bandY, width: a.width, height: a.bandHeight } })
        const g = root.island
        if (a && root.cardFromSatellite && g && g.width > 0) {
            const x = Math.min(a.x, g.x)
            const y = Math.min(a.y, g.y)
            return Object.assign({}, a, { obstacle: { x: x, y: y,
                width: Math.max(a.x + a.width, g.x + g.width) - x, height: Math.max(a.y + a.height, g.y + g.height) - y } })
        }
        if (a && root.cardNest) return Object.assign({}, a, { obstacle: root.cardNest.rect })
        return a
    }
    readonly property var cardBesides: root.cardAnchor ? IrisFrame.besides(root.screenName, root.cardOrigin, false) : []
    readonly property var cardRest: root.cardPresent && card.width > 1 && card.height > 1
        ? ({ x: card.x, y: card.y, width: card.width, height: card.height }) : null
    onCardRestChanged: IrisFrame.publishOpen("card:" + root.screenName, root.screenName, root.cardRest)
    readonly property real cardBaseRadius: IrisStyle.surfaceRadius("cards", IrisStyle.radiusSheet)
    readonly property var cardNest: {
        const slot = root.cardFloats ? root.cardSource.slice(6) : ""
        if (slot.length === 0) return null
        const plate = root.plateFor(slot)
        const stands = root.surfaceOf(slot)
        return stands ? { rect: stands, side: plate ? (plate.side ?? IrisFrame.edgeOf(plate.zone)) : IrisFrame.edgeOf(root.placeName(slot)) } : null
    }
    readonly property var cardCorners: root.cardPlacement && !IrisStyle.cardJoins
        ? IrisFrame.nestRadius({ x: root.cardPlacement.x, y: root.cardPlacement.y, width: card.width, height: card.height },
            root.cardBaseRadius, root.cardNest?.rect ?? null, root.edgeFuseOn(root.cardNest?.side ?? ""), root.width, root.height, root.cardBesides)
        : null
    readonly property var cardPlacement: root.cardAnchor && !root.cardHangs
        ? IrisFrame.place(root.cardOrigin, card.width, card.height, root.width, root.height, root.cardBaseRadius,
            root.cardBesides, !root.cardFromSatellite && IrisStyle.cardJoins
                ? -IrisStyle.weld : Math.max(IrisFrame.bodyAir, IrisStyle.cardGap), root.screenName) : null
    readonly property string cardOriginId: {
        if (root.cardHangs || root.cardFromIslandPiece) return "island"
        if (root.cardSource.startsWith("island-")) return "satellite:" + root.cardSource.slice(7)
        if (root.cardSource.startsWith("dock-")) return "dock"
        const slot = root.cardFloats ? root.cardSource.slice(6) : ""
        if (slot.length === 0) return ""
        return root.plateFor(slot) ? "plate:" + root.plateKey(slot) : "piece:" + slot
    }
    function edgeClear(edge: string): real { return Math.round(8 * root.d) + IrisFrame.safeInset(edge, root.screenName) }

    MouseArea {
        anchors.fill: parent
        enabled: root.cardArmed
        onClicked: root.closeCard()
    }
    // Escape, from the chassis's one Shortcut.
    function escapeKey(): bool {
        if (!root.cardOpen) return false
        root.closeCard()
        return true
    }


    IrisMorphSurface {
        id: card
        open: root.cardOpen
        motionSurface: "cards"
        settles: true
        color: IrisStyle.bodySurface
        fieldBacked: true
        contentReady: cardContent.contentHeight > 0
        radius: root.cardBaseRadius
        corners: root.cardCorners
        origin: root.cardAnchor
        light: IrisStyle.surfaceLight("cards", cardContent.light)
        lightFrom: !root.cardAnchor ? "top"
            : root.cardHangs ? root.islandEdge
            : root.cardPlacement?.sideways ? (root.cardPlacement.towardsLeft ? "right" : "left")
            : root.cardPlacement?.towardsUp ? "bottom" : "top"
        width: Math.min(root.width - 16, IrisStyle.surfaceWidth("cards", Math.round(360 * root.d)))
        height: Math.round(Math.min(root.height * 0.72, cardContent.contentHeight + (cardContent.bleeds ? 0 : root.cardPad * 2)))
        x: !root.cardAnchor ? (root.width - width) / 2
            : root.cardHangs && root.islandSide ? (root.islandEdge === "left"
                ? (root.cardAnchor?.bandX ?? 0) + (root.cardAnchor?.bandWidth ?? 0) + root.cardHangOffset
                : (root.cardAnchor?.bandX ?? root.width) - width - root.cardHangOffset)
            : root.cardHangs ? root.clampX(root.cardAnchorCX - width / 2)
            : root.cardPlacement?.x ?? 0
        y: !root.cardAnchor ? root.cardEdge
            : !root.cardHangs ? root.cardPlacement?.y ?? 0
            : root.islandSide ? Math.max(root.edgeClear("top"), Math.min(root.height - height - root.edgeClear("bottom"), root.cardAnchorCY - height / 2))
            : root.barBottom ? Math.max(root.edgeClear("top"), root.cardBandTop - height - root.cardHangOffset)
            : Math.min(root.height - height - root.edgeClear("bottom"), root.cardBandTop + root.cardBandHeight + root.cardHangOffset)
        Behavior on height {
            enabled: card.settled
            NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.morphCurve }
        }

        MouseArea { anchors.fill: parent }

        // A handle on the edge the card grew from: the one thing on a card that says
        // it can be put away. Hidden while the resize grip owns that edge.
        Rectangle {
            id: cardGrabber
            z: 25
            readonly property bool sideways: root.cardPlacement?.sideways ?? root.islandSide
            visible: IrisStyle.cardGrabber && !IrisState.edit && card.progress > 0.6
            opacity: grabberHover.containsMouse ? 1 : 0.55
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
            width: cardGrabber.sideways ? Math.max(2, Math.round(3 * root.d)) : Math.round(34 * root.d)
            height: cardGrabber.sideways ? Math.round(34 * root.d) : Math.max(2, Math.round(3 * root.d))
            radius: Math.min(width, height) / 2
            color: IrisStyle.textTertiary
            x: cardGrabber.sideways
                ? (root.cardAnchorCX > card.x + card.width / 2 ? card.width - width - Math.round(7 * root.d) : Math.round(7 * root.d))
                : Math.round((card.width - width) / 2)
            y: cardGrabber.sideways
                ? Math.round((card.height - height) / 2)
                : (root.barBottom ? card.height - height - Math.round(7 * root.d) : Math.round(7 * root.d))
            MouseArea {
                id: grabberHover
                anchors.fill: parent
                anchors.margins: -Math.round(8 * root.d)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: IrisState.bubbleCard = null
            }
        }

        Item {
            id: cardResize
            z: 30
            visible: IrisState.edit && root.cardOpen
            readonly property bool fromLeft: card.x + card.width / 2 > root.width / 2
            width: Math.round(14 * root.d)
            height: Math.round(48 * root.d)
            x: cardResize.fromLeft ? 0 : parent.width - width
            y: Math.round((parent.height - height) / 2)
            Rectangle {
                anchors.centerIn: parent
                width: Math.max(2, Math.round(3 * root.d))
                height: Math.round(26 * root.d)
                radius: IrisStyle.capsule(width)
                color: cardResizeHover.hovered || cardResizeDrag.active ? IrisStyle.accent : IrisStyle.textTertiary
            }
            HoverHandler { id: cardResizeHover; cursorShape: Qt.SizeHorCursor }
            DragHandler {
                id: cardResizeDrag
                target: null
                yAxis.enabled: false
                property real startWidth: 360
                property IrisConfigDrag write: IrisConfigDrag { path: "iris.appearance.surfaces.cards.width" }
                onActiveChanged: {
                    if (!active) { cardResizeDrag.write.flush(); return }
                    const configured = Number(Config.options?.iris?.appearance?.surfaces?.cards?.width ?? 0)
                    cardResizeDrag.startWidth = configured > 0 ? configured : card.width / Math.max(0.01, root.d)
                }
                onTranslationChanged: {
                    if (!active) return
                    const direction = cardResize.fromLeft ? -1 : 1
                    const raw = cardResizeDrag.startWidth + direction * translation.x / Math.max(0.01, root.d)
                    const width = Math.round(Math.max(280, Math.min(560, raw)) / 10) * 10
                    cardResizeDrag.write.push(width)
                }
            }
        }

        ClippingRectangle {
            anchors.fill: parent
            radius: card.radius
            topLeftRadius: card.bodyRect.corners.tl
            topRightRadius: card.bodyRect.corners.tr
            bottomLeftRadius: card.bodyRect.corners.bl
            bottomRightRadius: card.bodyRect.corners.br
            color: "transparent"

            // Album: the picture opens the card, out of focus, and thins into whatever the body is made of.
            Loader {
                width: parent.width
                height: Math.min(parent.height, Math.round(180 * root.d))
                active: root.cardPresent && IrisDesign.wears("cards") && !["media", "visualizer"].includes(root.cardKind)
                sourceComponent: IrisMelt {
                    art: IrisTone.wallpaper
                    open: true
                    grain: 0.25
                    from: 0
                    to: 1
                    least: Math.round(40 * root.d)
                    wash: IrisTone.light ? 0.7 : 0.64 // iris-literal: the page over its picture
                }
            }

            Flickable {
                IrisScrollFeel {}
                id: cardScroller
                readonly property bool moreAbove: cardScroller.contentY > 1
                readonly property bool moreBelow: cardScroller.contentY + cardScroller.height < cardScroller.contentHeight - 1
                anchors.fill: parent
                anchors.margins: cardContent.bleeds ? 0 : root.cardPad
                contentWidth: width
                contentHeight: cardContent.contentHeight
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: IrisScrollBar { showWhileActive: true; active: cardScroller.moving || hovered || pressed }
                interactive: cardScroller.contentHeight > cardScroller.height + 1
                clip: !cardContent.bleeds

                IrisCardContent {
                    id: cardContent
                    width: cardScroller.width
                    onKindChanged: cardScroller.contentY = 0
                    bodyRadius: card.radius
                    bodyInset: root.cardPad
                    kind: root.cardKind
                    screenName: root.screenName
                    contentActive: root.cardPresent
                    onNavigate: root.closeCard()
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: Math.round(22 * root.d)
                opacity: cardContent.bleeds && cardScroller.moreAbove ? 1 : 0
                visible: opacity > 0
                gradient: Gradient {
                    GradientStop { position: 0; color: IrisStyle.bodyScrim }
                    GradientStop { position: 1; color: ColorUtils.applyAlpha(IrisStyle.bodyScrim, 0) }
                }
                Behavior on opacity { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
            }
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: Math.round(34 * root.d)
                opacity: cardContent.bleeds && cardScroller.moreBelow ? 1 : 0
                visible: opacity > 0
                gradient: Gradient {
                    GradientStop { position: 0; color: ColorUtils.applyAlpha(IrisStyle.bodyScrim, 0) }
                    GradientStop { position: 1; color: IrisStyle.bodyScrim }
                }
                Behavior on opacity { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
            }
        }

    }
}
