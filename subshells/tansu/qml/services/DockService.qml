pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Ryoku adapter: the two things the dock (Dock.qml) needs beyond the window list, read
// from and done through Ryoku's Wm on every window manager (no compositor command runs
// here):
//
// 1. MINIMIZING: a window is sent to the hidden special workspace "dockmin" and brought
//    back to the workspace it came from (remembered in `origins`, in memory). Only where
//    the window manager has special workspaces (Wm.caps.specialWorkspace); elsewhere
//    minimize does nothing and no window ever reads as minimized.
//
// 2. WINDOW GEOMETRY, for "Smart hide": Wm keeps every window's place current, so
//    covers() reads it directly. Without window geometry (Wm.caps.windowGeometry) nothing
//    is ever "in the way".
//
//   DockService.minimize(toplevel) / restore(toplevel) / isMinimized(toplevel)
//   DockService.covers("DP-1", { x, y, w, h })   // a window overlaps this rect (screen pixels)
Singleton {
    id: root

    readonly property string specialName: "dockmin"
    readonly property bool usingLua: false
    readonly property bool canMinimize: Wm.caps.specialWorkspace === true

    // window id -> the workspace key it was minimized from
    property var origins: ({})

    function windowOf(id) {
        const key = String(id)
        const list = Wm.windows
        for (let i = 0; i < list.length; i++) {
            if (String(list[i].id) === key)
                return list[i]
        }
        return null
    }

    function workspaceOf(key) {
        const k = String(key)
        return Wm.workspaceById(k) || Wm.workspaceByName(k)
    }

    function isMinimized(t) {
        if (!t || !root.canMinimize)
            return false
        const w = root.windowOf(t.address)
        if (!w || w.workspace === "")
            return false
        const ws = root.workspaceOf(w.workspace)
        const name = ws ? String(ws.name) : String(w.workspace)
        return name === "special:" + root.specialName
            || (name === root.specialName && (!ws || ws.special === true))
    }

    function addrOf(t) {
        return t.address
    }

    // Wm's window ids are opaque and are passed on as they are.
    function hexAddr(address) {
        return String(address === undefined || address === null ? "" : address)
    }

    // Focusing a window brings its workspace along on every window manager.
    function focusAddress(rawAddress, workspace) {
        const address = root.hexAddr(rawAddress)
        if (address !== "")
            Wm.focusWindow(address)
    }

    function minimize(t) {
        if (!t || !root.canMinimize || root.isMinimized(t))
            return
        const w = root.windowOf(t.address)
        if (!w)
            return
        const next = Object.assign({}, root.origins)
        if (w.workspace !== "")
            next[String(w.id)] = String(w.workspace)
        root.origins = next
        Wm.moveWindowToWorkspace(w.id, "special:" + root.specialName)
    }

    // Back to the workspace it was on (else the one you are on) and focus it.
    function restore(t, focus) {
        if (!t || !root.isMinimized(t))
            return
        const id = String(t.address)
        let ws = root.origins[id]
        if (ws === undefined || ws === null || ws === "")
            ws = Wm.focusedWorkspace ? String(Wm.focusedWorkspace.id) : ""
        if (ws !== "")
            Wm.moveWindowToWorkspace(id, ws)
        if (focus !== false)
            Wm.focusWindow(id)
        const next = Object.assign({}, root.origins)
        delete next[id]
        root.origins = next
    }

    // ===== geometry for smart hide =====
    // Each dock in smart-hide mode holds a key while it is (its own, from newHoldKey).
    property var holders: ({})
    readonly property bool wanted: Object.keys(root.holders).length > 0
    property int keysGiven: 0

    function newHoldKey(prefix) {
        root.keysGiven += 1
        return prefix + "#" + root.keysGiven
    }

    function hold(key, on) {
        if (!key)
            return
        const has = key in root.holders
        if (has === on)
            return
        const next = Object.assign({}, root.holders)
        if (on)
            next[key] = true
        else
            delete next[key]
        root.holders = next
    }

    // Wm has its window list and outputs once its first frame is in.
    readonly property bool ready: Wm.ready

    function refresh() {
    }

    // Does any window on the monitor's visible workspace overlap `rect`
    // ({ x, y, w, h } in that monitor's own pixels, the top-left corner being 0,0)?
    // Minimized windows never count.
    function covers(screenName, rect) {
        if (Wm.caps.windowGeometry !== true)
            return false
        const mon = Wm.outputByName(screenName)
        if (!mon || !mon.activeWorkspace)
            return false
        const active = root.workspaceOf(mon.activeWorkspace)
        const activeKey = active ? String(active.id) : String(mon.activeWorkspace)
        const list = Wm.windows
        for (let i = 0; i < list.length; i++) {
            const c = list[i]
            if (c.output !== screenName)
                continue
            const ws = root.workspaceOf(c.workspace)
            if ((ws ? String(ws.id) : String(c.workspace)) !== activeKey)
                continue
            if (!(c.width > 0 && c.height > 0))
                continue
            const cx = c.x - (mon.x || 0)
            const cy = c.y - (mon.y || 0)
            if (cx < rect.x + rect.w && cx + c.width > rect.x
                    && cy < rect.y + rect.h && cy + c.height > rect.y)
                return true
        }
        return false
    }
}
