pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state
import inir.modules.ansi.gallery

// The folder on the left; on the right the picture under the cursor, written in cells until it is looked at. The line over
// both is a prompt, as in the galleries: words find a picture or a folder, a path goes there, Tab opens the folders.
Pane {
    id: root
    readonly property var lines: {
        const inside = shelf.kind.length > 0
        const known = inside ? [] : shelf.wanted.length === 0 ? shelf.folders : shelf.folders.concat(Object.keys(shelf.holds).filter(path => !shelf.folders.includes(path)))
        return [{ up: true }].concat(known.filter(path => shelf.fits(shelf.labelOf(path))).map(path => ({ folder: true, path: path })))
            .concat(shelf.files.map(path => ({ path: path })))
    }
    readonly property Item pictures: shelf
    readonly property var here: root.lines[list.currentIndex] ?? null
    readonly property string picture: root.here && !root.here.folder && root.here.path ? root.here.path : ""
    property string shown: Wallpapers.effectiveWallpaperPath
    readonly property int listCols: Math.max(24, Math.min(40, Math.floor(root.cols * 0.34)))
    title: ""
    status: String(shelf.files.length)
    rawStatus: true
    pressable: true
    hints: root.drawer ? "⏎ " + Translation.tr("Open") + "  " + (root.pathy ? "⇥ " + Translation.tr("Complete the path") : "^p " + (folders.pinned ? Translation.tr("Unpin") : Translation.tr("Pin"))) + "  esc " + Translation.tr("Close")
        : "⏎ " + (root.picture.length > 0 ? Translation.tr("Wear") : Translation.tr("Open")) + (root.beside ? "" : "  ⇥ " + Translation.tr("Folders")) + "  ^f " + (shelf.hearted(root.picture) ? "-" : "+") + "♥  ^h ♥ " + Translation.tr("Favorites") + (AnsiState.webOffered ? "  ^w " + Translation.tr("Web") : "") + "  ^r " + Translation.tr("Random") + "  ^d " + Translation.tr("Dark or light") + "  ^s " + Translation.tr("Style")
    function hinted(words: string): void {
        const key = words.split(" ")[0]
        if (key === "⏎") root.drawer ? folders.use(folders.here, false) : root.use(root.here)
        else if (key === "⇥") root.tab()
        else if (key === "esc") root.away()
        else root.control(key[1])
    }

    Shelf { id: shelf; open: root.live; copies: false; output: AnsiState.output; curious: !root.desk }

    // ── The folders ─────────────────────────────────────────────────────
    property bool asked: false
    readonly property bool pathy: shelf.pathy(find.text)
    readonly property bool drawer: root.asked || root.pathy
    function wrote(text: string): void {
        shelf.words = shelf.pathy(text) ? "" : text
        if (!root.pathy) { root._begun = false; root.aim() }
    }
    function write(text: string): void { find.text = text; root.wrote(text) }
    function tab(): void { if (root.pathy) folders.complete(); else root.asked = !root.asked }
    // True while there was something of its own to close.
    function away(): bool {
        if (find.text.length === 0 && !root.asked) return false
        if (find.text.length > 0) root.write("")
        else root.asked = false
        return true
    }

    function use(line: var): void {
        if (!line) return
        if (line.path && !line.folder) { shelf.mark(line.path); shelf.wear(true); return }
        root.write("")
        if (line.up) shelf.leave()
        else shelf.enter(line.path)
        root._begun = false
        root.aim()
    }
    // On the folder just left, or on the first thing there is to open or wear.
    function start(): int {
        const left = shelf.wanted.length > 0 ? -1 : root.lines.findIndex(line => line.folder && line.path === shelf.cameFrom)
        return left >= 0 ? left : Math.max(0, root.lines.findIndex(line => line.path !== undefined))
    }
    // A folder shows the first of what it holds.
    readonly property string look: root.picture || shelf.holds[(root.drawer ? folders.herePath : root.here?.path) ?? ""]?.first[0] || ""
    onLookChanged: if (root.look.length > 0) wait.restart()
    Timer { id: wait; interval: 90; onTriggered: { if (root.look.length === 0) return; root.shown = root.look; settled.steady = false; settled.restart() } }
    // The cells clear into the picture once the cursor rests.
    Timer { id: settled; property bool steady: false; interval: 420; running: true; onTriggered: steady = true }
    Connections {
        target: shelf
        function onFolderChanged(): void { root._begun = false; Qt.callLater(root.aim) }
        function onKindChanged(): void { root._begun = false; Qt.callLater(root.aim) }
        function onFound(path: string): void { Qt.callLater(() => { root._aimed = true; list.currentIndex = Math.max(0, root.lines.findIndex(line => line.path === path)) }) }
    }
    onLinesChanged: root.aim()
    property bool _aimed: false     // a hand chose since it opened
    property bool _begun: false     // the cursor stands somewhere of this folder
    property int _put: -1           // where it was put: until a hand moves it, it follows what is read
    function aim(): void {
        const worn = root._aimed ? -1 : root.lines.findIndex(line => line.path === Wallpapers.effectiveWallpaperPath)
        if (worn >= 0) { root._aimed = true; root._begun = true; list.currentIndex = worn }
        else if (!root._begun || list.currentIndex === root._put) { root._begun = true; root._put = root.start(); list.currentIndex = root._put }
    }
    function take(): void {
        const asked = AnsiState.asked
        if (!asked || AnsiState.view === "gallery") return
        AnsiState.asked = null
        shelf.show(shelf.kindOf(asked.source))
        root.write(asked.words)
    }
    Connections { target: AnsiState; enabled: AnsiState.isOpen("wallpapers"); function onAskedChanged(): void { Qt.callLater(root.take) } }
    Component.onCompleted: { root.take(); root.aim() }
    onActiveChanged: { if (root.active) find.input.forceActiveFocus(); else if (find.input.activeFocus) root.letGo() }
    function control(letter: string): bool {
        if (letter === "w") { AnsiState.browseWeb(); return true }
        if (letter === "h") { sources.flip("hearts"); return true }
        if (letter === "s") { AnsiState.wearGallery(AnsiState.galleries[1]); return true }
        if (letter === "d") { MaterialThemeLoader.setDarkMode(!Appearance.m3colors.darkmode); return true }
        switch (letter) {
        case "f": if (root.picture.length > 0) shelf.love(root.picture); return true
        case "r": if (shelf.files.length > 0) list.currentIndex = root.lines.length - shelf.files.length + Math.floor(Math.random() * shelf.files.length); return true
        case "p": if (root.drawer) folders.pin(); return root.drawer
        }
        return false
    }
    function key(event: var): bool {
        root._aimed = true
        const ctrl = event.modifiers & Qt.ControlModifier
        if (event.key === Qt.Key_Escape) return root.away()
        if (ctrl && event.key >= Qt.Key_A && event.key <= Qt.Key_Z && root.control(String.fromCharCode(event.key).toLowerCase())) return true
        if (ctrl && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)) { sources.turn(event.key === Qt.Key_Backtab ? -1 : 1); return true }
        if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) { if (root.beside && !root.pathy) return false; root.tab(); return true }
        if (event.modifiers & Qt.AltModifier) switch (event.key) {
        case Qt.Key_Up: shelf.leave(); return true
        case Qt.Key_Left: shelf.back(-1); return true
        case Qt.Key_Right: shelf.back(1); return true
        }
        if (ctrl) return false
        if (event.key === Qt.Key_Backspace && find.text.length === 0) { shelf.leave(); return true }
        if (root.drawer) { if (folders.key(event)) return true }
        else if (find.text.length === 0 && event.key === Qt.Key_Right && !root.picture) { root.use(root.here); return true }
        else if (find.text.length === 0 && event.key === Qt.Key_Left) { shelf.leave(); return true }
        else if ([Qt.Key_Down, Qt.Key_Up, Qt.Key_PageDown, Qt.Key_PageUp, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) return list.key(event)
        if (!find.input.activeFocus && event.text.length > 0 && event.text >= " ") { find.input.forceActiveFocus(); find.input.insert(find.input.length, event.text); root.wrote(find.text); return true }
        return false
    }

    Item {
        anchors.fill: parent
        Where {
            id: where
            shelf: root.pictures
            most: Math.floor(root.cols * 0.4)
            visible: !root.pathy && root.cols >= 48
            onAsked: root.asked = !root.asked
            onPicked: path => shelf.enter(path)
        }
        TField {
            id: find
            x: where.visible ? where.width + Tui.cw : 0
            width: parent.width - x
            placeholder: Translation.tr("Search in %1, or type a path").arg(shelf.title)
            onEdited: text => { root._aimed = true; root.wrote(text) }
            input.Keys.forwardTo: [hands]
            Item { id: hands; Keys.onPressed: event => event.accepted = root.key(event) }
        }
        Sources { id: sources; y: Tui.ch; shelf: root.pictures; brief: root.cols < 60 }
        TList {
            id: list
            y: Tui.ch * 3
            width: root.listCols * Tui.cw
            height: parent.height - y
            visible: !root.drawer
            active: root.active
            total: root.lines.length
            onUsed: index => { root._aimed = true; root.use(root.lines[index]) }
            delegate: TRow {
                readonly property var line: root.lines[index] ?? ({})
                readonly property bool worn: line.path !== undefined && line.path === Wallpapers.effectiveWallpaperPath
                words: line.up ? "../" : line.folder ? shelf.labelOf(line.path) + "/" : shelf.nameOf(line.path ?? "")
                tone: worn ? Tui.accent : line.folder || line.up ? Tui.blue : Tui.fg
                strong: worn || (line.folder ?? false)
                end: worn ? "*" : !line.folder ? "" : shelf.holds[line.path] ? String(shelf.holds[line.path].count) : shelf.seen === shelf.folder ? "-" : ""
                endTone: worn ? Tui.accent : Tui.dim
            }
        }
        Folders {
            id: folders
            y: Tui.ch * 3
            width: root.listCols * Tui.cw
            height: parent.height - y
            visible: root.drawer
            shelf: root.pictures
            open: root.drawer
            text: find.text
            onWent: stays => { root.write(""); root.asked = stays }
            onWrote: text => root.write(text)
        }
        TPicture {
            x: (root.listCols + 2) * Tui.cw
            y: Tui.ch * 2
            width: root.width - x
            height: (root.rows - 4) * Tui.ch
            source: root.shown.length > 0 ? shelf.still(root.shown) : ""
            clear: settled.steady
        }
        TText {
            x: (root.listCols + 2) * Tui.cw
            y: (root.rows - 1) * Tui.ch
            width: root.width - x - Tui.cw * 22
            say: shelf.labelOf(root.shown)
            color: Tui.soft
        }
        TButton {
            anchors.right: parent.right
            y: (root.rows - 1) * Tui.ch
            focusable: false
            enabled: root.picture.length > 0 && root.picture !== Wallpapers.effectiveWallpaperPath
            label: root.picture === Wallpapers.effectiveWallpaperPath ? Translation.tr("Worn") : Translation.tr("Wear it")
            onClicked: root.use(root.here)
        }
    }
}
