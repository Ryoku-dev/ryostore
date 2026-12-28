pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.services.deferred
import inir.modules.ansi.style

// The shortcuts of the compositor as a page of the manual: found by what they do or by their keys.
Pane {
    id: root
    readonly property string words: find.text.trim().toLowerCase()
    readonly property var lines: {
        const out = []
        for (const group of Array.from(NiriKeybinds.keybinds?.children ?? [])) {
            const title = Translation.tr(String(group.name ?? ""))
            const rows = []
            for (const part of Array.from(group.children ?? [])) for (const bind of Array.from(part.keybinds ?? [])) {
                const keys = Array.from(bind.mods ?? []).concat([bind.key]).filter(key => String(key ?? "").length > 0).join("+")
                const does = Translation.tr(String(bind.comment ?? ""))
                if (does.length > 0 && root.words.split(/\s+/).every(word => (title + " " + does + " " + keys).toLowerCase().includes(word))) rows.push({ keys: keys, does: does })
            }
            if (rows.length > 0) out.push({ head: title }, ...rows, { gap: true })
        }
        return out.slice(0, -1)
    }
    readonly property int keyCols: Math.min(Math.floor(root.cols * 0.42), root.lines.reduce((most, line) => Math.max(most, line.keys?.length ?? 0), 0) + 1)
    readonly property int count: root.lines.filter(line => line.keys).length
    status: root.count > 0 ? String(root.count) : ""
    hints: "/ " + Translation.tr("Search") + "  e " + Translation.tr("Edit")
    drawing: "ghost"
    empty: root.lines.length === 0 ? Translation.tr("Nothing like that") : ""
    function key(event: var): bool {
        if (find.input.activeFocus) return false
        if (event.text === "/") { find.input.forceActiveFocus(); return true }
        if (event.key === Qt.Key_E) { GlobalStates.openSettingsAt("shortcuts", undefined); root.done(); return true }
        return list.key(event)
    }
    TField {
        id: find
        width: root.width
        prompt: "/ "
        placeholder: Translation.tr("Search")
        onStepped: by => { root.letGo(); list.step(by) }
        onEntered: root.letGo()
        Keys.onEscapePressed: event => { if (find.text.length > 0) find.clear(); else event.accepted = false; root.letGo() }
    }
    TList {
        id: list
        y: Tui.ch * 2
        width: root.width
        height: parent.height - y
        active: root.active && !find.input.activeFocus
        total: root.lines.length
        passes: index => !root.lines[index]?.keys
        // The first row is a head.
        onCountChanged: list.currentIndex = Math.min(1, Math.max(0, list.count - 1))
        delegate: TRow {
            id: row
            readonly property var line: root.lines[index] ?? ({})
            enabled: Boolean(row.line.keys)
            words: row.line.head ?? ""
            label: true
            tone: Tui.accent
            strong: true
            TText { parent: row; visible: Boolean(row.line.keys); x: Tui.cw; width: root.keyCols * Tui.cw; say: row.line.keys ?? ""; color: Tui.fg; font.bold: true }
            TText { parent: row; visible: Boolean(row.line.keys); x: (root.keyCols + 2) * Tui.cw; width: Math.max(0, row.width - x - Tui.cw); say: row.line.does ?? ""; color: row.lit ? Tui.fg : Tui.soft }
        }
    }
}
