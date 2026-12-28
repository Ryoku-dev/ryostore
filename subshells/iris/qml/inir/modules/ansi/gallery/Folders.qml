pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style

// Where to look: the ones kept, the usual places and the folders of this one, with how many pictures each holds and three
// of the marked one. The words on the line find a folder however deep it is; a path written there is completed.
Item {
    id: root
    property var shelf: null
    property string text: ""        // what is on the line
    property bool open: false
    property bool samples: true
    signal went(bool stays)         // somewhere else now
    signal wrote(string text)       // the line, completed

    readonly property bool pathy: root.shelf?.pathy(root.text) ?? false
    readonly property var typed: {
        if (!root.pathy) return { parent: "", rest: "" }
        const cut = root.text.lastIndexOf("/")
        return cut < 0 ? { parent: root.shelf.home, rest: "" } : { parent: root.shelf.whole(root.text.slice(0, cut + 1)), rest: root.text.slice(cut + 1) }
    }
    // A reader for each folder: one sent elsewhere while it reads stays empty, and a pasted path does just that.
    Variants {
        id: readers
        model: root.open && root.pathy ? [root.typed.parent] : []
        FolderListModel {
            required property string modelData
            folder: FileUtils.fileUrl(modelData)
            showDirsFirst: true
            showHidden: root.typed.rest.startsWith(".")
            nameFilters: Wallpapers.extensions.map(extension => "*." + extension)
            caseSensitive: false
            sortField: FolderListModel.Name
            sortCaseSensitive: false
        }
    }
    readonly property var listing: readers.instances[0] ?? null
    readonly property bool reading: root.pathy && root.listing?.status !== FolderListModel.Ready
    // Folders first, the ones that begin like that before the rest; a picture only by how it begins.
    readonly property var names: {
        const others = [], begins = [], pictures = [], rest = root.typed.rest.toLowerCase()
        for (let i = 0; i < (root.listing?.count ?? 0); i++) {
            const name = String(root.listing.get(i, "fileName") ?? ""), low = name.toLowerCase()
            if (!root.listing.get(i, "fileIsDir")) { if (rest.length > 0 && pictures.length < 40 && low.startsWith(rest)) pictures.push({ name: name, picture: true }) }
            else if (low.startsWith(rest)) begins.push({ name: name })
            else if (low.includes(rest)) others.push({ name: name })
        }
        return begins.concat(others, pictures)
    }
    // Enter pressed before the folder was read waits for it.
    property bool due: false
    onReadingChanged: if (!root.reading && root.due) Qt.callLater(root.arrive)
    function arrive(): void { if (root.due) { root.due = false; root.use(root.here, false) } }

    // The end of a path says more than its beginning.
    function shorter(path: string): string {
        const most = Math.floor(Tui.cols(root.width) / 2)
        if (path.length <= most) return path
        const kept = path.slice(path.length - most + 1), cut = kept.indexOf("/")
        return "…" + (cut >= 0 ? kept.slice(cut) : kept)
    }
    readonly property var places: {
        const list = Array.from(Wallpapers.places ?? []).map(place => ({ label: place.label, path: place.path, end: root.shorter(root.shelf.tilde(place.path)) }))
        const worn = root.shelf.onScreen.slice(0, Math.max(0, root.shelf.onScreen.lastIndexOf("/")))
        // The one on screen may live somewhere else.
        if (worn.length > 0 && !worn.endsWith("/assets/wallpapers") && !list.some(place => place.path === worn)) list.unshift({ label: Translation.tr("In use"), path: worn, end: root.shorter(root.shelf.tilde(worn)) })
        return list
    }
    readonly property var rows: {
        const shelf = root.shelf
        if (!shelf || !root.open) return []
        const held = path => shelf.holds[path]?.count ? String(shelf.holds[path].count) : shelf.seen === shelf.folder ? "-" : ""
        if (root.pathy) {
            const up = root.typed.parent === "/" ? "/" : root.typed.parent + "/"
            return (root.typed.rest.length === 0 ? [{ path: root.typed.parent, raw: shelf.tilde(root.typed.parent) }] : []).concat(root.names.map(found => ({ path: up + found.name, raw: found.name + (found.picture ? "" : "/"), picture: found.picture === true })))
        }
        const deep = path => ({ path: path, raw: shelf.labelOf(path) + "/", end: held(path) })
        if (shelf.wanted.length > 0) {
            const known = shelf.folders.concat(Object.keys(shelf.holds).filter(path => !shelf.folders.includes(path)))
            return known.filter(path => shelf.fits(shelf.labelOf(path))).map(deep).concat(root.places.filter(place => shelf.fits(place.label + " " + place.end)))
        }
        const kept = [{ kind: "hearts", label: Translation.tr("Favorites"), end: String(shelf.hearts.length) }, { kind: "recent", label: Translation.tr("Recent"), end: String(shelf.recent.length) }].filter(row => row.end !== "0")
        return [{ head: true, label: Translation.tr("Places") }].concat(kept, root.places, [{ head: true, raw: shelf.tilde(shelf.folder) }])
            .concat(shelf.folder === "/" ? [] : [{ up: true, raw: "../", path: shelf.folder.slice(0, shelf.folder.lastIndexOf("/")) || "/" }])
            .concat(shelf.inside.length > 0 ? [{ kind: "below", label: Translation.tr("Everything inside"), end: String(shelf.inside.length + shelf.own.length) }] : [])
            .concat(shelf.folders.map(deep))
    }
    readonly property var here: root.rows[list.currentIndex] ?? null
    readonly property string herePath: root.here?.path ?? ""

    // The cursor starts on the folder just left, or on the first one there is.
    property bool moved: false
    function land(): void {
        if (root.moved || root.rows.length === 0) return
        const plain = !root.pathy && root.shelf.wanted.length === 0
        const left = plain ? root.rows.findIndex(row => row.path !== undefined && !row.head && row.path === root.shelf.cameFrom && row.raw) : -1
        const up = plain ? root.rows.findIndex(row => row.up) : -1
        const first = plain ? root.rows.findIndex((row, i) => i > up && row.raw && row.path && !row.head) : 0
        list.currentIndex = left >= 0 ? left : first >= 0 ? first : Math.max(0, up)
    }
    onRowsChanged: root.land()
    onTextChanged: { root.due = false; root.moved = false; root.land() }
    onOpenChanged: if (root.open) { root.moved = false; Wallpapers.checkPlaces(); root.land() }
    Connections { target: root.shelf; function onFolderChanged(): void { root.moved = false } }

    function use(row: var, stays: bool): void {
        if (!row || row.head) return
        root.moved = false
        // With nothing further in, the pictures are next.
        const shelf = root.shelf
        if (row.picture) {
            shelf.point(row.path)
            root.went(false)
            return
        }
        const last = row.kind !== undefined || !row.up && shelf.seen === shelf.folder && row.path.startsWith(shelf.base) && !Object.keys(shelf.holds).some(path => path.startsWith(row.path + "/"))
        if (row.up) shelf.leave()
        else if (row.kind) shelf.show(row.kind)
        else shelf.enter(row.path)
        root.went(stays && !last)
    }
    function complete(): void { if (root.herePath.length > 0) root.wrote(root.herePath === "/" ? "/" : root.shelf.tilde(root.herePath) + (root.here.picture ? "" : "/")) }
    // The marked one, or this one when the mark is on no folder of its own.
    readonly property string pinnable: root.here?.path && !root.here.up && !root.here.picture ? root.here.path : root.shelf?.folder ?? ""
    function pin(): void { if (root.pinnable !== "/") Wallpapers.togglePinnedFolder(root.pinnable) }
    readonly property bool pinned: Wallpapers.folderPinned(root.pinnable)
    function key(event: var): bool {
        const page = Math.max(1, Tui.rows(list.height) - 1)
        const by = ({ [Qt.Key_Down]: 1, [Qt.Key_Up]: -1, [Qt.Key_PageDown]: page, [Qt.Key_PageUp]: -page })[event.key]
        if (by !== undefined) { root.moved = true; list.step(by); return true }
        switch (event.key) {
        case Qt.Key_Return: case Qt.Key_Enter: if (root.reading) root.due = true; else root.use(root.here, false); return true
        case Qt.Key_Right: if (root.pathy) root.complete(); else root.use(root.here, true); return true
        case Qt.Key_Left: if (root.text.length > 0) return false; root.shelf.leave(); return true
        }
        return false
    }

    property int room: Tui.rows(root.height)    // rows it can have
    readonly property int wants: Math.min(root.room, Math.max(4, root.rows.length) + (root.sampleRows > 0 ? root.sampleRows + 1 : 0))
    readonly property int sampleRows: root.samples && root.room >= Math.min(22, Math.max(4, root.rows.length) + 6) ? 5 : 0
    TList {
        id: list
        width: root.width
        height: (Tui.rows(root.height) - (root.sampleRows > 0 ? root.sampleRows + 1 : 0)) * Tui.ch
        active: root.open
        total: root.rows.length
        passes: index => root.rows[index]?.head === true
        onUsed: index => root.use(root.rows[index], true)
        delegate: TRow {
            id: row
            readonly property var line: root.rows[index] ?? ({})
            readonly property bool head: line.head === true
            enabled: !head
            label: line.raw === undefined
            words: line.raw ?? line.label ?? ""
            indent: 0
            lead: head ? "" : line.kind === "hearts" ? "♥" : line.kind === "recent" ? "↶" : line.kind === "below" ? "*" : " "
            tone: head ? Tui.dim : line.raw !== undefined && !line.picture ? Tui.blue : Tui.fg
            strong: !head && line.raw !== undefined && !line.picture
            end: line.end ?? ""
        }
    }
    TText {
        anchors.fill: list
        horizontalAlignment: Text.AlignHCenter
        topPadding: Tui.ch * 2
        visible: root.open && root.rows.length === 0 && !root.reading && !(root.shelf?.looking ?? false)
        label: true
        say: Translation.tr("Nothing like that")
        color: Tui.dim
    }

    // ── Three of the marked one ─────────────────────────────────────────
    Timer { id: rest; property string path: ""; interval: 140; onTriggered: rest.path = root.herePath }
    onHerePathChanged: rest.restart()
    FolderListModel {
        id: peek
        folder: root.open && root.sampleRows > 0 && rest.path.length > 0 && !root.here?.picture ? FileUtils.fileUrl(rest.path) : ""
        showDirs: false
        nameFilters: Wallpapers.extensions.map(extension => "*." + extension)
        caseSensitive: false
        sortField: FolderListModel.Time
    }
    readonly property var three: {
        if (!root.here || root.here.head || !root.here.kind && rest.path !== root.herePath) return []
        const kind = root.here.kind
        if (kind) return (kind === "hearts" ? root.shelf.hearts : kind === "recent" ? root.shelf.recent : root.shelf.inside).slice(0, 3)
        if (root.here.picture) return [root.herePath]
        const own = []
        for (let i = 0; i < Math.min(3, peek.count); i++) own.push(String(peek.get(i, "filePath")))
        return own.length > 0 ? own : root.shelf.holds[rest.path]?.first ?? []
    }
    Row {
        y: list.height + Tui.ch
        visible: root.sampleRows > 0
        spacing: Tui.cw
        readonly property int cells: Math.floor((Tui.cols(root.width) - 2) / 3)
        Repeater {
            model: root.sampleRows > 0 ? root.three : []
            TPicture {
                required property string modelData
                width: parent.cells * Tui.cw
                height: root.sampleRows * Tui.ch
                source: root.shelf.small[modelData] ?? root.shelf.still(modelData)
                most: 480
                clear: true
                answers: false
            }
        }
    }
}
