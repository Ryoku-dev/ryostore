pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The Hub as a package manager of the terminal: what there is down the side, marked by what this computer has of it, and
// beside it the page of the one in hand. Without room for both, the list gives way to the page.
FocusScope {
    id: root

    required property var host
    readonly property bool wide: Tui.cols(root.width) >= 90
    readonly property int listCols: root.wide ? Math.max(38, Math.round(Tui.cols(root.width) * 0.4)) : Tui.cols(root.width) - 1
    property bool inside: false
    readonly property var option: null
    readonly property string help: Hub.loading ? Translation.tr("Reading the hub…") : Hub.error.length > 0 ? Hub.error
        : !Hub.online && Hub.loaded ? Translation.tr("You're offline: this is the list from the last time the hub answered") : root.entry?.summary ?? ""

    // ── What is listed ──────────────────────────────────────────────────
    property string query: ""
    property string kind: ""
    property string filter: ""
    property bool sources: false
    property string picked: ""
    readonly property string order: Config.options?.hub?.sort ?? "popular"
    readonly property var listed: Hub.sorted(Hub.items.filter(item => Hub.matches(item, root.kind, root.query, root.filter === "installed")
        && (root.filter !== "updates" || Hub.stateOf(item) === "update" || Boolean(item.reachReview))), root.order)
    readonly property var entry: root.sources ? null : root.picked.length > 0 ? Hub.find(root.picked) : root.listed[list.currentIndex] ?? null
    // The page beside the list waits for the cursor to rest: it brings pictures and a long text.
    property var rested: null
    onEntryChanged: if (root.entry === null || root.rested === null || root.inside) { rest.stop(); root.rested = root.entry } else rest.restart()
    Timer { id: rest; interval: 90; onTriggered: root.rested = root.entry }
    readonly property var kinds: [{ value: "", label: Translation.tr("Everything") }].concat(Hub.kinds.map(entry => ({ value: entry.id, label: Translation.tr(entry.label) })))
    readonly property var orders: Hub.sorts.map(entry => ({ value: entry.id, label: Translation.tr(entry.label) }))
    function pickFrom(title: string, list: var, current: string, anchor: Item, write: var): void {
        root.host.openMenu(title, list.map(entry => ({ text: entry.label, on: entry.value === current, run: () => write(entry.value) })), anchor, list.findIndex(entry => entry.value === current))
    }
    // An item asked for by its id, from here or from outside: its page, wherever it is on the list.
    function show(id: string): void {
        root.sources = false
        const at = root.listed.findIndex(item => item.id === id)
        if (at >= 0) list.currentIndex = at
        root.picked = at >= 0 ? "" : id
        root.enter()
    }
    function takeRequest(): void {
        if (Hub.requestedKind.length > 0) root.kind = Hub.takeKind()
        if (Hub.requestedId.length > 0) root.show(Hub.takeRequest())
    }
    Component.onCompleted: { Hub.ensureLoaded(); root.takeRequest() }
    Connections {
        target: Hub
        function onRequestedIdChanged(): void { if (Hub.requestedId.length > 0) root.takeRequest() }
        function onRequestedKindChanged(): void { if (Hub.requestedKind.length > 0) root.takeRequest() }
    }

    // ── Moving about ────────────────────────────────────────────────────
    function enter(): void { rest.stop(); root.rested = root.entry; root.inside = true; page.item?.forceActiveFocus() }
    function back(): bool {
        if (search.text.length > 0 && search.input.activeFocus) { search.clear(); root.query = "" }
        else if (!root.inside && !root.sources && root.picked.length === 0 && !search.input.activeFocus) return false
        root.inside = false
        root.sources = false
        root.picked = ""
        list.forceActiveFocus()
        return true
    }
    // Settings' own search key looks for an item while this page is on show.
    function find(): bool { root.inside = false; search.take(); return true }

    Item {
        id: head
        visible: root.wide || !root.inside
        width: list.width
        height: Tui.ch * 4
        TField {
            id: search
            x: Tui.cw * 2
            width: parent.width - x - Tui.cw
            focus: false
            prompt: "/ "
            placeholder: Translation.tr("Search the hub")
            input.activeFocusOnTab: true
            onEdited: text => { root.query = text.trim(); list.begin() }
            onEntered: if (root.listed.length > 0) root.enter()
            onStepped: by => { if (by > 0) list.forceActiveFocus() }
        }
        TSegmented {
                x: Tui.cw
                y: Tui.ch
                width: Math.min(implicitWidth, parent.width - x)
                options: [{ value: "", label: Translation.tr("All") }, { value: "installed", label: Translation.tr("Installed") }, { value: "updates", label: Translation.tr("Updates") }]
                current: root.filter
                accessibleName: Translation.tr("Show")
                onPicked: value => { root.filter = value; list.currentIndex = 0 }
        }
        Row {
            x: Tui.cw
            y: Tui.ch * 2
            TButton { id: kindKey; plain: true; label: (root.kinds.find(entry => entry.value === root.kind)?.label ?? "") + " v"; name: Translation.tr("Kind"); onClicked: root.pickFrom(Translation.tr("Kind"), root.kinds, root.kind, kindKey, value => root.kind = value) }
            TButton { id: orderKey; plain: true; label: (root.orders.find(entry => entry.value === root.order)?.label ?? "") + " v"; name: Translation.tr("Order"); onClicked: root.pickFrom(Translation.tr("Order"), root.orders, root.order, orderKey, value => Config.setNestedValue("hub.sort", value)) }
        }
    }
    TList {
        id: list
        visible: root.wide || !root.inside
        y: head.height
        width: root.listCols * Tui.cw
        height: Tui.snapH(parent.height - y - Tui.ch * 1.5)
        focus: true
        active: list.activeFocus
        activeFocusOnTab: true
        Accessible.role: Accessible.List
        Accessible.name: Translation.tr("Hub") + ", " + (root.entry?.name ?? "")
        total: root.listed.length
        onCurrentIndexChanged: { root.picked = ""; root.sources = false }
        onActiveFocusChanged: if (list.activeFocus) root.inside = false
        onUsed: root.enter()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Right || event.key === Qt.Key_L) root.enter()
            else if (event.key === Qt.Key_Up && list.currentIndex === 0) search.take()
            else if (!list.key(event)) return
            event.accepted = true
        }
        delegate: TRow {
            id: row
            readonly property var item: root.listed[row.index] ?? ({})
            readonly property string held: Hub.stateOf(row.item)
            list: list
            onClicked: if (root.wide) list.forceActiveFocus()
            lead: Hub.busy[row.item.id] ? "[.]" : row.held === "update" ? "[^]" : ["failed", "pulled", "conflict", "incompatible", "blocked"].includes(row.held) ? "[!]" : Hub.owned(row.item) || row.held === "installed" ? "[x]" : "[ ]"
            leadTone: row.held === "update" ? Tui.yellow : lead === "[!]" ? Tui.red : lead === "[x]" ? Tui.accent : Tui.dim
            words: String(row.item.name ?? "")
            strong: row.here
            tone: lead === "[ ]" ? Tui.soft : Tui.fg
            end: Tui.say(Translation.tr(Hub.kindName(row.item.kind ?? "")))
        }
        TText {
            parent: list
            x: Tui.cw * 2
            width: parent.width - x
            visible: root.listed.length === 0
            label: true
            say: Hub.loading ? Translation.tr("Reading the hub…") : root.filter === "installed" && root.query.length === 0 ? Translation.tr("Nothing installed from the hub yet") : Translation.tr("Nothing found")
            color: Tui.dim
        }
    }
    Row {
        visible: list.visible
        x: Tui.cw
        y: parent.height - Tui.ch
        TButton { plain: true; label: Translation.tr("Refresh"); enabled: !Hub.loading; onClicked: Hub.refresh(true) }
        TButton { plain: true; label: Translation.tr("Sources"); on: root.sources; onClicked: { root.sources = true; root.enter() } }
        TButton { plain: true; visible: Hub.readyUpdates > 0; label: Translation.tr("Update all (%1)").arg(Hub.readyUpdates); onClicked: Hub.updateAll() }
    }
    Rectangle { visible: root.wide; x: list.width + Math.floor(Tui.cw / 2); width: 1; height: parent.height; color: Tui.line }

    Loader {
        id: page
        visible: root.wide || root.inside
        x: root.wide ? list.width + Tui.cw : 0
        width: root.width - x
        height: parent.height
        sourceComponent: root.sources ? places : root.rested ? item : null
        onActiveFocusChanged: if (page.activeFocus) root.inside = true
        onLoaded: if (root.inside) page.item.forceActiveFocus()
    }
    Component { id: item; HubItem { entry: root.rested; onAsked: id => root.show(id) } }
    Component { id: places; HubSources {} }
}
