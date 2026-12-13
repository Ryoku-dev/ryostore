pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../compat/hyprland"

// Upstream picks a per-compositor backend that shells out to the compositor.
// Here everything reads Ryoku's Wm facade directly. compositor is never
// "hyprland", so upstream's Hyprland-only paths (global shortcuts, focus grabs,
// compositor config) stay off on every compositor.
Singleton {
    id: root

    readonly property string compositor: Wm.provider === "niri" ? "niri" : "ryoku"
    // Kept for upstream readers; there is no backend object.
    property QtObject backend: null

    // Workspace records in upstream's shape. On a fixed workspace model id is
    // the workspace number. On a dynamic one (per-output numbering) id is the
    // provider's unique id, like upstream's niri backend, and idx is the number.
    readonly property var workspaces: {
        const list = Wm.workspaces || [];
        const out = [];
        for (let i = 0; i < list.length; i++) {
            const ws = list[i];
            if (ws.special === true)
                continue;
            out.push(root._workspaceRecord(ws, i));
        }
        return out;
    }
    readonly property var workspaceById: {
        const map = ({});
        for (let i = 0; i < root.workspaces.length; i++)
            map[root.workspaces[i].id] = root.workspaces[i];
        return map;
    }
    readonly property var activeWorkspace: {
        const fw = Wm.focusedWorkspace;
        if (!fw)
            return null;
        for (let i = 0; i < root.workspaces.length; i++)
            if (root.workspaces[i].key === String(fw.id))
                return root.workspaces[i];
        return null;
    }
    readonly property var windowList: {
        const list = Wm.windows || [];
        const focusedId = Wm.focusedWindow ? String(Wm.focusedWindow.id) : "";
        const out = [];
        for (let i = 0; i < list.length; i++) {
            const w = list[i];
            out.push({
                id: String(w.id),
                address: String(w.id),
                title: w.title || "",
                appId: w.appId || "",
                class: w.appId || "",
                workspaceId: root._idForKey(w.workspace),
                workspaceKey: String(w.workspace || ""),
                output: w.output || "",
                focused: String(w.id) === focusedId,
                floating: w.floating === true,
                width: w.width || 0,
                height: w.height || 0
            });
        }
        return out;
    }
    readonly property var monitors: Hyprland.monitors
    readonly property var focusedMonitor: Hyprland.focusedMonitor

    function switchWorkspaceRelative(direction) {
        Wm.cycleWorkspace(direction === "next" ? 1 : -1);
    }

    function focusWindow(id) {
        Wm.focusWindow(Hyprland.windowId(id));
    }

    function closeWindow(id) {
        Wm.closeWindow(Hyprland.windowId(id));
    }

    // Takes a workspace number, as the bar's workspace slots hand it over.
    function switchWorkspace(id) {
        const key = Hyprland.workspaceKeyFor(id, Wm.focusedOutput);
        if (key !== "")
            Wm.focusWorkspace(key);
    }

    // Takes a workspace number, resolved on the window's own output.
    function moveWindowToWorkspace(id, wsId) {
        const windowId = Hyprland.windowId(id);
        const win = (Wm.windows || []).find(w => String(w.id) === windowId);
        const key = Hyprland.workspaceKeyFor(wsId, win ? win.output : "");
        if (key !== "")
            Wm.moveWindowToWorkspace(windowId, key);
    }

    function monitorFor(screen) {
        return Hyprland.monitorFor(screen);
    }

    function activeWorkspaceForMonitor(monitorName) {
        if (!monitorName)
            return null;
        for (let i = 0; i < root.workspaces.length; i++) {
            const ws = root.workspaces[i];
            if (ws.output === monitorName && ws.is_active)
                return ws;
        }
        return null;
    }

    // Takes a workspace id from this facade; returns the window covering the
    // most area there in HyprlandData's client shape (class, title, address).
    function biggestWindowForWorkspace(wsId) {
        const ws = root.workspaceById[wsId];
        if (!ws)
            return null;
        let best = null;
        let bestArea = -1;
        const list = Wm.windows || [];
        for (let i = 0; i < list.length; i++) {
            const w = list[i];
            if (String(w.workspace) !== ws.key)
                continue;
            const area = (w.width || 0) * (w.height || 0);
            if (area > bestArea) {
                best = w;
                bestArea = area;
            }
        }
        return best ? {
            id: String(best.id),
            address: String(best.id),
            class: best.appId || "",
            appId: best.appId || "",
            title: best.title || "",
            workspaceId: ws.id
        } : null;
    }

    function fullscreenOnMonitor(monitorName) {
        return monitorName ? Wm.outputHasFullscreen(monitorName) : false;
    }

    function monitorGeometry(screen) {
        const o = screen ? Wm.outputByName(screen.name) : null;
        if (!o)
            return { x: 0, y: 0, scale: 1 };
        return { x: o.x || 0, y: o.y || 0, scale: Wm.outputScale(o.name) };
    }

    function _idFor(ws, position) {
        const number = Hyprland.workspaceNumber(ws, position);
        if (Wm.workspaceModel === "dynamic" && /^\d+$/.test(String(ws.id)))
            return Number(ws.id);
        return number;
    }

    function _idForKey(key) {
        const list = Wm.workspaces || [];
        for (let i = 0; i < list.length; i++)
            if (String(list[i].id) === String(key))
                return root._idFor(list[i], i);
        return -1;
    }

    function _workspaceRecord(ws, position) {
        const active = ws.active === true;
        const focused = active && ws.output === Wm.focusedOutput;
        return {
            id: root._idFor(ws, position),
            idx: Hyprland.workspaceNumber(ws, position),
            key: String(ws.id),
            name: ws.name || String(ws.id),
            output: ws.output || "",
            monitor: ws.output || "",
            is_active: active,
            is_focused: focused,
            active: active,
            focused: focused,
            is_urgent: ws.urgent === true,
            windows: ws.windows || 0,
            hasfullscreen: ws.fullscreen === true
        };
    }
}
