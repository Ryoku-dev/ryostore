import QtQuick
import Quickshell

// What Ryoku calls on a surface it opens by key. The window exists only while it is open or leaving.
Scope {
    id: root
    property bool open: false
    property bool alive: false
    property var target: null
    property var after: null              // runs once the window has let go of the keyboard
    readonly property bool shown: root.open
    readonly property alias face: hold.item
    default property alias sheet: hold.component
    function show(mon) { root.after = null; root.target = Stagehand.screenFor(mon); root.alive = true; root.open = true; if (Stagehand.leaf && Stagehand.leaf !== root) Stagehand.leaf.hide(); Stagehand.leaf = root }
    function hide() { root.open = false }
    function leave(then) { root.after = then ?? null; root.open = false }
    function toggle(mon) { root.open ? root.hide() : root.show(mon) }
    function gone() { if (root.open) return; root.alive = false; const f = root.after; root.after = null; if (f) f() }
    function stateDump() { return { shown: root.open, monitor: root.target?.name ?? "" } }
    LazyLoader {
        id: hold
        active: root.alive
    }
}
