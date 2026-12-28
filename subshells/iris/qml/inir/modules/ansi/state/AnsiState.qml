pragma Singleton

import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.ansi.modules
import inir.services
import "Layouts.js" as Layouts
import "Presets.js" as Presets

// What is open in ANSi, and the board's pages.
Singleton {
    id: root

    readonly property bool worn: Plugins.active === "ansi"
    readonly property var ansi: Config.options?.ansi

    // "", "board", "launcher", "leader" (a letter for everything), "gallery" (the wallpapers over the whole screen) or "pane" (one module alone, beside the part of the bar that asked for it).
    property string view: ""
    property string pane: ""
    property string output: ""
    property real anchor: -1        // the middle of what asked, along the bar; below 0 the screen's centre
    property string edge: "top"
    property string query: ""
    property bool arranging: false  // the board opens in its edit mode
    readonly property bool powerOpen: GlobalStates.sessionOpen

    function panelOn(id: string): bool { return (Config.options?.enabledPanels ?? []).includes(id) }
    function screenName(): string { return GlobalStates.focusedScreen?.name ?? Quickshell.screens[0]?.name ?? "" }

    function show(view: string, pane: string, output: string, anchor: real, edge: string): void {
        root.output = output.length > 0 ? output : root.screenName()
        root.anchor = anchor
        root.edge = edge
        root.pane = pane
        root.view = view
    }
    function arrange(): void { root.arranging = true; root.open("board") }
    function close(): void {
        root.view = ""
        GlobalStates.sessionOpen = false
    }
    // A name from the bar, a key or the command line: a view, or any module by its id.
    function known(name: string): bool { return ["board", "launcher", "leader", "power"].includes(name) || ModuleList.has(name) }
    function isOpen(name: string): bool {
        if (name === "wallpapers" && root.view === "gallery") return true
        return name === "power" ? root.powerOpen : ["board", "launcher", "leader"].includes(name) ? root.view === name : root.view === "pane" && root.pane === name
    }
    function toggle(name: string): void { root.isOpen(name) ? root.close() : root.open(name) }
    function open(name: string): void {
        if (name === "power") { root.view = ""; GlobalStates.sessionOpen = true; return }
        if (["board", "launcher", "leader"].includes(name)) { root.query = ""; root.show(name, "", "", -1, root.edge); return }
        if (name === "wallpapers") root.online = false
        if (ModuleList.has(name)) root.show(root.viewOf(name), name, "", -1, root.edge)
    }
    function viewOf(name: string): string { return name === "wallpapers" && root.gallery !== "list" ? "gallery" : "pane" }
    function fromBar(name: string, output: string, anchor: real, edge: string): void {
        if (root.isOpen(name) && root.output === output) { root.close(); return }
        if (name === "power") { root.output = output; root.open(name); return }
        root.online = false
        if (["board", "launcher", "leader"].includes(name)) root.show(name, "", output, -1, edge)
        else if (ModuleList.has(name)) root.show(root.viewOf(name), name, output, anchor, edge)
    }

    // ── Wallpapers ──────────────────────────────────────────────────────
    // Ways to go through them: the folder as a list beside the picture, or over the whole screen.
    readonly property var galleries: ["list", "slats", "map", "tuner"]
    readonly property var galleryNames: ({ list: Translation.tr("List"), slats: Translation.tr("Slats"), map: Translation.tr("Map"), tuner: Translation.tr("Tuner") })
    readonly property string gallery: root.galleries.includes(root.ansi?.wallpapers?.look) ? root.ansi.wallpapers.look : "slats"
    property bool online: false     // the pictures are the web's: over the whole screen, with any style
    readonly property bool webOffered: Config.options?.wallhaven?.enable ?? true
    property var asked: null        // what a picker opens with, when something asked for it: { source, words }
    function wearGallery(name: string): void {
        Config.setNestedValue("ansi.wallpapers.look", name)
        root.online = false
        if (root.isOpen("wallpapers")) root.show(name === "list" ? "pane" : "gallery", "wallpapers", root.output, -1, root.edge)
    }
    function browseWeb(): void { if (root.webOffered) { root.online = true; root.show("gallery", "wallpapers", root.output, -1, root.edge) } }
    // Back to the folder, to the ones kept or to the last ones worn, in the style of the person's.
    function leaveWeb(kind: string): void {
        root.online = false
        root.asked = { source: kind, words: "" }
        if (root.gallery === "list") root.show("pane", "wallpapers", root.output, -1, root.edge)
    }
    // `inir wallpaperSelector browse`: the library, what has a heart or a catalog, with a search or a folder.
    function takeAsked(): void {
        const wanted = GlobalStates.wallpaperSelectorSource
        if (wanted.length === 0) return
        const words = GlobalStates.wallpaperSelectorQuery
        GlobalStates.wallpaperSelectorSource = ""
        GlobalStates.wallpaperSelectorQuery = ""
        const source = wanted === "live" ? "motionbgs" : wanted
        const folder = source === "library" && /^[~\/]/.test(words)
        if (folder) Wallpapers.setDirectory(words.replace(/^~/, Directories.homePath))
        root.asked = { source, words: folder ? "" : words }
        if (Wallhaven.wallpaperProviderIds.includes(source)) root.browseWeb()
        else { root.online = false; root.open("wallpapers") }
    }

    // ── Alt+Tab ─────────────────────────────────────────────────────────
    readonly property var switchers: ["panes", "reel", "stack", "icons", "list", "tree", "line", "none"]
    readonly property string switcher: root.switchers.includes(root.ansi?.switcher?.look) ? root.ansi.switcher.look : "panes"
    signal switcherAsked(string name, var list)
    // One row said on screen where the levels are: what an order did, what was copied.
    signal told(string title, string words)
    // With nothing to draw the shell steps from window to window itself.
    function askSwitcher(name: string, list: var): bool {
        if (root.switcher === "none") return false
        root.switcherAsked(name, list)
        return true
    }

    // The shell's shared flags and what is open here say the same thing.
    onViewChanged: root.publish()
    onPaneChanged: root.publish()
    function publish(): void {
        if (!root.worn) return
        const clips = root.view === "pane" && root.pane === "clipboard"
        const walls = root.isOpen("wallpapers")
        const launcher = root.view === "launcher"
        const keys = root.view === "pane" && root.pane === "keys"
        const version = root.view === "pane" && root.pane === "version"
        if (ShellUpdates.overlayOpen !== version) ShellUpdates.overlayOpen = version
        if (GlobalStates.cheatsheetOpen !== keys) GlobalStates.cheatsheetOpen = keys
        if (GlobalStates.clipboardOpen !== clips) GlobalStates.clipboardOpen = clips
        if (GlobalStates.wallpaperSelectorOpen !== walls) GlobalStates.wallpaperSelectorOpen = walls
        if (GlobalStates.overviewOpen !== launcher) GlobalStates.overviewOpen = launcher
        if (!launcher && GlobalStates.searchOpen) GlobalStates.searchOpen = false
        if (root.view.length > 0) {
            GlobalStates.settingsOverlayOpen = false
            GlobalStates.sessionOpen = false
        }
    }
    function follow(flag: bool, name: string): void {
        if (flag && !root.isOpen(name)) root.open(name)
        else if (!flag && root.isOpen(name)) root.close()
    }
    Connections { target: ShellUpdates; enabled: root.worn; function onOverlayOpenChanged(): void { root.follow(ShellUpdates.overlayOpen, "version") } }
    Connections {
        target: GlobalStates
        enabled: root.worn
        function onClipboardOpenChanged(): void { root.follow(GlobalStates.clipboardOpen, "clipboard") }
        function onCheatsheetOpenChanged(): void { if (root.panelOn("iiCheatsheet") || !GlobalStates.cheatsheetOpen) root.follow(GlobalStates.cheatsheetOpen, "keys") }
        function onWallpaperSelectorSourceChanged(): void { root.takeAsked() }
        function onWallpaperSelectorOpenChanged(): void { root.follow(GlobalStates.wallpaperSelectorOpen, "wallpapers") }
        function onWallpaperLauncherOpenChanged(): void { if (GlobalStates.wallpaperLauncherOpen) { GlobalStates.wallpaperLauncherOpen = false; root.open("wallpapers") } }
        function onCoverflowSelectorOpenChanged(): void { if (GlobalStates.coverflowSelectorOpen) { GlobalStates.coverflowSelectorOpen = false; root.open("wallpapers") } }
        function onOverviewOpenChanged(): void { root.follow(GlobalStates.overviewOpen, "launcher") }
        function onSearchOpenChanged(): void { if (GlobalStates.searchOpen) root.open("launcher") }
        function onSessionOpenChanged(): void { if (GlobalStates.sessionOpen) root.view = "" }
        function onScreenLockedChanged(): void { if (GlobalStates.screenLocked) root.close() }
    }

    // ── The board ───────────────────────────────────────────────────────
    readonly property var pages: Layouts.pagesOf(root.ansi?.board?.pages)
    readonly property int page: Math.max(0, Math.min(root.pages.length - 1, root.ansi?.board?.page ?? 0))
    readonly property var tree: root.pages[root.page]?.root ?? ({ module: "clock" })
    function setPage(at: int): void { Config.setNestedValue("ansi.board.page", (at + root.pages.length) % root.pages.length) }
    function writePages(pages: var): void { Config.setNestedValue("ansi.board.pages", pages) }
    function writeTree(tree: var): void {
        if (!tree) return
        root.writePages(root.pages.map((page, i) => i === root.page ? { name: page.name, root: tree } : page))
    }
    // A page as one of the templates, under a name nothing else has.
    readonly property var templates: Layouts.templates
    function addPage(from: var): void {
        const taken = name => root.pages.some(page => page.name === name)
        const name = from.name === "blank" || taken(from.name) ? String(root.pages.length + 1) : from.name
        const pages = root.pages.concat([{ name: name, root: from.root }])
        Config.setNestedValues({ "ansi.board.pages": pages, "ansi.board.page": pages.length - 1 })
    }
    function removePage(at: int): void {
        if (root.pages.length < 2) return
        Config.setNestedValues({ "ansi.board.pages": root.pages.filter((page, i) => i !== at), "ansi.board.page": Math.max(0, at - 1) })
    }
    function renamePage(at: int, name: string): void {
        if (name.trim().length > 0) root.writePages(root.pages.map((page, i) => i === at ? { name: name.trim(), root: page.root } : page))
    }
    function resetPages(): void { Config.setNestedValues({ "ansi.board.pages": [], "ansi.board.page": 0 }) }

    // ── Presets ─────────────────────────────────────────────────────────
    readonly property var presets: Presets.list
    function presetValues(id: string): var { return Presets.values(id) }
    function wearPreset(id: string): bool {
        const values = Presets.values(id)
        if (!values) return false
        const updates = { "ansi.preset": id }
        for (const key in values) updates["ansi." + key] = values[key]
        Config.setNestedValues(updates)
        return true
    }
    readonly property var saved: Array.from(root.ansi?.saved ?? [])
    function wearSaved(look: var): void {
        const values = Object.assign({}, Presets.base, look?.values ?? {}), updates = {}
        for (const key in values) updates["ansi." + key] = values[key]
        Config.setNestedValues(updates)
    }
    // The preset on show, or "" when a hand changed one of its keys since.
    readonly property string preset: {
        const id = String(root.ansi?.preset ?? "")
        const values = Presets.values(id)
        if (!values) return ""
        for (const key in values) {
            const now = key.split(".").reduce((node, part) => node?.[part], root.ansi)
            if (typeof values[key] === "number" ? Math.abs(Number(now) - values[key]) > 0.001 : now !== values[key]) return ""
        }
        return id
    }
    Component.onCompleted: if (root.worn) root.publish()
}
