pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.ansi.style

// What the system can update and, by typing, every package it can install. The one who does it is a terminal that asks first.
Pane {
    id: root
    readonly property bool finding: find.text.trim().length > 0
    readonly property var lines: root.finding ? Array.from(PackageSearch.results ?? []) : Array.from(Updates.pending)
    readonly property var here: root.finding ? root.lines[list.currentIndex] ?? null : null
    readonly property bool busy: root.finding ? PackageSearch.searching : Updates.checking && root.lines.length === 0
    readonly property bool told: root.rows >= 9
    status: root.busy ? Translation.tr("Searching…") : root.lines.length === 0 ? "" : root.finding ? String(root.lines.length) : Translation.tr("Updates") + " " + root.lines.length
    hints: (root.here ? "⏎ " + (root.here.installed ? Translation.tr("Remove") : Translation.tr("Install")) + "  " : "") + (root.finding || root.lines.length > 0 ? "^u " + Translation.tr("Update all") : "")
    Component.onCompleted: Updates.ask()
    onActiveChanged: if (root.active) find.input.forceActiveFocus()
    Component.onDestruction: PackageSearch.clear()
    function use(item: var): void {
        if (!item) return
        // One package alone is not updated: a system updated in part is a broken one.
        if (!root.finding) { root.updateAll(); return }
        if (item.installed) PackageSearch.removePackage(item.name)
        else PackageSearch.installPackage(item.name, item.isAur)
        root.done()
    }
    function updateAll(): void { PackageSearch.runConfiguredUpdate(); root.done() }
    function key(event: var): bool {
        if (event.modifiers & Qt.ControlModifier) {
            if (event.key !== Qt.Key_U) return false
            root.updateAll()
            return true
        }
        if ([Qt.Key_Down, Qt.Key_Up, Qt.Key_PageDown, Qt.Key_PageUp, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) return list.key(event)
        if (event.text.length > 0 && event.text >= " ") { find.input.forceActiveFocus(); find.input.insert(find.input.length, event.text); return true }
        return false
    }
    TField {
        id: find
        width: parent.width
        placeholder: Translation.tr("Search packages")
        onTextChanged: { PackageSearch.search(text); list.begin() }
        onEntered: if (root.finding) root.use(root.here)
        onStepped: by => list.step(by)
        input.Keys.onPressed: event => { if (event.modifiers & Qt.ControlModifier && event.key === Qt.Key_U || event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) event.accepted = root.key(event) }
    }
    TList {
        id: list
        y: Tui.ch * 2
        width: parent.width
        height: parent.height - y - (root.told ? Tui.ch * 3 : 0)
        active: root.active
        total: root.lines.length
        onUsed: index => root.use(root.lines[index])
        delegate: TRow {
            readonly property var item: root.lines[index] ?? null
            lead: !root.finding ? " ↑ " : item?.installed ? "[x]" : "[ ]"
            leadTone: !root.finding || item?.installed ? Tui.accent : Tui.dim
            words: item?.name ?? ""
            strong: item?.installed ?? false
            end: !item ? "" : !root.finding ? (item.from ? item.from + " → " : "") + item.to : item.version + "  " + item.repo
        }
    }
    TEmpty {
        anchors.centerIn: list
        visible: root.lines.length === 0
        cols: root.cols
        rows: Tui.rows(list.height)
        say: root.busy ? Translation.tr("Searching…") : root.finding ? Translation.tr("Nothing like that") : Updates.known ? Translation.tr("Up to date") : Translation.tr("Write the name of a program")
        drawing: root.busy ? "" : root.finding ? "ghost" : Updates.known ? "check" : "box"
    }
    TText {
        visible: root.told && root.here !== null
        y: parent.height - Tui.ch * 2
        width: parent.width
        height: Tui.ch * 2
        wrapMode: Text.Wrap
        maximumLineCount: 2
        say: root.here?.description ?? ""
        color: Tui.soft
    }
}
