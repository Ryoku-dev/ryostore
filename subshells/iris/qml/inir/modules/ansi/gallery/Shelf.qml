pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style
import inir.modules.ansi.state

// What every picker browses: the pictures of one folder, of everything inside it, the ones kept with a heart or the last
// ones worn; the words that narrow them, the one marked, and the small copies they are drawn from. What is marked is a
// path: the list grows while the folder is read. Words also look inside the folders, by the name of any of them.
Item {
    id: root
    visible: false

    property bool open: false
    property bool copies: true      // the small copies are drawn
    property string output: ""
    property string words: ""
    property string kind: ""        // "", "below" (everything inside), "hearts" or "recent"
    property bool curious: false    // somebody shows what each folder holds
    signal worn(bool stays)
    signal found(string path)       // the picture that was asked for is in the list

    readonly property string home: Directories.homePath.replace(/\/+$/, "")
    readonly property string folder: String(Wallpapers.effectiveDirectory ?? "").replace(/\/+$/, "") || "/"
    readonly property var folders: Wallpapers.folders ?? []
    readonly property var own: Wallpapers.wallpapers ?? []
    // What has a heart, by where it is; one of the web that was never fetched goes by its key.
    readonly property var kept: { const out = {}; for (const entry of Wallpapers.favorites) { const at = String(entry.path || entry.key); if (!out[at]) out[at] = entry } return out }
    readonly property var hearts: Object.keys(root.kept)
    function far(path: string): bool { return path.length > 0 && !path.startsWith("/") }
    function still(path: string): string { return path.length === 0 ? "" : root.far(path) ? String(root.kept[path]?.preview ?? "") : String(Wallpapers.stillUrlFor(path)) }
    function hearted(path: string): bool { return root.kept[path] !== undefined }
    readonly property var recent: Array.from(Wallpapers.recentWallpapers ?? [])
    readonly property var wanted: root.words.trim().toLowerCase().split(/\s+/).filter(word => word.length > 0)
    // A folder with nothing but folders shows what they hold.
    readonly property var all: root.kind === "hearts" ? root.hearts : root.kind === "recent" ? root.recent
        : root.kind === "below" || root.wanted.length > 0 || root.own.length === 0 ? root.own.concat(root.inside) : root.own
    readonly property var files: root.wanted.length === 0 ? root.all : root.all.filter(path => root.fits(root.labelOf(path)))
    readonly property string monitor: Config.options?.background?.multiMonitor?.enable ?? false ? GlobalStates.wallpaperSelectorTargetMonitor || root.output : ""
    readonly property string onScreen: FileUtils.trimFileProtocol(String(Wallpapers.desktopWallpaperPath(root.output) ?? ""))
    readonly property string title: root.kind === "hearts" ? Tui.say(Translation.tr("Favorites")) : root.kind === "recent" ? Tui.say(Translation.tr("Recent")) : (root.nameOf(root.folder) || "/") + (root.kind === "below" ? "/**" : "")

    property string here: ""
    readonly property int at: root.files.indexOf(root.here)
    // Until a hand marks one, the mark waits for the picture on screen.
    property bool landing: true

    // ── Names and paths ─────────────────────────────────────────────────
    function nameOf(path: string): string { return root.far(path) ? String(root.kept[path]?.title || path.split(":").pop()) : String(path).split("/").pop() }
    readonly property string base: root.folder === "/" ? "/" : root.folder + "/"
    // As it is called from here: one inside a folder says which.
    function labelOf(path: string): string { return path.startsWith(root.base) ? path.slice(root.base.length) : root.nameOf(path) }
    function fits(name: string): bool { const low = name.toLowerCase(); return root.wanted.every(word => low.includes(word)) }
    function tilde(path: string): string { return path === root.home ? "~" : path.startsWith(root.home + "/") ? "~" + path.slice(root.home.length) : path }
    function pathy(text: string): bool { return /^\s*(~(\/|$)|\/|\.\.?\/|file:\/\/)/.test(text) }
    // A path as a person writes it, whole.
    function whole(text: string): string {
        text = text.replace(/^\s+/, "")
        if (text.startsWith("file://")) text = decodeURIComponent(text.slice(7))
        const from = text.startsWith("~") ? root.home + text.slice(1) : text.startsWith("/") ? text : root.base + text
        const out = []
        for (const part of from.split("/")) {
            if (part === "..") out.pop()
            else if (part.length > 0 && part !== ".") out.push(part)
        }
        return "/" + out.join("/")
    }

    // ── Marking, wearing, moving about ──────────────────────────────────
    property string aimed: ""       // the picture a path named, until its folder is read
    function mark(path: string): void { root.landing = false; root.aimed = ""; root.here = path }
    function point(path: string): void { root.enter(path.slice(0, path.lastIndexOf("/")) || "/"); root.aimed = path; root.settle() }
    function go(index: int): void { if (root.files.length > 0) root.mark(root.files[Math.max(0, Math.min(root.files.length - 1, index))]) }
    function step(by: int): void { root.go(Math.max(0, root.at) + by) }
    function dice(): void { if (root.files.length > 1) root.go((Math.max(0, root.at) + 1 + Math.floor(Math.random() * (root.files.length - 1))) % root.files.length) }
    function wear(stays: bool): void {
        if (root.at < 0) return
        if (root.far(root.here)) { root.bring(root.kept[root.here], stays); return }
        Wallpapers.select(root.here, Appearance.m3colors.darkmode, root.monitor)
        root.worn(stays)
    }
    function heart(): void { if (root.at >= 0) root.love(root.here) }
    function love(path: string): void {
        const entry = root.kept[path]
        if (entry) Wallpapers.removeFavorite(entry.key)
        else Wallpapers.toggleFavorite({ key: path, path: path, title: root.nameOf(path), video: Wallpapers.isVideoFile(path) })
    }
    // One of the web is fetched to the folder of wallpapers and worn.
    property string waiting: ""
    property bool _stays: false
    function bring(entry: var, stays: bool): void {
        if (!entry || Wallhaven.fetchingKey.length > 0) return
        root.waiting = String(entry.key)
        root._stays = stays
        Wallhaven.fetch(entry, true)
    }
    Connections {
        target: Wallhaven
        enabled: root.waiting.length > 0
        function onFetched(key: string, path: string): void {
            if (key !== root.waiting) return
            root.waiting = ""
            Wallpapers.select(path, Appearance.m3colors.darkmode, root.monitor)
            root.worn(root._stays)
        }
        function onFetchFailed(key: string): void { if (key === root.waiting) { root.waiting = ""; AnsiState.told(Translation.tr("Wallpapers"), Translation.tr("Download failed")) } }
    }
    property string cameFrom: ""    // the folder just come out of
    // The name a source goes by outside: "favorites" is what has a heart.
    function kindOf(source: string): string { return source === "favorites" ? "hearts" : ["hearts", "recent", "below"].includes(source) ? source : "" }
    function show(kind: string): void { root.landing = true; root.aimed = ""; root.kind = kind }
    function enter(path: string): void {
        root.cameFrom = root.folder.startsWith(path === "/" ? path : path + "/") ? root.folder : ""
        root.show("")
        if (path !== root.folder) Wallpapers.setDirectory(path)
    }
    function leave(): void {
        if (root.kind.length > 0) { root.show(""); return }
        if (root.folder === "/") return
        root.cameFrom = root.folder
        root.show("")
        Wallpapers.navigateUp()
    }
    function back(by: int): void {
        root.cameFrom = root.folder
        root.show("")
        if (by < 0) Wallpapers.navigateBack()
        else Wallpapers.navigateForward()
    }

    function settle(): void {
        if (!(root.files?.length > 0)) return
        if (root.aimed.length > 0 && root.files.includes(root.aimed)) { const path = root.aimed; root.mark(path); root.found(path); return }
        const found = root.files.indexOf(root.here) >= 0
        if (found && !root.landing) return
        const shown = root.files.indexOf(root.onScreen)
        if (shown >= 0) root.here = root.files[shown]
        else if (!found) root.landing ? late.restart() : root.here = root.files[0]
    }
    Timer { id: late; interval: 200; onTriggered: if (root.at < 0 && root.files.length > 0) root.here = root.files[0] }
    onFilesChanged: root.settle()
    onWordsChanged: { root.landing = false; root.settle() }
    onAllChanged: if (root.open) root.ask(root.all)
    onOpenChanged: if (root.open) root.begin()
    Component.onCompleted: if (root.open) root.begin()
    function begin(): void {
        // With no folder of wallpapers the service stands on the shell's own two pictures: the one worn says where theirs are.
        const own = "/assets/wallpapers", worn = root.onScreen.slice(0, Math.max(0, root.onScreen.lastIndexOf("/")))
        if (root.folder.endsWith(own) && worn.length > 0 && !worn.endsWith(own)) Wallpapers.setDirectory(worn)
        Wallpapers.generateThumbnail("large")
        root.ask(root.all)
        root.settle()
    }
    onFolderChanged: { root.inside = []; root.holds = ({}); root.seen = ""; if (scan.at !== root.folder) scan.running = false; if (root.open) Wallpapers.generateThumbnail("large") }

    // ── What the folders hold ───────────────────────────────────────────
    property var inside: []         // the pictures of every folder below this one
    property var holds: ({})        // folder → { count, first: [three of them] }
    property string seen: ""        // the folder that was read through
    readonly property bool looking: root.wantsInside && root.seen !== root.folder
    readonly property bool wantsInside: root.open && root.folder !== "/" && (root.kind === "below" || root.curious || root.kind.length === 0 && (root.wanted.length > 0 || bare.empty))
    Timer { id: bare; property bool empty: false; readonly property bool none: root.own.length === 0; interval: 260; running: root.open && bare.none; onTriggered: bare.empty = true; onNoneChanged: if (!bare.none) bare.empty = false }
    onLookingChanged: root.look()
    function look(): void {
        if (!root.looking || scan.running) return
        scan.at = root.folder
        // Home and what is over it are only looked at from above.
        const depth = (root.home + "/").startsWith(root.base) ? "3" : "6"
        const kinds = []
        for (const extension of Wallpapers.extensions) kinds.push("-o", "-iname", "*." + extension)
        scan.command = ["timeout", "5", "find", "-L", scan.at, "-mindepth", "1", "-maxdepth", depth, "-name", ".*", "-prune", "-o", "-type", "f", "("].concat(kinds.slice(1), [")", "-print"])
        scan.running = true
    }
    Process {
        id: scan
        property string at: ""
        stdout: StdioCollector { id: found }
        // One cut short says nothing about the folder.
        onExited: (code, status) => {
            if (scan.at === root.folder && status === 0) root.read(found.text)
            Qt.callLater(root.look)
        }
    }
    function read(text: string): void {
        const holds = {}, inside = []
        for (const path of text.split("\n").sort()) {
            if (!path.startsWith(root.base)) continue
            const parts = path.slice(root.base.length).split("/")
            if (parts.length < 2) continue
            if (inside.length < 2000) inside.push(path)
            let at = root.folder === "/" ? "" : root.folder
            for (let i = 0; i < parts.length - 1; i++) {
                at += "/" + parts[i]
                const held = holds[at] ?? (holds[at] = { count: 0, first: [] })
                held.count++
                if (held.first.length < 3) held.first.push(path)
            }
        }
        root.holds = holds
        root.inside = inside
        root.seen = root.folder
    }

    // ── Small copies ────────────────────────────────────────────────────
    property var small: ({})        // picture → the address of its small copy
    property var _asked: ({})       // small copy → picture
    function ask(list: var): void {
        if (!root.copies) return
        const near = {}
        for (const path of list) if (root.far(path) && !root.small[path]) near[path] = root.still(path)
        if (Object.keys(near).length > 0) root.small = Object.assign({}, root.small, near)
        for (const path of list) {
            if (root.small[path] || root.far(path)) continue
            const copy = Wallpapers.isVideoFile(path) ? Wallpapers.videoFramePath(path) : Wallpapers.getExpectedThumbnailPath(path, "large")
            root._asked[copy] = path
            Wallpapers.requestThumbnailCheck(copy, path)
        }
    }
    // The service makes those of the folder itself; the ones inside its folders are made here, all in one go.
    property string _made: ""
    function make(path: string): void {
        if (!path.startsWith(root.base)) { Wallpapers.ensureThumbnailForPath(path, "large"); return }
        if (maker.running || root._made === root.folder || !path.slice(root.base.length).includes("/")) return
        root._made = root.folder
        maker.command = [Directories.accelPath, "thumbgen", "--size", "large", "--workers", "4", "--machine_progress", "-r", "-d", root.folder]
        maker.running = true
    }
    Process {
        id: maker
        stdout: SplitParser {
            onRead: line => {
                if (!line.startsWith("THUMB_UPDATED ")) return
                try { root.ask([JSON.parse(line.slice(14))]) } catch (e) {}
            }
        }
        onExited: root.ask(root.all)
    }
    Connections {
        target: Wallpapers
        enabled: root.open && root.copies
        function onThumbnailsChecked(found: var): void {
            const next = Object.assign({}, root.small)
            let fresh = false
            for (const copy in found) {
                const path = root._asked[copy]
                if (!path) continue
                if (found[copy]) {
                    delete root._asked[copy]
                    next[path] = FileUtils.fileUrl(copy) + (typeof found[copy] === "string" ? "#inir-" + found[copy] : "")
                    fresh = true
                } else if (Wallpapers.isVideoFile(path)) Wallpapers.ensureVideoThumbnail(path)
                else root.make(path)
            }
            if (fresh) root.small = next
        }
        function onThumbnailGeneratedFile(path: string): void { root.ask([FileUtils.trimFileProtocol(path)]) }
        function onThumbnailGenerated(directory: string): void { root.ask(root.all) }
        function onVideoFirstFramesChanged(): void { root.ask(Object.values(root._asked).filter(path => Wallpapers.videoFirstFrames[path])) }
    }
}
