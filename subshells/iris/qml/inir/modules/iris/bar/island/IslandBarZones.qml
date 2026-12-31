pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.pieces
import inir.modules.iris.state
import inir.modules.iris.dock
import inir.modules.iris.edit
import inir.modules.iris.settings

Item {
    id: zones

    required property Item island
    property bool vertical: false
    property real thickness: 42
    property real heartLength: 0
    // Room the heart asks for past its own length while a page grows out of a capsule: its sides step clear of it.
    property real parting: 0
    // The band the zones sit in across the bar: all of it, or a menu bar's strip.
    property real laneTop: 0
    property real lane: zones.height
    property var start: []
    property var centerLeft: []
    property var center: []
    property var centerRight: []
    property var end: []
    property var absorbed: []
    property string screenName: ""
    property string clockStyle: "dateTime"
    property real clockScale: 1
    property color clockAccent: IrisStyle.secondaryAccent
    // A clear menu bar leaves its items on the wallpaper: each group reads what is under it (Lume) and takes
    // dark ink over a light one, as macOS does.
    property bool clear: false
    // Shelf (the full layout across an edge): its start and end sit on soft plates of their own, workspaces are numbered
    // slots, the focused app reads by name; the Island rises between them.
    property bool shelf: false
    // A capsule: the shelf no longer than what it carries, up to `reach`.
    property bool hug: false
    property real reach: zones.length
    // How long the capsule is with the heart at `heart`: what each side carries, and a step between them.
    function hugAlong(heart: real): real {
        // The unstretched lengths: the runs below are cut from the length this gives.
        const middle = centerGroup.natural - zones.heartLength - zones.parting + heart
        return middle + [[startGroup, midStartGroup], [endGroup, midEndGroup]].reduce((sum, [edge, inner]) => {
            const side = [Math.max(edge.natural, zones.arranging ? zones.faceBox : 0), inner.natural].filter(size => size > 1)
            return sum + (side.length ? zones.endInset + side.reduce((all, size) => all + size + 2 * zones.gap, 0) : zones.bareInset)
        }, 0)
    }
    // A menu bar names its app and numbers its workspaces the same way, without plates: its strip is too thin to hold them.
    property bool menuBar: false
    // What a Shelf's pieces rest on (Settings › Island › Bar): one plate per zone, one per piece, or the shelf itself.
    property string plating: "zones"
    // Each piece on a plate in its group's tone of the accent: a Shelf's, or a pod's.
    property bool tonal: false
    readonly property bool plates: zones.shelf && !zones.clear && zones.plating === "zones"
    readonly property bool seats: !zones.clear && (zones.tonal || zones.shelf && zones.plating === "pieces")
    readonly property real platePad: Math.round(3 * zones.d)
    readonly property real plateAcross: zones.seats
        ? Math.min(zones.pieceSize - 2 * Math.round(zones.d), zones.faceBox + 2 * zones.platePad)
        : Math.max(0, zones.pieceSize - 2 * Math.round(5 * zones.d))
    readonly property real seatAcross: zones.plates ? Math.min(zones.faceBox, zones.plateAcross - 2 * zones.platePad) : zones.faceBox
    readonly property real seatInset: Math.round((zones.pieceSize - zones.seatAcross) / 2)
    function seatRadius(w: real, h: real, inline: bool): real {
        const side = Math.min(w, h)
        return inline ? side / 2 : Math.min(side / 2, IrisStyle.pieceRadius(side))
    }
    readonly property bool named: (zones.shelf || zones.menuBar) && !zones.vertical
    property bool bottomEdge: false
    // How far the lane's centre moves toward the screen edge, so it sits in the middle of the body the eye sees.
    property real lift: 0
    // The ink of what rests on the wallpaper itself: dark over a light one, light over a dark one, whatever the scheme.
    function inkOn(light: bool): color { return light ? IrisStyle.inkOnLight : zones.clear ? IrisStyle.inkOnDark : IrisStyle.text }
    function inkMutedOn(light: bool): color {
        return light ? IrisStyle.inkOnLightMuted : zones.clear ? ColorUtils.applyAlpha(IrisStyle.inkOnDark, 0.76) : IrisStyle.textSecondary // iris-literal: a muted ink straight on the picture
    }
    function inkFaintOn(light: bool): color {
        return light ? IrisStyle.inkOnLightFaint : zones.clear ? ColorUtils.applyAlpha(IrisStyle.inkOnDark, 0.56) : IrisStyle.textTertiary // iris-literal: a faint ink straight on the picture
    }
    readonly property real liftY: zones.bottomEdge ? zones.lift : -zones.lift

    readonly property real d: IrisStyle.density
    // The rail changes depth, but the controls keep the full bar's touch and glyph scale.
    readonly property bool strip: zones.lane < zones.height - 0.5
    readonly property real pieceSize: Math.round(zones.thickness)
    readonly property real faceBox: Math.min(zones.pieceSize, Math.round(32 * zones.d))
    readonly property real endInset: Math.round(10 * zones.d)
    readonly property real gap: Math.round(6 * zones.d)
    // Where the centre starts at an end with nothing beside it: the Island's own seat keeps the air a zone's plate keeps.
    readonly property real bareInset: zones.plates ? Math.round((zones.pieceSize - zones.plateAcross) / 2) : zones.endInset
    // What the pointer reaches past a cell: half the step to the next, so there is no dead strip between two pieces.
    readonly property real reachOut: zones.gap / 2
    readonly property real length: zones.vertical ? zones.height : zones.width
    // The tray remains one usable piece when its individual apps would squeeze the live heart.
    readonly property bool trayApps: String(Config.options?.iris?.tray?.face ?? "apps") === "apps"
        && zones.reach >= 1100 * zones.d

    function taken(kind: string): bool {
        if (zones.absorbed.includes(kind)) return false
        return IrisPieces.floats(Config.options?.iris?.bubbles, kind)
    }
    function usable(kind: string): bool {
        if (kind === "|" || IrisPieces.barOwn.some(piece => piece.id === kind)) return true
        if (kind === "workspaces") return (CompositorService.isNiri || CompositorService.jayWorkspaceReady) && !zones.taken(kind)
        return IrisPieces.extraIds.includes(kind) && IrisPieces.available(kind) && !zones.taken(kind)
    }
    readonly property var liveEntries: {
        const seen = []
        const out = [zones.start, zones.centerLeft, zones.center, zones.centerRight, zones.end].map(list => Array.from(list ?? []).filter(kind => {
            const id = String(kind)
            if (id === "|") return true
            // The Island's own face already tells the time.
            if (id === "time" && !zones.arranging && zones.island.faceRests) return false
            if (seen.includes(id) || !zones.arranging && !zones.usable(IrisPieces.barKind(id))) return false
            seen.push(id)
            return true
        }).filter((kind, i, list) => kind !== "|" || (i > 0 && i < list.length - 1 && list[i - 1] !== "|")))
        if (!seen.includes("island")) out[2].unshift("island")
        return out
    }
    property var heldEntries: null
    readonly property var entries: zones.heldEntries ?? zones.liveEntries
    readonly property bool hasTime: zones.entries.some(list => list.includes("time"))

    property Item heartItem: null
    readonly property Item heartGroup: zones.heartItem?.parent ?? null
    readonly property real heartAlong: zones.heartItem && zones.heartGroup
        ? (zones.vertical ? zones.heartGroup.y + zones.heartItem.y : zones.heartGroup.x + zones.heartItem.x) + zones.parting / 2 : 0

    property var registry: ({})
    // Customize: a piece of the bar's own is carried along it to another place, or off it to take it away.
    property bool arranging: false
    property string hoveredKind: ""
    property int hoveredZone: -1
    property string placedKind: ""
    readonly property int feedbackZone: zones.lifted.length || zones.externalDrag
        ? (zones.landing?.zone ?? -1) : zones.hoveredZone
    Timer {
        id: placedFeedback
        interval: 420
        onTriggered: zones.placedKind = ""
    }
    property string pressedKind: ""
    property string lifted: ""
    property Item liftedItem: null
    property point pointer: Qt.point(0, 0)
    property point grab: Qt.point(0, 0)
    property point pressAt: Qt.point(0, 0)
    property bool spent: false
    readonly property var order: [].concat(...zones.entries).filter(id => id !== "|")
    readonly property string selectedKind: IrisState.editSelection.startsWith("bar:") ? IrisState.editSelection.slice(4) : ""
    readonly property var externalDrag: {
        const drag = IrisState.bubbleDrag
        return zones.arranging && drag?.screen === zones.screenName && !drag.barOrigin && String(drag.slot ?? "").startsWith("extra-") ? drag : null
    }
    readonly property var landing: zones.lifted.length ? zones.landAt(zones.pointer, zones.lifted)
        : zones.externalDrag ? zones.landAt(zones.mapFromItem(zones.QsWindow.window?.contentItem, zones.externalDrag.x, zones.externalDrag.y), zones.externalDrag.kind) : null
    readonly property bool outside: zones.lifted.length > 0 && zones.landing?.zone === -1
    readonly property bool externalCarry: zones.outside && (zones.lifted === "island"
        || IrisPieces.extraIds.includes(zones.lifted) && !IrisPieces.repeatable(zones.lifted))
    readonly property real availableAlong: Math.max(1, zones.reach - 2 * zones.endInset - zones.heartLength - zones.gap * (zones.order.length + 5))
    readonly property real compactAlong: Math.max(1, Math.floor(zones.availableAlong / Math.max(1, zones.order.length - 1)))
    readonly property bool crowded: zones.arranging && zones.order.reduce((sum, id) => {
        if (id === "island") return sum
        const item = zones.registry[id]
        return sum + Math.max(zones.faceBox, item?.naturalAlong ?? zones.faceBox)
    }, 0) > zones.availableAlong
    onArrangingChanged: if (!zones.arranging) zones.cancel()
    function carriable(kind: string): bool { return zones.arranging && kind !== "|" && zones.order.includes(kind) }
    function hit(p: point): string {
        for (const kind of zones.order) {
            const item = zones.itemFor(kind)
            if (!item || !zones.carriable(kind)) continue
            const at = item.mapFromItem(zones, p.x, p.y)
            if (at.x >= 0 && at.y >= 0 && at.x < item.width && at.y < item.height) return kind
        }
        return ""
    }
    function hoverAt(p: point): void {
        const across = zones.vertical ? p.x : p.y
        const along = zones.vertical ? p.y : p.x
        if (along < 0 || along >= zones.length || across < 0 || across >= (zones.vertical ? zones.width : zones.height)) {
            zones.hoveredKind = ""
            zones.hoveredZone = -1
            return
        }
        zones.hoveredKind = zones.hit(p)
        zones.hoveredZone = zones.landAt(p, "").zone
    }
    function landAt(p: point, kind: string): var {
        const along = zones.vertical ? p.y : p.x
        const across = zones.vertical ? p.x : p.y
        const span = zones.vertical ? zones.width : zones.height
        const reach = Math.round(zones.pieceSize * 0.65)
        if (along < -reach || along > zones.length + reach || across < -reach || across > span + reach)
            return { zone: -1, before: "", mark: 0 }
        const ends = zones.groups.map(group => zones.vertical ? [group.y, group.y + group.height] : [group.x, group.x + group.width])
        let zone = 0
        while (zone < ends.length - 1 && along > (ends[zone][1] + ends[zone + 1][0]) / 2) zone++
        let before = ""
        let mark = (ends[zone][0] + ends[zone][1]) / 2
        for (const id of zones.entries[zone]) {
            const item = id === "|" || id === kind ? null : zones.itemFor(id)
            if (!item) continue
            const at = item.mapToItem(zones, 0, 0)
            const from = zones.vertical ? at.y : at.x
            const size = zones.vertical ? item.height : item.width
            if (along < from + size / 2) { before = id; mark = from - zones.gap / 2; break }
            mark = from + size + zones.gap / 2
        }
        return { zone: zone, before: before, mark: Math.max(1, Math.min(zones.length - 1, mark)) }
    }
    function select(kind: string): void {
        if (kind.length === 0) { IrisState.editTarget = "island"; return }
        IrisState.editSelection = IrisState.editSelection === "bar:" + kind ? "" : "bar:" + kind
    }
    function move(kind: string, zone: int, before: string): void {
        const previous = JSON.stringify(IrisOptions.barZonesFor(zones.screenName))
        IrisOptions.moveBarPiece(kind, zone, before, zones.screenName)
        if (zone >= 0 && previous !== JSON.stringify(IrisOptions.barZonesFor(zones.screenName))) {
            zones.placedKind = kind
            placedFeedback.restart()
        }
        if (zone < 0 && zones.selectedKind === kind) IrisState.editSelection = ""
    }
    function publishExternal(released: bool): void {
        const p = zones.mapToItem(zones.QsWindow.window?.contentItem, zones.pointer.x, zones.pointer.y)
        IrisState.bubbleDrag = { slot: zones.lifted === "island" ? "island" : "extra-" + zones.lifted,
            kind: zones.lifted, screen: zones.screenName, x: p.x, y: p.y, size: zones.pieceSize,
            width: Math.max(zones.pieceSize, Math.min(180 * zones.d, zones.liftedItem?.width ?? 0)), barOrigin: true, released: released }
    }
    function preview(p: point): void {
        zones.pointer = p
        if (zones.externalCarry) zones.publishExternal(false)
        else if (IrisState.bubbleDrag?.barOrigin && IrisState.bubbleDrag.screen === zones.screenName) IrisState.bubbleDrag = null
    }
    function clearGesture(): void {
        zones.pressedKind = ""
        zones.lifted = ""
        zones.liftedItem = null
        zones.heldEntries = null
        zones.hoveredKind = ""
        zones.hoveredZone = -1
    }
    function cancel(): void {
        if (IrisState.bubbleDrag?.barOrigin && IrisState.bubbleDrag.screen === zones.screenName) IrisState.bubbleDrag = null
        zones.clearGesture()
        placedFeedback.stop()
        zones.placedKind = ""
        zones.spent = true
    }
    property var pendingMove: null
    Timer {
        id: finishMove
        interval: 0
        onTriggered: {
            const move = zones.pendingMove
            zones.pendingMove = null
            if (zones.arranging && move) zones.move(move.kind, move.zone, move.before)
        }
    }
    function queueMove(kind: string, zone: int, before: string): void {
        zones.pendingMove = { kind: kind, zone: zone, before: before }
        finishMove.restart()
    }
    function drop(p: point): void {
        zones.preview(p)
        const kind = zones.lifted
        const target = zones.landing
        if (zones.externalCarry) zones.publishExternal(true)
        else if (target) zones.queueMove(kind, target.zone, target.before)
        zones.clearGesture()
    }
    function keyboardMove(delta: int, across: bool): void {
        const kind = zones.selectedKind
        if (!zones.carriable(kind)) return
        const lists = IrisOptions.barZonesFor(zones.screenName)
        const zone = lists.findIndex(list => list.includes(kind))
        if (zone < 0) return
        if (across) {
            const to = zone + delta
            if (to >= 0 && to < lists.length) zones.queueMove(kind, to, "")
        } else {
            const index = lists[zone].indexOf(kind)
            if (index + delta >= 0 && index + delta < lists[zone].length)
                zones.queueMove(kind, zone, lists[zone][index + (delta < 0 ? -1 : 2)] ?? "")
        }
    }
    function itemFor(kind: string): var {
        const item = zones.registry[kind] ?? null
        return item && item.visible ? item : null
    }

    function alongOf(group: Item): real { return zones.vertical ? group.height : group.width }
    readonly property var groups: [startGroup, midStartGroup, centerGroup, midEndGroup, endGroup]
    // Across a whole edge both ends keep one inset, so the Island stays on the screen's centre; a capsule closes on it.
    function insetOf(edge: Item, inner: Item): real {
        return !zones.hug || edge.natural > 1 || inner.natural > 1 || edge.springs + inner.springs > 0 ? zones.endInset : zones.bareInset
    }
    readonly property real leadInset: zones.insetOf(startGroup, midStartGroup)
    readonly property var runs: BarGeometry.arrange(zones.length - zones.leadInset - zones.insetOf(endGroup, midEndGroup),
        zones.groups.map(group => group.natural), zones.groups.map(group => group.springs), 2 * zones.gap)
    readonly property rect midStartArea: Qt.rect(midStartGroup.x, midStartGroup.y, midStartGroup.width, midStartGroup.height)
    readonly property rect midEndArea: Qt.rect(midEndGroup.x, midEndGroup.y, midEndGroup.width, midEndGroup.height)
    readonly property rect startArea: Qt.rect(startGroup.x, startGroup.y, startGroup.width, startGroup.height)
    readonly property rect endArea: Qt.rect(endGroup.x, endGroup.y, endGroup.width, endGroup.height)

    component Group: Grid {
        id: group
        required property int slotIndex
        readonly property var kinds: zones.entries[slotIndex]
        readonly property int springs: group.kinds.filter(id => IrisPieces.barKind(id) === "spacer").length
        // itemAt() is a call, not a property: this brings the measure back when a face is there to be read.
        property int built: 0
        // Measure the unexpanded faces. Measuring the Grid after stretching would feed back into the springs.
        readonly property real natural: {
            void group.built
            let length = 0
            for (let i = 0; i < faces.count; i++) {
                const entry = faces.itemAt(i)
                const size = entry?.compactEdit ? entry.compactSize : (entry?.naturalAlong ?? 0)
                if (size > 0) length += size + (length ? zones.gap : 0)
            }
            return length
        }
        readonly property var placement: zones.runs[group.slotIndex]
        readonly property real origin: zones.leadInset + group.placement.pos
        width: zones.vertical ? implicitWidth : group.placement.size
        height: zones.vertical ? group.placement.size : implicitHeight
        clip: group.placement.size < Math.floor(group.natural)
        property bool light: false
        readonly property var backdrop: {
            void (zones.x + zones.y + group.x + group.y + group.width + (zones.parent?.x ?? 0) + (zones.parent?.y ?? 0))
            if (!zones.clear || zones.vertical || group.width < 1) return null
            const at = group.mapToItem(zones.QsWindow.window?.contentItem, 0, 0)
            return Lume.read(zones.screenName, at.x, zones.bottomEdge ? at.y + group.height - zones.lane : at.y, group.width, zones.lane)
        }
        onBackdropChanged: group.light = group.backdrop ? Lume.lightAfter(group.backdrop.luminance, group.light, 0.30, 0.21) : false
        columns: zones.vertical ? 1 : Math.max(1, kinds.length)
        flow: zones.vertical ? Grid.TopToBottom : Grid.LeftToRight
        spacing: zones.gap
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter
        x: zones.vertical ? Math.round((zones.width - width) / 2) : group.origin
        y: zones.vertical ? group.origin : Math.round(zones.laneTop + (zones.lane - height) / 2 + zones.liftY)
        Repeater {
            id: faces
            onItemAdded: group.built++
            onItemRemoved: group.built++
            model: ScriptModel { values: group.kinds }
            delegate: Loader {
                id: entry
                required property string modelData
                readonly property string kind: IrisPieces.barKind(entry.modelData)
                readonly property real stretch: entry.kind === "spacer" ? Math.floor(group.placement.extra / Math.max(1, group.springs)) : 0
                readonly property bool seated: entry.kind !== "spacer" && entry.kind !== "divider" && entry.modelData !== "|" && entry.modelData !== "island"
                readonly property real naturalAlong: zones.vertical ? (item?.implicitHeight ?? 0) : (item?.implicitWidth ?? 0)
                readonly property bool missing: zones.arranging && entry.modelData !== "island" && entry.modelData !== "|"
                    && (!zones.usable(entry.kind) || entry.naturalAlong < 1)
                readonly property bool compactEdit: zones.arranging && entry.modelData !== "island" && entry.modelData !== "|"
                    && (entry.missing || zones.crowded && entry.naturalAlong > zones.compactAlong)
                readonly property real compactSize: Math.max(1, Math.min(zones.faceBox, zones.crowded ? zones.compactAlong : zones.faceBox))
                width: zones.vertical ? entry.compactEdit ? zones.pieceSize : (item?.implicitWidth ?? 0)
                    : entry.compactEdit ? entry.compactSize : entry.stretch + (item?.implicitWidth ?? 0)
                height: zones.vertical ? entry.compactEdit ? entry.compactSize : entry.stretch + (item?.implicitHeight ?? 0)
                    : entry.compactEdit ? zones.pieceSize : (item?.implicitHeight ?? 0)
                visible: entry.compactEdit || ((item?.implicitWidth ?? 0) > 0.5 && (item?.implicitHeight ?? 0) > 0.5)
                // The expanding page crosses interior zones. Keep their seats in the layout,
                // but leave their marks and hit targets out of the page's navigation strip.
                readonly property bool covered: {
                    if (!zones.island.grownPage || zones.arranging) return false
                    const page = zones.island.extensionArea
                    if (page.width < 1) return false
                    const left = group.x + entry.x + zones.x + zones.island.chassisItem.x
                    return left + entry.width > page.x && left < page.x + page.width
                }
                enabled: !entry.covered
                opacity: entry.covered ? 0 : zones.lifted === entry.modelData ? 0.32 : 1
                Binding { target: entry.item; property: "opacity"; when: entry.item !== null && entry.compactEdit; value: 0 }
                Binding { target: entry.item; property: "enabled"; when: entry.item !== null && zones.arranging; value: false }
                MaterialSymbol {
                    anchors.centerIn: parent
                    visible: entry.compactEdit
                    text: IrisPieces.listGlyph(entry.kind)
                    iconSize: Math.max(1, Math.min(IrisStyle.typeTitle, Math.min(entry.width, entry.height) - 4 * zones.d))
                    color: entry.missing ? IrisStyle.subtext : IrisStyle.text
                }
                Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
                Seat { entry: entry }
                sourceComponent: entry.modelData === "|" || entry.kind === "divider" || entry.kind === "spacer" ? breathEntry
                    : entry.modelData === "island" ? heartSlot
                    : entry.modelData === "workspaces" ? workspacesEntry
                    : entry.modelData === "window" ? windowEntry
                    : entry.modelData === "time" ? timeEntry
                    : entry.modelData === "traffic" ? trafficEntry
                    : entry.modelData === "dockApps" ? appsEntry
                    : ["leftPanel", "rightPanel"].includes(entry.modelData) ? panelEntry
                    : entry.modelData === "tray" && zones.trayApps ? trayEntry : pieceEntry
                Binding {
                    when: entry.item !== null && entry.item.light !== undefined
                    target: entry.item
                    property: "light"
                    value: group.light
                }
                Binding {
                    when: entry.item !== null && entry.item.backdrop !== undefined
                    target: entry.item
                    property: "backdrop"
                    value: group.backdrop
                }
                onLoaded: {
                    entry.item.kind = entry.kind
                    if (entry.modelData === "island") zones.heartItem = entry
                    const next = Object.assign({}, zones.registry)
                    next[entry.modelData] = entry
                    zones.registry = next
                }
                Component.onDestruction: {
                    if (zones.heartItem === entry) zones.heartItem = null
                    if (zones.registry[entry.modelData] === entry) {
                        const next = Object.assign({}, zones.registry)
                        delete next[entry.modelData]
                        zones.registry = next
                    }
                }
            }
        }
    }

    component GroupPlate: IrisPlate {
        id: plate
        required property Item group
        required property int zoneIndex
        property bool normalPlate: true
        readonly property bool aimed: zones.arranging && zones.feedbackZone === plate.zoneIndex
        readonly property bool receiving: plate.aimed && (zones.lifted.length > 0 || zones.externalDrag !== null)
        readonly property real lead: -(zones.seats ? zones.platePad : Math.round(4 * zones.d))
        readonly property real across: zones.plateAcross
        readonly property real groupAlong: zones.alongOf(plate.group)
        readonly property bool empty: plate.groupAlong <= 1
        readonly property real extent: plate.empty ? Math.round(94 * zones.d) : Math.max(0, plate.groupAlong - 2 * plate.lead)
        readonly property real origin: plate.empty
            ? Math.max(zones.endInset, Math.min(zones.length - zones.endInset - plate.extent, plate.group.origin - plate.extent / 2))
            : (zones.vertical ? plate.group.y : plate.group.x) + plate.lead
        opacity: plate.aimed || (plate.normalPlate && zones.plates && !plate.empty) ? 1 : 0
        visible: plate.opacity > 0
        x: zones.vertical ? Math.round((zones.width - plate.across) / 2) : Math.round(plate.origin)
        y: zones.vertical ? Math.round(plate.origin) : Math.round(zones.laneTop + (zones.lane - plate.across) / 2 + zones.liftY)
        width: zones.vertical ? plate.across : plate.extent
        height: zones.vertical ? plate.extent : plate.across
        radius: IrisStyle.capsule(Math.min(width, height))
        lit: plate.receiving
        color: plate.receiving ? IrisStyle.tintFillHover(IrisStyle.accent)
            : plate.aimed ? (plate.normalPlate && zones.plates && !plate.empty
                ? IrisStyle.fillHoverOf(zones.inkOn(plate.group.light))
                : IrisStyle.fillQuietOf(zones.inkOn(plate.group.light)))
            : IrisStyle.fillQuiet
        Behavior on opacity { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
        IrisText {
            anchors.centerIn: parent
            visible: plate.empty && plate.aimed
            rotation: zones.vertical ? 90 : 0
            text: Translation.tr((zones.vertical ? ["Top", "Upper centre", "Middle", "Lower centre", "Bottom"] : ["Left", "Centre left", "Centre", "Centre right", "Right"])[plate.zoneIndex])
            font.pixelSize: IrisStyle.typeMeta
            color: plate.receiving ? IrisStyle.accent : IrisStyle.subtext
        }
    }
    // A piece's own plate: in its group's tone of the accent, or the shelf's quiet fill. It runs the whole cell along
    // the bar, so seats keep one gap between them, and the piece lights the same shape on hover.
    component Seat: IrisPlate {
        id: seat
        required property Loader entry
        z: -1
        readonly property bool picked: zones.arranging && zones.selectedKind === seat.entry.modelData
        readonly property bool hovered: zones.arranging && zones.hoveredKind === seat.entry.modelData && zones.lifted.length === 0
        readonly property bool pressed: zones.arranging && zones.pressedKind === seat.entry.modelData
        readonly property bool placed: zones.arranging && zones.placedKind === seat.entry.modelData
        lit: seat.picked || seat.placed
        opacity: (zones.seats && seat.entry.seated || picked || hovered || pressed || placed) && seat.entry.modelData !== "|" ? 1 : 0
        visible: seat.opacity > 0
        x: zones.vertical ? zones.seatInset : 0
        y: zones.vertical ? 0 : zones.seatInset
        width: zones.vertical ? zones.seatAcross : seat.entry.width
        height: zones.vertical ? seat.entry.height : zones.seatAcross
        radius: zones.seatRadius(width, height, seat.entry.item?.inline ?? false)
        readonly property color ink: zones.inkOn(seat.entry.item?.light ?? false)
        color: seat.pressed ? IrisStyle.fillActiveOf(seat.ink) : seat.picked || seat.placed ? IrisStyle.tintFillHover(IrisStyle.accent)
            : seat.hovered ? IrisStyle.fillHoverOf(seat.ink)
            : zones.tonal ? IrisPieces.barTone(seat.entry.modelData) : IrisStyle.fillQuiet
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
    }
    MouseArea {
        id: arrangeInput
        anchors.fill: parent
        z: 8
        enabled: zones.arranging
        visible: enabled
        hoverEnabled: true
        preventStealing: true
        acceptedButtons: Qt.AllButtons
        activeFocusOnTab: enabled
        cursorShape: zones.lifted.length > 0 ? Qt.ClosedHandCursor : zones.hoveredKind.length > 0 ? Qt.OpenHandCursor : Qt.ArrowCursor
        onPressed: mouse => {
            if (mouse.button !== Qt.LeftButton) return
            zones.spent = false
            zones.pressAt = Qt.point(mouse.x, mouse.y)
            zones.hoverAt(zones.pressAt)
            zones.pressedKind = zones.hoveredKind
            zones.heldEntries = zones.entries
            arrangeInput.forceActiveFocus(Qt.MouseFocusReason)
        }
        onPositionChanged: mouse => {
            const at = Qt.point(mouse.x, mouse.y)
            if (!(mouse.buttons & Qt.LeftButton)) { zones.hoverAt(at); return }
            if (!zones.lifted.length) {
                if (zones.spent || !zones.pressedKind.length || Math.hypot(at.x - zones.pressAt.x, at.y - zones.pressAt.y) < Qt.styleHints.startDragDistance) return
                const item = zones.itemFor(zones.pressedKind)
                if (!item) { zones.cancel(); return }
                zones.spent = true
                zones.grab = item.mapFromItem(zones, zones.pressAt.x, zones.pressAt.y)
                zones.liftedItem = item
                zones.lifted = zones.pressedKind
                ghost.scheduleUpdate()
            }
            zones.preview(at)
        }
        onReleased: mouse => {
            if (mouse.button !== Qt.LeftButton) return
            if (zones.lifted.length) zones.drop(Qt.point(mouse.x, mouse.y))
            else {
                const kind = zones.pressedKind
                const clicked = !zones.spent && zones.hit(Qt.point(mouse.x, mouse.y)) === kind
                zones.clearGesture()
                if (clicked) zones.select(kind)
                zones.hoverAt(Qt.point(mouse.x, mouse.y))
            }
        }
        onCanceled: zones.cancel()
        onEntered: if (!pressed) zones.hoverAt(Qt.point(mouseX, mouseY))
        onExited: if (!pressed) { zones.hoveredKind = ""; zones.hoveredZone = -1 }
        onWheel: wheel => wheel.accepted = true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape && zones.lifted.length) { zones.cancel(); event.accepted = true; return }
            if ((event.modifiers & Qt.ControlModifier) !== 0 && (event.key === Qt.Key_Z || event.key === Qt.Key_Y)) {
                if (event.key === Qt.Key_Y || (event.modifiers & Qt.ShiftModifier) !== 0) IrisEditHistory.redo()
                else IrisEditHistory.undo()
                event.accepted = true
                return
            }
            const ctrl = (event.modifiers & Qt.AltModifier) !== 0
            const along = zones.vertical ? [Qt.Key_Up, Qt.Key_Down] : [Qt.Key_Left, Qt.Key_Right]
            const across = zones.vertical ? [Qt.Key_Left, Qt.Key_Right] : [Qt.Key_Up, Qt.Key_Down]
            if (ctrl && (along.includes(event.key) || across.includes(event.key))) {
                zones.keyboardMove((along.includes(event.key) ? along : across).indexOf(event.key) === 0 ? -1 : 1, across.includes(event.key))
                event.accepted = true
            } else if (along.includes(event.key)) {
                const index = zones.order.indexOf(zones.selectedKind)
                if (zones.order.length) IrisState.editSelection = "bar:" + zones.order[Math.max(0, Math.min(zones.order.length - 1, index + (along.indexOf(event.key) === 0 ? -1 : 1)))]
                event.accepted = true
            } else if (event.key === Qt.Key_Delete && zones.carriable(zones.selectedKind) && zones.selectedKind !== "island") {
                zones.queueMove(zones.selectedKind, -1, "")
                event.accepted = true
            }
        }
        Accessible.role: Accessible.Pane
        Accessible.name: Translation.tr("Arrange on the bar")
    }
    Loader {
        id: spectrum
        readonly property string mode: String(Config.options?.iris?.bar?.spectrum ?? "off")
        active: zones.shelf && !zones.clear && zones.visible && zones.island.playing && ["bars", "wave", "organic"].includes(mode)
            && !GameMode.visualizersSuppressed && IrisStyle.motionEnabled
        anchors.centerIn: parent
        width: zones.vertical ? zones.height : zones.width
        height: zones.lane
        rotation: zones.vertical ? 90 : 0
        sourceComponent: AudioVisualizerLayer {
            id: field
            readonly property real pitch: Math.max(zones.d * 5, zones.length / 320)
            active: true
            CavaProcess { id: samples; active: spectrum.active; sampleCount: Math.round(zones.length / field.pitch) }
            points: samples.points
            normalizationCeiling: samples.normalizationCeiling
            visualizerType: spectrum.mode
            spectrumColor: IrisStyle.visualizerTint(zones.island.artTint)
            spectrumColors: [spectrumColor]
            spectrumOpacity: 0.28
            organicOpacity: spectrumOpacity
            barsOrigin: "capsule"
            barMinHeight: 0
            barSpacing: field.pitch - zones.d * 3
            barRadius: zones.d * 1.5
            pixelsPerBar: field.pitch
            waveMode: "line"
            lineWidth: Math.max(1.5, 1.6 * zones.d)
            startTaper: zones.length * 0.12
            endTaper: zones.length * 0.12
            organicPresentationMode: 3
            organicScreenEdge: ["bottom", "left"].includes(zones.island.edge) ? 2 : 0
            organicStretchToHost: true
            organicOverscan: 1
            organicIdleMotion: 0
            startOpacity: spectrum.mode === "organic" ? 0 : 1
            endOpacity: startOpacity
        }
    }

    GroupPlate { group: startGroup; zoneIndex: 0 }
    GroupPlate { group: midStartGroup; zoneIndex: 1 }
    GroupPlate { group: centerGroup; zoneIndex: 2; normalPlate: false }
    GroupPlate { group: midEndGroup; zoneIndex: 3 }
    GroupPlate { group: endGroup; zoneIndex: 4 }

    Group { id: startGroup; slotIndex: 0 }
    Group { id: midStartGroup; slotIndex: 1 }
    Group { id: centerGroup; slotIndex: 2 }
    Group { id: midEndGroup; slotIndex: 3 }
    Group { id: endGroup; slotIndex: 4 }

    Rectangle {
        id: caret
        readonly property bool shown: zones.landing !== null && zones.landing.zone >= 0
        visible: caret.shown
        z: 5
        readonly property real thin: Math.max(2, Math.round(3 * zones.d))
        x: zones.vertical ? Math.round((zones.width - zones.faceBox) / 2) : Math.round((caret.shown ? zones.landing.mark : 0) - caret.thin / 2)
        y: zones.vertical ? Math.round((caret.shown ? zones.landing.mark : 0) - caret.thin / 2)
            : Math.round(zones.laneTop + (zones.lane - zones.faceBox) / 2 + zones.liftY)
        width: zones.vertical ? zones.faceBox : caret.thin
        height: zones.vertical ? caret.thin : zones.faceBox
        radius: caret.thin / 2
        color: IrisStyle.accent
    }
    IrisPlate {
        visible: ghost.visible
        z: 8
        x: ghost.x
        y: ghost.y
        width: ghost.width
        height: ghost.height
        radius: IrisStyle.capsule(Math.min(width, height))
        color: IrisStyle.bodySurface
        opacity: ghost.opacity
    }
    ShaderEffectSource {
        id: ghost
        visible: zones.liftedItem !== null && zones.lifted !== "island" && !zones.liftedItem.compactEdit && !zones.externalCarry
        z: 9
        sourceItem: ghost.visible ? zones.liftedItem?.item ?? null : null
        live: false
        hideSource: false
        width: zones.liftedItem?.width ?? 0
        height: zones.liftedItem?.height ?? 0
        x: zones.pointer.x - zones.grab.x
        y: zones.pointer.y - zones.grab.y
        opacity: zones.outside ? 0.45 : 1
    }
    IrisPlate {
        visible: zones.lifted.length > 0 && !zones.externalCarry && (zones.lifted === "island" || (zones.liftedItem?.compactEdit ?? false))
        z: 9
        width: Math.max(zones.faceBox, zones.liftedItem?.width ?? 0)
        height: Math.max(zones.faceBox, zones.liftedItem?.height ?? 0)
        x: zones.pointer.x - zones.grab.x
        y: zones.pointer.y - zones.grab.y
        radius: IrisStyle.capsule(Math.min(width, height))
        color: IrisStyle.bodySurface
        opacity: zones.outside ? 0.45 : 1
        MaterialSymbol {
            anchors.centerIn: parent
            visible: zones.lifted !== "island" || zones.vertical
            text: IrisPieces.listGlyph(zones.lifted)
            iconSize: IrisStyle.typeTitle
            color: IrisStyle.text
        }
        IrisText {
            anchors.centerIn: parent
            visible: zones.lifted === "island" && !zones.vertical
            text: Translation.tr("Island")
            font.pixelSize: IrisStyle.typeMeta
            color: IrisStyle.text
        }
    }

    // The plate a piece lights under the pointer, the same for every piece: its whole cell along the bar, its zone's seat
    // across it, so it never meets the zone's edge.
    component Platter: Rectangle {
        id: platter
        property bool lit: false
        property bool down: false
        anchors.fill: parent
        anchors.topMargin: zones.vertical ? 0 : zones.seatInset
        anchors.bottomMargin: zones.vertical ? 0 : zones.seatInset
        anchors.leftMargin: zones.vertical ? zones.seatInset : 0
        anchors.rightMargin: zones.vertical ? zones.seatInset : 0
        radius: zones.seatRadius(width, height, false)
        property bool light: false
        color: platter.down ? IrisStyle.fillActiveOf(zones.inkOn(platter.light)) : IrisStyle.fillHoverOf(zones.inkOn(platter.light))
        opacity: platter.lit || platter.down ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
        Behavior on color { ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
    }

    // Air between what the bar carries and the pieces it took in: grouped by space, never by a box.
    Component {
        id: breathEntry
        Item {
            property string kind: ""
            implicitWidth: zones.vertical ? zones.faceBox : zones.gap * 2
            implicitHeight: zones.vertical ? zones.gap * 2 : zones.faceBox
            Rectangle {
                anchors.centerIn: parent
                visible: parent.kind === "divider"
                width: zones.vertical ? zones.faceBox * 0.55 : 1
                height: zones.vertical ? 1 : zones.faceBox * 0.55
                color: IrisStyle.hairlineStrong
            }
        }
    }

    Component {
        id: heartSlot
        Item {
            property string kind: ""
            implicitWidth: zones.vertical ? zones.thickness : zones.heartLength + zones.parting
            implicitHeight: zones.vertical ? zones.heartLength + zones.parting : zones.thickness
            IrisText {
                anchors.centerIn: parent
                visible: zones.island.heartPlaceholder
                text: Translation.tr("Island")
                font.pixelSize: IrisStyle.typeMeta
                color: IrisStyle.subtext
                rotation: zones.vertical ? 90 : 0
            }
        }
    }

    Component {
        id: panelEntry
        Item {
            id: panel
            property string kind: ""
            property bool light: false
            readonly property bool open: panel.kind === "leftPanel"
                ? GlobalStates.sidebarLeftOpen && GlobalStates.sidebarLeftPresentationOutput === zones.screenName
                : GlobalStates.sidebarRightOpen && GlobalStates.sidebarRightPresentationOutput === zones.screenName
            implicitWidth: zones.pieceSize
            implicitHeight: zones.pieceSize
            Platter { lit: panelButton.buttonHovered; down: panelButton.down || panel.open; light: panel.light }
            IrisIconButton {
                id: panelButton
                anchors.fill: parent
                foreground: zones.inkOn(panel.light)
                tooltip: Accessible.name
                materialIcon: IrisPieces.chosenGlyph(panel.kind) === "distro" ? "distro" : IrisPieces.listGlyph(panel.kind)
                colBackgroundHover: "transparent"
                colRipple: "transparent"
                pressScaleEnabled: false
                Accessible.name: Translation.tr(IrisPieces.barLabel(panel.kind))
                onClicked: {
                    if (panel.kind === "leftPanel") GlobalStates.toggleSidebarLeft(zones.screenName)
                    else GlobalStates.toggleSidebarRight(zones.screenName)
                }
            }
        }
    }

    Component {
        id: trafficEntry
        Item {
            id: rates
            property string kind: ""
            property bool light: false
            implicitWidth: zones.vertical ? zones.pieceSize : column.implicitWidth + 2 * Math.round(10 * zones.d)
            implicitHeight: zones.vertical ? column.implicitHeight + 2 * Math.round(8 * zones.d) : zones.pieceSize
            NetworkTraffic { id: traffic; active: rates.visible }
            TextMetrics { id: widest; font: up.font; text: zones.vertical ? "↑ 999.9M" : "↑ 999.9 MB/s" }
            component Rate: IrisText {
                width: widest.width
                horizontalAlignment: Text.AlignRight
                color: zones.inkOn(rates.light)
                font.pixelSize: IrisStyle.typeFootnote
                font.features: ({ "tnum": 1 })
            }
            Column {
                id: column
                anchors.centerIn: parent
                Rate { id: up; text: "↑ " + traffic.formatRate(traffic.uploadBytesPerSecond, zones.vertical) }
                Rate { text: "↓ " + traffic.formatRate(traffic.downloadBytesPerSecond, zones.vertical) }
            }
        }
    }

    Component {
        id: appsEntry
        Item {
            id: apps
            property string kind: ""
            property bool light: false
            // Whole cells only: an app is on the bar or a turn of the wheel away, never cut in half.
            readonly property real pitch: zones.pieceSize + zones.gap
            readonly property int shown: Math.min(appRows.count, Math.max(1, Math.floor((zones.reach / 4 + zones.gap) / apps.pitch)))
            readonly property real run: apps.shown > 0 ? apps.shown * apps.pitch - zones.gap : 0
            property int first: 0
            readonly property int from: Math.max(0, Math.min(apps.first, appRows.count - apps.shown))
            property real scrolled: apps.from * apps.pitch
            Behavior on scrolled { NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
            implicitWidth: apps.shown === 0 ? 0 : zones.vertical ? zones.pieceSize : apps.run
            implicitHeight: apps.shown === 0 ? 0 : zones.vertical ? apps.run : zones.pieceSize
            clip: appRows.count > apps.shown
            WheelHandler {
                enabled: appRows.count > apps.shown
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                property real turned: 0
                onWheel: event => {
                    turned += event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x !== 0 ? event.angleDelta.x : event.pixelDelta.y * 4
                    const steps = Math.trunc(turned / 120)
                    if (steps === 0) return
                    turned -= steps * 120
                    apps.first = Math.max(0, Math.min(appRows.count - apps.shown, apps.from - steps))
                }
            }
            readonly property string sortingConsumer: "irisBarApps:" + zones.screenName
            Component.onCompleted: CompositorService.setSortingConsumer(sortingConsumer, true)
            Component.onDestruction: CompositorService.setSortingConsumer(sortingConsumer, false)
            Grid {
                id: buttons
                x: zones.vertical ? 0 : -Math.round(apps.scrolled)
                y: zones.vertical ? -Math.round(apps.scrolled) : 0
                rows: zones.vertical ? Math.max(1, appRows.count) : 1
                flow: Grid.TopToBottom
                spacing: zones.gap
                Repeater {
                    id: appRows
                    model: IrisDockOrder.entries.filter(app => app.appId !== "SEPARATOR")
                    Item {
                        id: button
                        required property var modelData
                        width: zones.pieceSize
                        height: width
                        Accessible.role: Accessible.Button
                        Accessible.name: AppSearch.appName(button.modelData.appId)
                        Platter { lit: appHover.hovered; down: appTap.pressed; light: apps.light }
                        SmartAppIcon {
                            anchors.centerIn: parent
                            icon: IrisPieces.appIcon(button.modelData.appId)
                            fallback: "application-x-executable"
                            // Clear of the plate it lights, above and below.
                            iconSize: 2 * Math.round(Math.min(10 * zones.d, zones.seatAcross / 2 - zones.platePad))
                            width: iconSize
                            height: iconSize
                        }
                        HoverHandler { id: appHover; margin: zones.reachOut; enabled: !zones.arranging; cursorShape: Qt.PointingHandCursor }
                        TapHandler { id: appTap; margin: zones.reachOut; onTapped: IrisDockOrder.activate(button.modelData) }
                    }
                }
            }
        }
    }

    Component {
        id: pieceEntry
        Item {
            id: piece
            property string kind: ""
            property bool light: false
            property var backdrop: null
            readonly property bool inline: face.inline
            implicitWidth: zones.vertical ? zones.pieceSize : face.laneWidth
            implicitHeight: zones.pieceSize
            IrisBubbleFace {
                id: face
                anchors.fill: parent
                screenName: zones.screenName
                kind: piece.kind
                plated: !zones.island.bareShell
                lane: !zones.vertical
                contentInset: Math.round((zones.pieceSize - zones.faceBox) / 2)
                plateInset: zones.vertical ? 0 : zones.seatInset
                plateSide: zones.vertical ? zones.seatInset : 0
                lightBackdrop: piece.light
                darkBackdrop: zones.clear && !piece.light
                backdrop: piece.backdrop
                open: zones.island.pieceOpen(piece.kind, piece)
                hovered: pieceHover.hovered
                pressed: pieceTap.pressed
            }
            HoverHandler { id: pieceHover; margin: zones.reachOut; enabled: !zones.arranging; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                id: pieceTap
                margin: zones.reachOut
                onTapped: {
                    if (IrisState.edit) {
                        IrisState.editSelection = ""
                        IrisState.editTarget = "island"
                        return
                    }
                    zones.island.activatePiece(piece.kind, piece)
                }
            }
            WheelHandler {
                enabled: piece.kind === "sound" || piece.kind === "mic"
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => {
                    const steps = zones.island.wheelSteps(event)
                    if (steps === 0) return
                    IrisState.quietLevels()
                    zones.island.stepLevel(piece.kind === "mic" ? "mic" : "volume", steps)
                }
            }
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr(IrisPieces.labelOf(piece.kind))
        }
    }

    Component {
        id: trayEntry
        Item {
            property string kind: ""
            property bool light: false
            property var backdrop: null
            implicitWidth: strip.width
            implicitHeight: strip.height
            IrisTrayStrip {
                id: strip
                cellSize: zones.pieceSize
                spacing: zones.gap
                contentInset: Math.round((zones.pieceSize - zones.faceBox) / 2)
                plateInset: zones.vertical ? 0 : zones.seatInset
                plateSide: zones.vertical ? zones.seatInset : 0
                vertical: zones.vertical
                screenName: zones.screenName
                menuToward: zones.island.trayMenuToward
                onMenuShown: on => zones.island.trayMenus += on ? 1 : -1
            }
        }
    }

    Component {
        id: workspacesEntry
        Item {
            id: strip
            property string kind: ""
            property bool light: false
            property var backdrop: null
            readonly property color ink: zones.inkOn(strip.light)
            readonly property var list: {
                if (CompositorService.isJay)
                    return CompositorService.jayWorkspacesOnOutput(zones.screenName).map(ws => ({
                        id: ws.id, active: ws.is_active, urgent: ws.is_urgent ?? false, canActivate: ws.canActivate,
                        used: (CompositorService.jayWorkspaceWindows(zones.screenName, ws.id)?.length ?? 0) > 0
                    }))
                const all = (NiriService.allWorkspaces ?? []).filter(ws => ws.output === zones.screenName)
                    .sort((a, b) => a.idx - b.idx)
                const windows = NiriService.windows ?? []
                const used = all.map(ws => windows.some(w => w.workspace_id === ws.id))
                return all.filter((ws, i) => ws.is_active || used[i] || i < all.length - 1)
                    .map(ws => ({ id: ws.id, active: ws.is_active, urgent: ws.is_urgent ?? false,
                        used: windows.some(w => w.workspace_id === ws.id) }))
            }
            readonly property real slot: Math.round((zones.named ? 24 : 14) * zones.d)
            readonly property real dot: Math.max(4, Math.round(6 * zones.d))
            // A numbered slot is a plate itself: at the end of a zone it keeps the air the other plates keep.
            readonly property real pad: zones.named ? 0 : Math.round(6 * zones.d)
            implicitWidth: strip.list.length === 0 ? 0 : zones.vertical ? zones.pieceSize : dots.implicitWidth + 2 * strip.pad
            implicitHeight: strip.list.length === 0 ? 0 : zones.vertical ? dots.implicitHeight + 2 * strip.pad : zones.pieceSize
            function step(by: int): void {
                const at = strip.list.findIndex(ws => ws.active)
                if (at < 0 && CompositorService.isJay) return
                const next = strip.list[Math.max(0, Math.min(strip.list.length - 1, at + by))]
                if (next && !next.active) strip.activate(next)
            }
            function activate(ws: var): void {
                if (CompositorService.isJay) CompositorService.activateJayWorkspaceOnOutput(zones.screenName, ws.id)
                else NiriService.switchToWorkspaceById(ws.id)
            }
            property real wheel: 0
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => {
                    strip.wheel += event.angleDelta.y !== 0 ? event.angleDelta.y : event.pixelDelta.y * 4
                    const steps = Math.trunc(strip.wheel / 120)
                    if (steps === 0) return
                    strip.wheel -= steps * 120
                    strip.step(-steps)
                }
            }
            Grid {
                id: dots
                anchors.centerIn: parent
                columns: zones.vertical ? 1 : Math.max(1, strip.list.length)
                flow: zones.vertical ? Grid.TopToBottom : Grid.LeftToRight
                Repeater {
                    model: strip.list
                    delegate: Item {
                        id: space
                        required property var modelData
                        required property int index
                        readonly property real extent: space.modelData.active ? strip.slot + Math.round((zones.named ? 8 : 10) * zones.d) : strip.slot
                        readonly property int number: space.index + 1
                        width: zones.vertical ? zones.pieceSize : space.extent
                        height: zones.vertical ? space.extent : zones.pieceSize
                        Behavior on width { enabled: !zones.vertical; NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
                        Behavior on height { enabled: zones.vertical; NumberAnimation { duration: IrisStyle.moveDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }
                        Rectangle {
                            anchors.centerIn: parent
                            readonly property real along: space.modelData.active ? space.extent - strip.slot + strip.dot : strip.dot
                            width: zones.named ? space.extent - Math.round(2 * zones.d) : zones.vertical ? strip.dot : along
                            height: zones.named ? Math.min(Math.round(26 * zones.d), zones.seatAcross) : zones.vertical ? along : strip.dot
                            radius: height / 2
                            color: zones.named && zones.island.bareShell ? "transparent" : zones.named ? (space.modelData.active ? (zones.tonal ? IrisStyle.accent : zones.clear ? IrisStyle.fillActiveOf(strip.ink) : IrisStyle.tintFill(IrisStyle.accent)) : spaceHover.hovered ? IrisStyle.fillHoverOf(strip.ink) : "transparent")
                                : space.modelData.active ? IrisStyle.markOn(IrisStyle.accent, strip.backdrop, strip.light, 3)
                                : space.modelData.urgent ? IrisStyle.markOn(IrisStyle.secondaryAccent, strip.backdrop, strip.light, 3)
                                : spaceHover.hovered ? strip.ink
                                : space.modelData.used ? zones.inkMutedOn(strip.light)
                                : zones.inkFaintOn(strip.light)
                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
                        }
                        IrisText {
                            visible: zones.named
                            anchors.centerIn: parent
                            text: String(space.number)
                            font.pixelSize: IrisStyle.typeMeta
                            font.weight: IrisStyle.weight(space.modelData.active ? Font.Bold : Font.DemiBold)
                            font.features: { "tnum": 1 }
                            color: space.modelData.active ? (zones.tonal && !zones.island.bareShell ? IrisStyle.inkOnAccent : zones.clear && !zones.island.bareShell ? strip.ink : IrisStyle.markOn(IrisStyle.accent, strip.backdrop, strip.light, 4.5))
                                : space.modelData.urgent ? IrisStyle.secondaryAccent
                                : space.modelData.used || spaceHover.hovered ? strip.ink : zones.inkFaintOn(strip.light)
                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
                        }
                        HoverHandler { id: spaceHover; enabled: !zones.arranging; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            enabled: !CompositorService.isJay || space.modelData.canActivate
                            onTapped: if (!space.modelData.active) strip.activate(space.modelData)
                        }
                    }
                }
            }
            Accessible.role: Accessible.PageTabList
            Accessible.name: Translation.tr("Workspaces")
        }
    }

    Component {
        id: windowEntry
        Item {
            id: current
            property string kind: ""
            property bool light: false
            property var backdrop: null
            readonly property var window: {
                if (typeof CompositorService.activeWindowOnOutput === "function")
                    return CompositorService.activeWindowOnOutput(zones.screenName)
                if (!CompositorService.isNiri) return null
                const ws = (NiriService.allWorkspaces ?? []).find(w => w.output === zones.screenName && w.is_active)
                if (!ws) return null
                const onWorkspace = (NiriService.windows ?? []).filter(w => w.workspace_id === ws.id)
                return onWorkspace.find(w => w.id === ws.active_window_id) ?? null
            }
            readonly property string title: String(current.window?.title ?? "")
            // The app leads by name on a shelf (a menu bar's habit); the title follows a step quieter.
            readonly property string appName: {
                const id = String(current.window?.app_id ?? "")
                const tail = id.split(".").pop() ?? id
                return tail.length === 0 ? "" : tail.charAt(0).toUpperCase() + tail.slice(1)
            }
            readonly property real iconSize: Math.round(18 * zones.d)
            readonly property real pad: Math.round(8 * zones.d)
            // From the room the bar may take, never from its length: a capsule is as long as this title makes it.
            readonly property real maxTitle: Math.round(Math.min((zones.hug ? 120 : 280) * zones.d, zones.reach * 0.22))
            implicitWidth: !current.window ? 0 : zones.vertical ? zones.pieceSize
                : current.pad * 2 + current.iconSize + (label.text.length > 0 ? Math.round(8 * zones.d) + Math.min(current.maxTitle, label.implicitWidth) : 0)
            implicitHeight: !current.window ? 0 : zones.vertical ? zones.pieceSize : zones.pieceSize
            SmartAppIcon {
                id: icon
                x: zones.vertical ? Math.round((parent.width - width) / 2) : current.pad
                anchors.verticalCenter: parent.verticalCenter
                icon: IrisPieces.appIcon(String(current.window?.app_id ?? ""))
                fallback: "application-x-executable"
                iconSize: current.iconSize
            }
            IrisText {
                id: label
                visible: !zones.vertical
                anchors.left: icon.right
                anchors.leftMargin: Math.round(8 * zones.d)
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(current.maxTitle, implicitWidth)
                text: zones.named && current.appName.length > 0
                    ? current.appName + (current.title.length > 0 && current.title !== current.appName ? "  <font color=\"" + zones.inkMutedOn(current.light) + "\">" + current.title.replace(/&/g, "&amp;").replace(/</g, "&lt;") + "</font>" : "")
                    : current.title
                textFormat: zones.named ? Text.StyledText : Text.PlainText
                color: zones.inkOn(current.light)
                font.pixelSize: IrisStyle.typeLabel
                font.weight: IrisStyle.weight(zones.named ? Font.DemiBold : Font.Medium)
                elide: Text.ElideRight
            }
            Accessible.role: Accessible.StaticText
            Accessible.name: current.title
        }
    }

    Component {
        id: timeEntry
        Item {
            id: time
            property string kind: ""
            property bool light: false
            property var backdrop: null
            readonly property real pad: Math.round(10 * zones.d)
            implicitWidth: zones.vertical ? zones.pieceSize : row.implicitWidth + 2 * time.pad
            implicitHeight: zones.vertical ? column.implicitHeight + 2 * time.pad : zones.pieceSize
            Platter { lit: timeHover.hovered; down: timeTap.pressed; light: time.light }
            Row {
                id: row
                visible: !zones.vertical
                anchors.centerIn: parent
                spacing: Math.round(8 * zones.d)
                DateMark {
                    visible: zones.clockStyle === "dateTime"
                    anchors.verticalCenter: parent.verticalCenter
                    pixelSize: IrisStyle.typeMeta * zones.clockScale
                    dayColor: IrisStyle.markOn(zones.clockAccent, time.backdrop, time.light, 4.5)
                    inkColor: zones.clear ? zones.inkMutedOn(time.light) : IrisStyle.muted
                }
                IrisClock {
                    anchors.verticalCenter: parent.verticalCenter
                    pixelSize: IrisStyle.typeHeadline * zones.clockScale
                    color: zones.inkOn(time.light)
                    separatorColor: IrisStyle.markOn(zones.clockAccent, time.backdrop, time.light, 3)
                }
            }
            IslandStackedClock {
                id: column
                visible: zones.vertical
                anchors.centerIn: parent
                pixelSize: IrisStyle.typeHeadline * zones.clockScale
                accent: zones.clockAccent
                showDay: zones.clockStyle === "dateTime"
            }
            HoverHandler { id: timeHover; margin: zones.reachOut; enabled: !zones.arranging; cursorShape: Qt.PointingHandCursor }
            TapHandler { id: timeTap; margin: zones.reachOut; onTapped: zones.island.openPage("desktop", true, time) }
            Accessible.role: Accessible.Button
            Accessible.name: DateTime.timeDisplay
        }
    }
}
