pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../compat/hyprland"

// Upstream polls the compositor for clients, workspaces, monitors and layers.
// Here the same records are derived live from Ryoku's Wm facade, in upstream's
// field names, so the update* calls have nothing left to do. A window's
// address is its Wm id; workspace ids are the numbers Hyprland.qml assigns.
Singleton {
    id: root

    readonly property var windowList: {
        const list = Wm.windows || [];
        const out = [];
        for (let i = 0; i < list.length; i++)
            out.push(root._client(list[i]));
        return out;
    }
    readonly property var addresses: root.windowList.map(win => win.address)
    readonly property var windowByAddress: {
        const map = ({});
        for (let i = 0; i < root.windowList.length; i++)
            map[root.windowList[i].address] = root.windowList[i];
        return map;
    }

    // Scratchpads are left out, as upstream keeps only ids 1 to 100. Where a
    // dynamic workspace model repeats a number across outputs, the focused
    // output's workspace takes the id slot.
    readonly property var workspaces: {
        const list = Wm.workspaces || [];
        const out = [];
        for (let i = 0; i < list.length; i++)
            if (list[i].special !== true)
                out.push(root._workspace(list[i], i));
        return out;
    }
    readonly property var workspaceIds: root.workspaces.map(ws => ws.id)
    readonly property var workspaceById: {
        const map = ({});
        for (let i = 0; i < root.workspaces.length; i++) {
            const ws = root.workspaces[i];
            if (!map[ws.id] || ws.monitor === Wm.focusedOutput)
                map[ws.id] = ws;
        }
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
    // HyprlandMonitor objects carry every field upstream reads off these records.
    readonly property var monitors: Hyprland.monitors.values
    // Ryoku does not publish layer surfaces; readers fall back to their guesses.
    readonly property var layers: ({})

    function toplevelsForWorkspace(workspace) {
        const out = [];
        const list = Wm.windows || [];
        for (let i = 0; i < list.length; i++)
            if (list[i].toplevel && Hyprland.workspaceNumberForKey(list[i].workspace) === workspace)
                out.push(list[i].toplevel);
        return out;
    }

    function hyprlandClientsForWorkspace(workspace) {
        return root.windowList.filter(win => win.workspace.id === workspace);
    }

    // Takes a Wayland toplevel handle and finds the client it belongs to.
    function clientForToplevel(toplevel) {
        if (!toplevel)
            return null;
        const list = Wm.windows || [];
        for (let i = 0; i < list.length; i++)
            if (list[i].toplevel === toplevel)
                return root.windowByAddress[String(list[i].id)] ?? null;
        return null;
    }

    function biggestWindowForWorkspace(workspaceId) {
        const wins = root.windowList.filter(w => w.workspace.id == workspaceId);
        return wins.reduce((maxWin, win) => {
            const maxArea = (maxWin?.size?.[0] ?? 0) * (maxWin?.size?.[1] ?? 0);
            const winArea = (win?.size?.[0] ?? 0) * (win?.size?.[1] ?? 0);
            return winArea > maxArea || !maxWin ? win : maxWin;
        }, null);
    }

    // The data is live, so there is nothing to refresh.
    function queueUpdate(clients, workspaces, monitors, layers) {}
    function updateWindowList() {}
    function updateLayers() {}
    function updateMonitors() {}
    function updateWorkspaces() {}
    function updateAll() {}

    function _client(w) {
        const id = String(w.id);
        const fullscreen = !!(w.toplevel && w.toplevel.fullscreen);
        const ws = Wm.workspaceById(w.workspace);
        return {
            address: id,
            id: id,
            mapped: true,
            hidden: false,
            at: [w.x || 0, w.y || 0],
            size: [w.width || 0, w.height || 0],
            workspace: {
                id: Hyprland.workspaceNumberForKey(w.workspace),
                name: ws ? (ws.name || String(ws.id)) : String(w.workspace || "")
            },
            floating: w.floating === true,
            pseudo: false,
            monitor: w.output ? Hyprland.monitorId(w.output) : -1,
            class: w.appId || "",
            title: w.title || "",
            initialClass: w.appId || "",
            initialTitle: w.title || "",
            // The process id is not part of the window state Ryoku shares.
            pid: 0,
            xwayland: false,
            pinned: false,
            fullscreen: fullscreen ? 1 : 0,
            fullscreenClient: fullscreen ? 1 : 0,
            grouped: [],
            tags: [],
            swallowing: "0x0",
            focusHistoryID: w.focusOrder
        };
    }

    function _workspace(ws, position) {
        const focused = Wm.focusedWindow;
        const last = focused && String(focused.workspace) === String(ws.id) ? focused : null;
        return {
            id: Hyprland.workspaceNumber(ws, position),
            key: String(ws.id),
            name: ws.name || String(ws.id),
            monitor: ws.output || "",
            monitorID: ws.output ? Hyprland.monitorId(ws.output) : -1,
            windows: ws.windows || 0,
            hasfullscreen: ws.fullscreen === true,
            lastwindow: last ? String(last.id) : "0x0",
            lastwindowtitle: last ? (last.title || "") : ""
        };
    }
}
