pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// Every workspace and what is on it, as a tree.
Pane {
    id: root
    readonly property var spaces: Array.from(NiriService.allWorkspaces ?? []).slice()
        .filter(space => !MinimizedWindows.isStashWorkspace(space.id)).sort((a, b) => String(a.output).localeCompare(String(b.output)) || a.idx - b.idx)
    readonly property bool outputs: new Set(root.spaces.map(space => space.output)).size > 1
    readonly property var lines: root.spaces.reduce((rows, space) => {
        const windows = (NiriService.windows ?? []).filter(win => win.workspace_id === space.id && !root.away.includes(win))
        if (windows.length === 0 && !space.is_active && !space.name) return rows
        rows.push({ space, count: windows.length })
        windows.forEach((win, i) => rows.push({ win, last: i === windows.length - 1 }))
        return rows
    }, []).concat(root.away.length === 0 ? [] : [{ store: true, count: root.away.length }].concat(root.away.map((win, i) => ({ win, away: true, last: i === root.away.length - 1 }))))
    readonly property var away: Array.from(MinimizedWindows.minimizedIds ?? []).map(id => (NiriService.windows ?? []).find(win => win.id === id)).filter(win => win)
    status: String((NiriService.windows ?? []).length)
    wants: Math.max(3, root.lines.length)
    drawing: "window"
    empty: root.lines.length === 0 ? Translation.tr("No windows") : ""
    hints: "⏎ " + Translation.tr("Go") + "  m " + Translation.tr("Minimize") + "  x " + Translation.tr("Close") + "  1-9 " + Translation.tr("Workspace")

    Component.onCompleted: {
        const at = root.lines.findIndex(line => line.win?.is_focused)
        if (at >= 0) list.currentIndex = at
    }
    function use(line: var): void {
        if (line?.win) MinimizedWindows.reach(line.win.id)
        else if (line?.space) NiriService.switchToWorkspaceById(line.space.id)
        else return
        root.done()
    }
    function shut(line: var): void { if (line?.win) NiriService.closeWindow(line.win.id) }
    function key(event: var): bool {
        if (event.key === Qt.Key_X || event.key === Qt.Key_Delete) { root.shut(root.lines[list.currentIndex]); return true }
        if (event.key === Qt.Key_M) { const line = root.lines[list.currentIndex]; if (line?.away) MinimizedWindows.restoreOriginal(line.win.id); else if (line?.win) MinimizedWindows.minimize(line.win.id); return true }
        if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
            root.use(root.lines.filter(line => line.space)[event.key - Qt.Key_1])
            return true
        }
        return list.key(event)
    }
    TList {
        id: list
        anchors.fill: parent
        active: root.active
        total: root.lines.length
        onUsed: index => root.use(root.lines[index])
        onMiddle: index => root.shut(root.lines[index])
        delegate: TRow {
            id: row
            readonly property var line: root.lines[index] ?? ({})
            readonly property var win: line.win ?? null
            readonly property var space: line.space ?? null
            lead: win ? (line.last ? "└─" : "├─") : line.store ? "[_]" : space?.is_active ? "(*)" : "( )"
            leadTone: space?.is_active ? Tui.accent : Tui.line
            words: line.store ? Tui.say(Translation.tr("Minimized")) : space ? String(space.name || space.idx) + (root.outputs ? "  " + space.output : "") : AppSearch.appName(win?.app_id ?? "") + "  " + (win?.title ?? "")
            strong: space !== null || (line.store ?? false) || (win?.is_focused ?? false)
            tone: line.store || line.away ? Tui.dim : space ? (space.is_active ? Tui.accent : Tui.fg) : win?.is_focused ? Tui.fg : win?.is_urgent ? Tui.yellow : Tui.soft
            end: space || line.store ? (line.count > 0 ? String(line.count) : "") : win?.is_focused ? "*" : ""
            endTone: win ? Tui.accent : Tui.dim
        }
    }
}
