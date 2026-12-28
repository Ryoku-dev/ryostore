pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style

// What was copied, found by typing, with the whole of it beside the list.
Pane {
    id: root
    readonly property bool wide: root.cols >= 62
    readonly property int listCols: root.wide ? Math.floor(root.cols * 0.46) : root.cols
    readonly property string words: find.text.trim()
    readonly property var lines: (Cliphist.pinned ?? []).filter(text => root.words.length === 0 || String(text).toLowerCase().includes(root.words.toLowerCase())).map(text => ({ pinned: true, text: String(text) }))
        .concat((root.words.length > 0 ? Cliphist.fuzzyQuery(root.words) : Cliphist.entries).filter(entry => Cliphist.pinnedTextFor(entry).length === 0).slice(0, 300).map(entry => ({ pinned: false, entry, image: Cliphist.entryIsImage(entry) })))
    readonly property var here: root.lines[list.currentIndex] ?? null
    status: root.lines.length > 0 ? String(root.lines.length) : ""
    hints: "⏎ " + Translation.tr("Copy") + "  ^p " + Translation.tr("Pin") + "  ^x " + Translation.tr("Delete")
    Component.onCompleted: Cliphist.refresh()

    function shown(line: var): string { return !line ? "" : line.pinned ? line.text.replace(/\s+/g, " ") : line.image ? "[ " + StringUtils.cleanCliphistEntry(line.entry).replace(/^\[\[\s*binary data\s*|\s*\]\]$/g, "") + " ]" : StringUtils.cleanCliphistEntry(line.entry).replace(/\s+/g, " ") }
    function use(line: var): void {
        if (!line) return
        if (line.pinned) Quickshell.clipboardText = line.text
        else Cliphist.copy(line.entry)
        root.done()
    }
    function pin(line: var): void {
        if (!line) return
        if (line.pinned) Cliphist.unpin(line.text)
        else if (Cliphist.isPinnable(line.entry)) Cliphist.pinEntry(line.entry)
    }
    function drop(line: var): void { if (line && !line.pinned) Cliphist.deleteEntry(line.entry); else if (line) Cliphist.unpin(line.text) }
    // The keys write in the search; what moves or acts goes to the list.
    onActiveChanged: if (root.active) find.input.forceActiveFocus()
    function key(event: var): bool {
        if (event.modifiers & Qt.ControlModifier) {
            if (event.key === Qt.Key_P) { root.pin(root.here); return true }
            if (event.key === Qt.Key_X) { root.drop(root.here); return true }
            if (event.key === Qt.Key_J || event.key === Qt.Key_N) { list.step(1); return true }
            if (event.key === Qt.Key_K) { list.step(-1); return true }
            return false
        }
        if ([Qt.Key_Down, Qt.Key_Up, Qt.Key_PageDown, Qt.Key_PageUp, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) return list.key(event)
        if (event.text.length > 0 && event.text >= " ") { find.input.forceActiveFocus(); find.input.insert(find.input.length, event.text); return true }
        return false
    }

    TField {
        id: find
        width: root.listCols * Tui.cw
        placeholder: Translation.tr("Search what you copied")
        onEdited: list.begin()
        onEntered: root.use(root.here)
        onStepped: by => list.step(by)
        input.Keys.onPressed: event => {
            if (event.modifiers & Qt.ControlModifier || event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) event.accepted = root.key(event)
        }
    }
    TList {
        id: list
        y: Tui.ch * 2
        width: root.listCols * Tui.cw
        height: parent.height - y
        active: root.active
        total: root.lines.length
        onUsed: index => root.use(root.lines[index])
        onMiddle: index => root.drop(root.lines[index])
        delegate: TRow {
            readonly property var line: root.lines[index] ?? null
            words: root.shown(line)
            lead: line?.pinned ? "^" : ""
            leadTone: Tui.accent
            tone: line?.image ? Tui.magenta : Tui.soft
        }
    }
    TEmpty { anchors.centerIn: list; visible: root.lines.length === 0; cols: root.listCols; rows: Tui.rows(list.height); say: root.words.length > 0 ? Translation.tr("Nothing like that") : Translation.tr("Nothing copied yet"); drawing: root.words.length > 0 ? "ghost" : "clipboard" }
    Rectangle { visible: root.wide; x: root.listCols * Tui.cw + Math.floor(Tui.cw / 2); width: 1; height: parent.height; color: Tui.line }
    Item {
        id: preview
        visible: root.wide
        x: (root.listCols + 2) * Tui.cw
        width: root.width - x
        height: parent.height
        readonly property string entry: root.here && !root.here.pinned ? root.here.entry : ""
        readonly property string file: root.here?.image ? Directories.cliphistDecode + "/" + Cliphist.entryId(preview.entry) : ""
        property string picture: ""
        property string text: ""
        onEntryChanged: { preview.picture = ""; preview.text = ""; if (preview.entry.length > 0) wait.restart() }
        Timer {
            id: wait
            interval: 60
            onTriggered: { decode.file = preview.file; decode.exec(preview.file.length > 0 ? Cliphist.cacheArgs(preview.entry, preview.file) : Cliphist.decodeArgs(preview.entry).concat(["20000"])) }
        }
        Process {
            id: decode
            property string file: ""
            stdout: StdioCollector { onStreamFinished: if (decode.file.length === 0) preview.text = text }
            onExited: code => { if (code === 0 && decode.file.length > 0 && decode.file === preview.file) preview.picture = "file://" + decode.file }
        }
        TPicture {
            visible: preview.picture.length > 0
            width: parent.width
            height: Math.min(parent.height, Math.round(width * 0.62 / Tui.ch) * Tui.ch)
            source: preview.picture
            clear: true
        }
        TText {
            visible: !root.here?.image
            anchors.fill: parent
            say: root.here?.pinned ? root.here.text : preview.text
            wrapMode: Text.Wrap
            maximumLineCount: Math.max(1, root.rows)
        }
    }
}
