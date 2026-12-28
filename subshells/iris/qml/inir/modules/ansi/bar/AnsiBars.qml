pragma Singleton

import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.ansi.style

// Where the status lines stand and the room they take, for them and for whatever opens beside them.
Singleton {
    id: root
    // What just moved, told on the line itself: { output, title, words, level, muted }.
    property var said: null
    property var asking: null       // the tray app whose menu is open
    readonly property var bar: Config.options?.ansi?.bar
    readonly property string style: Tui.oneOf(root.bar?.style ?? "strip", ["strip", "float", "blocks"])
    readonly property int padding: Math.round(Tui.clamp(Number(root.bar?.padding ?? 4), 0, 16))
    readonly property int margin: root.style === "strip" ? 0 : Math.round(Tui.clamp(Number(root.bar?.margin ?? 8), 0, 40))
    readonly property int thickness: root.style === "strip" ? Tui.ch + root.padding * 2 : Tui.ch + root.padding * 2 + Tui.cw
    readonly property int space: root.thickness + root.margin
    readonly property bool allowed: (Config.options?.enabledPanels ?? []).includes("aBar") && (GlobalStates.barOpen ?? true)
    // The lines that have a place, and the ones on the screen now: arranging draws them on the shrunk desktop instead.
    readonly property var placed: !root.allowed ? [] : ["top", "bottom"].filter(edge => root.bar?.[edge]?.enable ?? edge === "top")
    readonly property var enabledEdges: GlobalStates.widgetEditMode ? [] : root.placed
    readonly property var outputs: Array.from(root.bar?.screenList ?? [])
    function stands(edge: string, output: string): bool { return root.placed.includes(edge) && (root.outputs.length === 0 || root.outputs.includes(output)) }
    function on(edge: string, output: string): bool { return root.stands(edge, output) && !GlobalStates.widgetEditMode }
    // "always" keeps its room; on an empty workspace or at the pointer it comes over the windows.
    readonly property string visibility: Tui.oneOf(root.bar?.visibility ?? "always", ["always", "desktop", "hover"])
    readonly property bool keeps: root.visibility === "always"
    // What opens beside a line clears it, and holds it out; what is laid on the desktop only counts one that stays.
    function room(edge: string, output: string): int { return root.on(edge, output) ? root.space : 0 }
    function kept(edge: string, output: string): int { return root.keeps ? root.room(edge, output) : 0 }
    // What the dock covers over that room while it is out, by screen; what floats at the foot stands on it.
    property var docks: ({})
    function setDock(output: string, height: int): void { if ((root.docks[output] ?? 0) !== height) root.docks = Object.assign({}, root.docks, { [output]: height }) }
    function foot(output: string): int { return root.kept("bottom", output) + Math.max(Tui.ch * 2, (root.docks[output] ?? 0) + Tui.ch) }
    // Each line goes to the other edge with everything on it.
    function swap(): void {
        const updates = {}
        for (const [from, to] of [["top", "bottom"], ["bottom", "top"]]) {
            updates["ansi.bar." + to + ".enable"] = root.bar[from].enable
            for (const zone of ["start", "center", "end"]) updates["ansi.bar." + to + "." + zone] = Array.from(root.bar[from][zone])
        }
        Config.setNestedValues(updates)
    }
}
