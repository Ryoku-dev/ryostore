pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.models
import inir.modules.iris.style
import inir.modules.iris.dock
import inir.modules.iris.pieces
import inir.modules.iris.settings
import inir.modules.iris.state

// What iRiS's launcher knows, whoever draws it: what the words find (apps, switches, options, the clipboard, a sum, the
// web), which one is chosen, and what the keys do. Spotlight (IrisPalette) and Album's Home are both one of these.
Item {
    id: root

    property var screen: null
    // It is this surface the person is typing in.
    property bool here: false
    // The words want the keys.
    signal inputWanted()

    readonly property var options: Config.options?.iris?.palette ?? ({})
    readonly property int configuredResultLimit: Math.max(3, Math.min(14, Number(root.options?.maxResults ?? 8)))
    readonly property int heightResultLimit: Math.max(3, Math.floor(
        Math.max(180, ((root.screen?.height ?? 1080) * 0.72) - (120 * IrisStyle.density))
        / Math.max(42, 50 * IrisStyle.density)))
    readonly property int clipboardResultLimit: Math.max(3, Math.min(20, Number(root.options?.clipboardResults ?? 8)))
    readonly property int clipboardHeightLimit: Math.max(3, Math.floor(
        Math.max(180, ((root.screen?.height ?? 1080) * 0.72) - (120 * IrisStyle.density))
        / Math.max(48, 52 * IrisStyle.density)))
    property int resultLimit: root.clipboardMode
        ? Math.min(root.clipboardResultLimit, root.clipboardHeightLimit)
        : Math.min(root.configuredResultLimit, root.heightResultLimit)
    // Results follow the query once typing pauses, the same moment the apps answer: searching on every key
    // ran iRiS's search twice per key and rebuilt every row two or three times (60-100 ms of the GUI thread).
    readonly property string settled: LauncherSearch.settledQuery
    readonly property bool mathQuery: /[0-9]/.test(root.settled)
    readonly property var launcherResults: (LauncherSearch.results ?? [])
        .filter(entry => String(entry?.name ?? "").length > 0
            && (root.mathQuery || entry?.type !== Translation.tr("Math")))
    // A plain query also reaches iRiS's switches, actions and options (IrisSearch): a strong one leads when no
    // word of the first app's name starts with what was typed, the rest follow the apps; the calculator, command
    // and web come last.
    readonly property bool plainQuery: {
        const prefix = Config.options?.search?.prefix ?? ({})
        const q = root.settled
        return q.trim().length > 0 && ![prefix.clipboard ?? ";", prefix.emojis ?? ":", prefix.math ?? "=", prefix.shellCommand ?? "$",
            prefix.webSearch ?? "?", prefix.action ?? "/", prefix.app ?? ">"].some(key => String(key).length > 0 && q.startsWith(key))
    }
    function rowOf(entry: var): var {
        const opens = entry.kind === "setting" || entry.kind === "section"
        const widget = entry.kind === "widget"
        return { name: entry.name, comment: entry.detail, iconName: entry.icon, tint: entry.tint, area: entry.areaName, areaTint: entry.tint,
            iconType: LauncherSearchResult.IconType.Material,
            type: opens ? Translation.tr("Settings") : widget ? Translation.tr("Widget") : Translation.tr("Action"),
            verb: opens ? Translation.tr("Open") : widget ? (entry.on ? Translation.tr("Show") : Translation.tr("Add"))
                : entry.kind === "switch" ? Translation.tr("Switch") : entry.pick ? Translation.tr("Apply") : Translation.tr("Run"),
            isOn: typeof entry.isOn === "function" ? entry.isOn : null, pick: entry.pick, keepOpen: entry.keepOpen, execute: entry.run, fuzzy: true }
    }
    readonly property var irisHits: root.here && root.plainQuery ? IrisSearch.search(root.settled).filter(hit => hit.score >= 0.7) : []
    readonly property var blendedResults: {
        if (!root.plainQuery) return root.launcherResults
        const hits = root.irisHits
        const acts = hits.filter(hit => hit.entry.kind !== "setting" && hit.entry.kind !== "section").slice(0, 4)
        const opens = hits.filter(hit => hit.entry.kind === "setting" || hit.entry.kind === "section").slice(0, 3)
        // Apps keep the lead, but three of them are enough to leave room for what the query also names.
        const allApps = root.launcherResults.filter(entry => entry?.type === Translation.tr("App"))
        const apps = hits.length > 0 ? allApps.slice(0, 3) : allApps
        const rest = root.launcherResults.filter(entry => entry?.type !== Translation.tr("App"))
        // "code" names Visual Studio Code: an app keeps the lead when any of its words starts with what was typed.
        const typed = IrisSearch.tokens(root.settled).join(" ")
        const appLeads = apps.length > 0 && typed.length > 0
            && (" " + IrisSearch.tokens(apps[0].name).join(" ")).includes(" " + typed)
        const best = acts.concat(opens).sort((a, b) => b.score - a.score)[0] ?? null
        if (best && best.score >= 0.9 && !appLeads) {
            const others = acts.concat(opens).filter(hit => hit !== best)
            return [root.rowOf(best.entry)].concat(apps, others.filter(hit => acts.includes(hit)).map(hit => root.rowOf(hit.entry)),
                others.filter(hit => opens.includes(hit)).map(hit => root.rowOf(hit.entry)), allApps.slice(apps.length), rest)
        }
        return apps.concat(acts.map(hit => root.rowOf(hit.entry)), opens.map(hit => root.rowOf(hit.entry)), allApps.slice(apps.length), rest)
    }
    // "/" is a list to browse and scrolls; a plain query stays a short answer.
    readonly property var searchResults: root.wholeList ? root.everyApp : root.actionMode ? root.actionResults
        : root.blendedResults.slice(0, root.resultLimit + (root.clipboardMode ? root.clipboardExtra : 0))
    // The clipboard opens on a first page (Settings › Spotlight › Entries shown) and keeps going as you
    // scroll or step past its end, through the whole history.
    property int clipboardExtra: 0
    readonly property int clipboardTotal: root.clipboardMode ? root.launcherResults.length : 0
    function loadMoreClipboard(): void {
        if (root.clipboardMode && root.searchResults.length < root.clipboardTotal) root.clipboardExtra += root.resultLimit
    }

    // "/" lists what iRiS can flip, apply or run from here, grouped by area; typed words narrow it the forgiving
    // way IrisSearch matches. A switch stays open to show its new state; the rest run and close.
    readonly property string actionPrefix: Config.options?.search?.prefix?.action ?? "/"
    readonly property bool actionMode: root.settled.startsWith(root.actionPrefix)
    // One header per area: areas follow their best row, rows keep their rank inside the area.
    function byArea(entries: var): var {
        const order = [], groups = ({})
        for (const entry of entries) {
            const key = String(entry.areaName ?? "")
            if (!groups[key]) { groups[key] = []; order.push(key) }
            groups[key].push(entry)
        }
        return order.reduce((out, key) => out.concat(groups[key]), [])
    }
    readonly property var actionResults: {
        if (!root.here || !root.actionMode) return []
        const query = root.settled.slice(root.actionPrefix.length).trim()
        if (query.length > 0) return root.byArea(IrisSearch.search(query).map(hit => hit.entry)).slice(0, 120).map(entry => root.rowOf(entry))
        // Nothing typed: the everyday switches first, then everything else by area. While widgets are being
        // arranged, the widgets lead: that is what "/" was asked for there.
        const doable = IrisSearch.entries().filter(entry => entry.kind !== "setting" && entry.kind !== "section")
        const arranging = GlobalStates.widgetEditMode ? doable.filter(entry => entry.kind === "widget") : []
        const everyday = doable.filter(entry => entry.priority < 50).sort((a, b) => a.priority - b.priority)
        const suggested = new Set(everyday)
        return arranging.concat(everyday, root.byArea(doable.filter(entry => entry.priority >= 50
            && !(GlobalStates.widgetEditMode && entry.kind === "widget")))).slice(0, 120)
            .map(entry => suggested.has(entry) ? Object.assign(root.rowOf(entry),
                { area: Translation.tr("Suggested"), areaTint: null }) : root.rowOf(entry))
    }

    // A plain launcher: before a word is typed it is the list of every app, the most used first.
    property bool listed: false
    readonly property bool wholeList: root.listed && root.settled.length === 0
    readonly property var everyApp: {
        if (!root.wholeList || !root.here) return []
        const seen = new Set()
        return AppSearch.byUse.filter(entry => {
            const name = AppSearch.cleanAppName(entry.name).toLowerCase()
            return !entry.noDisplay && name.length > 0 && !seen.has(name) && seen.add(name)
        }).map(entry => ({ id: entry.id, name: AppSearch.cleanAppName(entry.name), comment: entry.comment ?? "", iconName: entry.icon,
            iconType: LauncherSearchResult.IconType.System, type: Translation.tr("App"), verb: Translation.tr("Open"),
            execute: () => AppSearch.launchEntry(entry) }))
    }
    readonly property bool browsing: root.settled.length === 0 && !root.listed
    readonly property var suggestions: {
        return IrisDockOrder.entries.filter(app => app.appId !== "SEPARATOR").slice(0, 8).map(app => {
            const entry = AppSearch.lookupDesktopEntry(app.appId)
            const windows = app.toplevels ?? []
            return {
                appId: app.appId,
                name: AppSearch.cleanAppName(entry?.name) || app.appId,
                iconName: IrisPieces.appIcon(app.appId),
                iconType: LauncherSearchResult.IconType.System,
                running: windows.length > 0,
                verb: windows.length > 0 ? Translation.tr("Switch to") : Translation.tr("Open"),
                execute: () => {
                    const focused = windows.find(window => window.activated) ?? windows[0]
                    if (focused && CompositorService.isNiri && focused.niriWindowId !== undefined)
                        NiriService.focusWindow(focused.niriWindowId)
                    else if (focused) focused.activate()
                    else if (entry) AppSearch.launchEntry(entry)
                }
            }
        })
    }
    readonly property var visibleResults: root.browsing ? root.suggestions : root.searchResults
    // The rows keep their delegate while the same result stays (ScriptModel by rowKey): a plain array made the
    // Repeater destroy and build every row on each update, ~2.5 ms a row.
    readonly property var keyedResults: {
        const seen = ({})
        const single = [Translation.tr("Math"), Translation.tr("Command"), Translation.tr("Web")]
        return (root.browsing ? [] : root.searchResults).map((entry, index) => {
            const type = String(entry?.type ?? "")
            let key = single.includes(type) ? type
                : type + "|" + String(entry?.rawValue ?? entry?.id ?? (String(entry?.name ?? "") + "|" + String(entry?.comment ?? "")))
            seen[key] = (seen[key] ?? 0) + 1
            if (seen[key] > 1) key += "#" + seen[key]
            return Object.assign({}, entry, { rowKey: key, resultIndex: index })
        })
    }
    readonly property string clipboardPrefix: Config.options?.search?.prefix?.clipboard ?? ";"
    readonly property bool clipboardMode: root.settled.startsWith(root.clipboardPrefix)
    onClipboardModeChanged: if (root.clipboardMode) Cliphist.refresh()
    property int selectedIndex: 0
    property bool pointerSelectionArmed: false
    property point lastPointerPosition: Qt.point(-1, -1)

    function disarmPointerSelection(resetPosition = false) {
        root.pointerSelectionArmed = false
        if (resetPosition)
            root.lastPointerPosition = Qt.point(-1, -1)
    }

    function armPointerSelection(area, event) {
        const point = area.mapToItem(null, event.x, event.y)
        if (root.lastPointerPosition.x < 0 || root.lastPointerPosition.y < 0) {
            root.lastPointerPosition = Qt.point(point.x, point.y)
            return false
        }
        const moved = Math.abs(point.x - root.lastPointerPosition.x) > 0.5
            || Math.abs(point.y - root.lastPointerPosition.y) > 0.5
        root.lastPointerPosition = Qt.point(point.x, point.y)
        if (moved) root.pointerSelectionArmed = true
        return root.pointerSelectionArmed
    }

    function takeRequestedQuery(): void {
        if (IrisState.spotlightQuery.length === 0) return
        LauncherSearch.query = IrisState.spotlightQuery
        IrisState.spotlightQuery = ""
    }
    Component.onCompleted: if (root.here && GlobalStates.searchOpen) { root.takeRequestedQuery(); root.inputWanted() }

    Connections {
        target: GlobalStates
        function onSearchOpenChanged(): void {
            if (!GlobalStates.searchOpen || !root.here) return
            root.selectedIndex = 0
            root.disarmPointerSelection(true)
            root.takeRequestedQuery()
            root.inputWanted()
        }
    }

    Connections {
        target: IrisState
        function onSpotlightQueryChanged(): void {
            if (GlobalStates.searchOpen && root.here) root.takeRequestedQuery()
        }
    }

    Connections {
        target: LauncherSearch
        function onQueryChanged(): void {
            root.selectedIndex = 0
            root.clipboardExtra = 0
            root.disarmPointerSelection()
        }
    }

    function executeSelected(): void {
        const entry = root.visibleResults[root.selectedIndex]
        if (!entry || typeof entry.execute !== "function") return
        Audio.playEvent("select")
        entry.execute()
        if (!entry.keepOpen) GlobalStates.searchOpen = false
    }

    function moveSelection(step: int): void {
        const count = root.visibleResults.length
        if (count === 0) return
        if (step > 0 && root.selectedIndex + step >= count - 2) root.loadMoreClipboard()
        const next = Math.max(0, Math.min(root.visibleResults.length - 1, root.selectedIndex + step))
        if (next !== root.selectedIndex) Audio.playEvent("navigate")
        root.selectedIndex = next
    }

    function handleKey(event): void {
        const forward = event.key === Qt.Key_Down || event.key === Qt.Key_Tab
            || (root.browsing && event.key === Qt.Key_Right)
        const backward = event.key === Qt.Key_Up || event.key === Qt.Key_Backtab
            || (root.browsing && event.key === Qt.Key_Left)
        if (forward) {
            root.disarmPointerSelection()
            root.moveSelection(1)
        } else if (backward) {
            root.disarmPointerSelection()
            root.moveSelection(-1)
        } else if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) {
            root.disarmPointerSelection()
            root.moveSelection(event.key === Qt.Key_PageDown ? 6 : -6)
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.executeSelected()
        } else if ((event.modifiers & Qt.AltModifier) && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
            // Alt and a figure open that place in the list (an indexed Design prints the numbers).
            const index = event.key - Qt.Key_1
            if (index >= root.visibleResults.length) return
            root.selectedIndex = index
            root.executeSelected()
        } else if (root.clipboardMode && event.key === Qt.Key_Delete) {
            const entry = root.visibleResults[root.selectedIndex]?.rawValue
            if (!entry) return
            Cliphist.deleteEntry(entry)
            root.selectedIndex = Math.max(0, Math.min(root.selectedIndex, root.visibleResults.length - 2))
        } else {
            return
        }
        event.accepted = true
    }

    // Escape, from the chassis's one Shortcut: the words first, then Spotlight.
    function escapeKey(): bool {
        if (!(root.here && GlobalStates.searchOpen)) return false
        if (LauncherSearch.query.length > 0) LauncherSearch.query = ""
        else GlobalStates.searchOpen = false
        return true
    }

    // ── How a result is told ──
    function escapeHtml(value: string): string {
        return value.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    }
    // The part of a name that matches in full ink, the rest in `dim` (the chosen row passes its plate's second tone).
    function emphasised(name: string, dim: color): string {
        const query = root.settled.trim()
        const at = query.length > 0 ? name.toLowerCase().indexOf(query.toLowerCase()) : -1
        if (at < 0) return root.escapeHtml(name)
        return "<font color='" + dim + "'>" + root.escapeHtml(name.slice(0, at)) + "</font>"
            + "<b>" + root.escapeHtml(name.slice(at, at + query.length)) + "</b>"
            + "<font color='" + dim + "'>" + root.escapeHtml(name.slice(at + query.length)) + "</font>"
    }

    function sectionOf(entry): string {
        if (root.actionMode && entry?.fuzzy) return String(entry.area ?? "")
        const type = String(entry?.type ?? "")
        if (type === Translation.tr("App")) return Translation.tr("Applications")
        if (type === Translation.tr("Action")) return Translation.tr("Actions")
        if (type === Translation.tr("Settings")) return Translation.tr("Settings")
        if (type === Translation.tr("Math")) return Translation.tr("Calculator")
        if (type === Translation.tr("Command")) return Translation.tr("Run command")
        if (type === Translation.tr("Web")) return Translation.tr("Search the web")
        return type.length > 0 ? type : Translation.tr("Other")
    }
    function sectionAt(index: int): string {
        if (root.clipboardMode) return Translation.tr("Clipboard history · %1").arg(root.clipboardTotal)
        return index === 0 ? Translation.tr("Top hit") : root.sectionOf(root.visibleResults[index])
    }
    function kindTint(type: string): color {
        if (type === Translation.tr("Command")) return IrisStyle.identity.gray
        if (type === Translation.tr("Web")) return IrisStyle.identity.blue
        if (type === Translation.tr("Math")) return IrisStyle.identity.orange
        if (type === Translation.tr("Action")) return IrisStyle.identity.purple
        if (type === Translation.tr("Settings")) return IrisStyle.identity.indigo
        if (type === Translation.tr("Emoji")) return IrisStyle.identity.pink
        return IrisStyle.identity.teal
    }
    function clipMark(value: string): var {
        if (/^(https?|ftp):\/\//i.test(value)) return { glyph: "link", tint: IrisStyle.identity.blue }
        if (/^(\/|~\/)[^\s]/.test(value)) return { glyph: "folder_open", tint: IrisStyle.identity.gray }
        return { glyph: "subject", tint: IrisStyle.identity.teal }
    }
}
