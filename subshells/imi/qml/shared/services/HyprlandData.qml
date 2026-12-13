pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi

// Compositor data in the shape the ported UI expects, built from the host's
// Wm facade. No direct compositor access: what Wm does not provide reads as
// absent, and consumers already handle that.
Singleton {
    id: root

    readonly property var monitors: RyokuUi.Wm.outputs.map((output, index) => {
        const activeKey = String(output.activeWorkspace ?? "");
        const activeWs = RyokuUi.Wm.workspaceById(activeKey) || RyokuUi.Wm.workspaceByName(activeKey);
        const numericActive = activeWs ? root.numericFor(activeWs) : root.numericForInternalKey(activeKey);
        const specialWs = (RyokuUi.Wm.workspaces ?? []).find(ws => ws.special === true
            && String(ws.output ?? "") === String(output.name ?? ""));
        return {
            id: index,
            name: String(output.name ?? ""),
            activeWorkspace: {
                id: numericActive,
                name: String(activeWs?.name ?? (Number.isFinite(Number(activeKey)) ? activeKey : ""))
            },
            specialWorkspace: specialWs
                ? { id: -99, name: String(specialWs.name ?? "") }
                : { id: 0, name: "" },
            reserved: [0, 0, 0, 0],
            scale: RyokuUi.Wm.outputScale(String(output.name ?? ""))
        };
    })

    // niri reports a stable internal id (random-looking) and keeps the
    // user-facing number in the NAME. Hyprland names carry the number too.
    // The displayed/workspace id is therefore derived from the name, with the
    // internal id mapped alongside for windows (whose workspace field is the
    // internal id).
    readonly property var _rawWorkspaces: RyokuUi.Wm.workspaces ?? []
    function numericFor(raw) {
        const name = String(raw?.name ?? "");
        const fromName = Number(name);
        if (name !== "" && Number.isFinite(fromName))
            return fromName;
        const list = root._rawWorkspaces;
        for (let i = 0; i < list.length; i++)
            if (String(list[i].name ?? "") === name)
                return i + 1;
        return 0;
    }
    // internal (daemon) workspace id -> displayed number; assigned as a whole
    // so the reassignment notifies dependents.
    readonly property var _internalMap: {
        const map = ({});
        const list = root._rawWorkspaces;
        for (let i = 0; i < list.length; i++)
            map[String(list[i].id ?? "")] = root.numericFor(list[i]);
        return map;
    }
    function numericForInternalKey(key) {
        const mapped = root._internalMap[String(key ?? "")];
        if (mapped !== undefined)
            return mapped;
        const fromKey = Number(key);
        return (key !== "" && Number.isFinite(fromKey)) ? fromKey : 0;
    }
    readonly property var workspaces: _rawWorkspaces.map((ws, index) => ({
        id: root.numericFor(ws),
        name: String(ws.name ?? ""),
        monitor: String(ws.output ?? ""),
        active: ws.active === true,
        occupied: ws.occupied === true,
        special: ws.special === true,
        urgent: ws.urgent === true
    }))

    readonly property var workspaceIds: workspaces.map(ws => ws.id)
    readonly property var workspaceById: {
        const map = ({});
        for (const ws of workspaces)
            map[String(ws.id)] = ws;
        return map;
    }

    readonly property var windowList: (RyokuUi.Wm.windows ?? []).map((win) => {
        const monitorIndex = Math.max(0, monitors.findIndex(mon => mon.name === String(win.output ?? "")));
        const wsKey = String(win.workspace ?? "");
        const numericWs = root.numericForInternalKey(wsKey);
        return {
            address: "0x" + String(win.id ?? ""),
            pid: 0,
            class: String(win.appId ?? ""),
            title: String(win.title ?? ""),
            workspace: {
                id: numericWs,
                name: wsKey
            },
            monitor: monitorIndex,
            floating: win.floating === true,
            pinned: false,
            fullscreen: win.toplevel?.fullscreen === true,
            at: [win.x ?? 0, win.y ?? 0],
            size: [win.width ?? 0, win.height ?? 0],
            toplevel: win.toplevel ?? null
        };
    })
    readonly property bool windowListLoaded: RyokuUi.Wm.ready
    readonly property var addresses: windowList.map(win => win.address)
    readonly property var windowByAddress: {
        const map = ({});
        for (const win of windowList)
            map[win.address] = win;
        return map;
    }

    readonly property var activeWorkspace: {
        const focused = root.focusedMonitor;
        return focused ? focused.activeWorkspace : null;
    }
    readonly property var focusedMonitor: monitors.find(mon => mon.name === String(RyokuUi.Wm.focusedOutput ?? "")) ?? null
    readonly property var layers: ({})

    // Raw compositor events, for code that used to watch Hyprland's event
    // stream. The host pushes state through Wm; nothing is emitted here yet.
    signal rawEvent(var event)

    readonly property var focusedWorkspace: {
        const fw = RyokuUi.Wm.focusedWorkspace;
        if (!fw)
            return null;
        return {
            id: root.numericFor(fw),
            name: String(fw.name ?? ""),
            monitor: String(fw.output ?? RyokuUi.Wm.focusedOutput ?? "")
        };
    }

    // The Hyprland dispatch strings the ported code sends, translated onto Ryoku's
    // window-manager facade so they work on every compositor. A dispatcher the
    // facade has no action for (raw config writes, pinning) is dropped; the
    // compositor's own capability gates the rest.
    function _windowIdFor(cmd) {
        const m = cmd.match(/address:(0x)?([0-9a-zA-Z_-]+)/);
        return m ? m[2] : "";
    }

    function _targetWindowId(cmd) {
        const id = root._windowIdFor(cmd);
        if (id !== "")
            return id;
        const w = RyokuUi.Wm.focusedWindow;
        return w ? String(w.id) : "";
    }

    // `workspace = 3`, `workspace = '3'`, `workspace = "special:x"`.
    function _workspaceArg(cmd) {
        const m = cmd.match(/workspace\s*=\s*(?:['"]([^'"]*)['"]|([^\s,})]+))/);
        return m ? String(m[1] ?? m[2] ?? "") : "";
    }

    function _emptyWorkspaceKey() {
        const output = String(RyokuUi.Wm.focusedOutput ?? "");
        if (RyokuUi.Wm.workspaceModel === "dynamic") {
            const empty = root._rawWorkspaces.find(w => String(w.output ?? "") === output && w.special !== true && w.occupied !== true);
            return empty ? String(empty.id) : "";
        }
        const used = new Set(root.workspaces.filter(w => w.occupied).map(w => w.id));
        let n = 1;
        while (used.has(n))
            n++;
        return String(n);
    }

    // Focus a workspace target: a number or name, "empty", "+1"/"r-1"/"e+1"
    // steps, "name:x", "special[:x]".
    function _focusWorkspaceTarget(target) {
        if (target === "")
            return;
        if (target === "special" || target.startsWith("special:")) {
            RyokuUi.Wm.toggleSpecialWorkspace(target === "special" ? "special" : target.slice(8));
            return;
        }
        const step = target.match(/^[re]?([+-]\d+)$/);
        if (step) {
            if (Number(step[1]) !== 0)
                RyokuUi.Wm.cycleWorkspace(Number(step[1]));
            return;
        }
        if (target === "empty") {
            const key = root._emptyWorkspaceKey();
            if (key !== "")
                RyokuUi.Wm.focusWorkspace(key);
            return;
        }
        RyokuUi.Wm.focusWorkspace(target.startsWith("name:") ? target.slice(5) : target);
    }

    function _moveWindow(cmd) {
        const id = root._targetWindowId(cmd);
        if (id === "")
            return;
        const direction = cmd.match(/direction\s*=\s*['"]([lrud])['"]/);
        const monitor = cmd.match(/monitor\s*=\s*['"]([lrud])['"]/);
        const names = { l: "left", r: "right", u: "up", d: "down" };
        if (direction || monitor) {
            RyokuUi.Wm.focusWindow(id);
            if (direction)
                RyokuUi.Wm._act("window.moveBy", "", [names[direction[1]]]);
            else
                RyokuUi.Wm._act("window.moveToOutputBy", "", [names[monitor[1]]]);
            return;
        }
        const target = root._workspaceArg(cmd);
        const step = target.match(/^[re]?([+-]\d+)$/);
        if (step) {
            if (Number(step[1]) !== 0) {
                RyokuUi.Wm.focusWindow(id);
                RyokuUi.Wm._act("window.moveToWorkspaceBy", "", [String(Number(step[1]))]);
            }
            return;
        }
        if (target.startsWith("special")) {
            RyokuUi.Wm.focusWindow(id);
            RyokuUi.Wm._act("window.hide", "", []);
            return;
        }
        const key = target === "empty" ? root._emptyWorkspaceKey() : (target.startsWith("name:") ? target.slice(5) : target);
        if (key !== "")
            RyokuUi.Wm.moveWindowToWorkspace(id, key);
    }

    function dispatch(command) {
        const cmd = String(command ?? "");
        if (cmd.indexOf("window.close") !== -1) {
            const id = root._targetWindowId(cmd);
            if (id !== "")
                RyokuUi.Wm.closeWindow(id);
        } else if (cmd.indexOf("toggle_special") !== -1) {
            const named = cmd.match(/toggle_special\(\s*['"]([^'"]+)['"]/);
            RyokuUi.Wm.toggleSpecialWorkspace(named ? named[1] : "special");
        } else if (cmd.indexOf("window.float") !== -1) {
            const id = root._targetWindowId(cmd);
            if (id !== "")
                RyokuUi.Wm.floatWindow(id);
        } else if (cmd.indexOf("window.fullscreen") !== -1) {
            const id = root._windowIdFor(cmd);
            if (id !== "")
                RyokuUi.Wm.focusWindow(id);
            RyokuUi.Wm._act(cmd.indexOf("maximized") !== -1 ? "window.maximize" : "window.fullscreen", "", []);
        } else if (cmd.indexOf("window.move") !== -1) {
            root._moveWindow(cmd);
        } else if (cmd.indexOf("dsp.dpms") !== -1) {
            const on = cmd.indexOf("enable") !== -1;
            (RyokuUi.Wm.outputs ?? []).forEach(o => RyokuUi.Wm.setOutputPower(o.name, on));
        } else if (cmd.indexOf("dsp.focus") !== -1) {
            const id = root._windowIdFor(cmd);
            if (id !== "") {
                RyokuUi.Wm.focusWindow(id);
                return;
            }
            root._focusWorkspaceTarget(root._workspaceArg(cmd));
        }
    }

    function monitorFor(screen) {
        const name = typeof screen === "string" ? screen : String(screen?.name ?? "");
        return root.monitors.find(mon => mon.name === name) ?? null;
    }

    function toplevelsForWorkspace(workspace) {
        const wsId = Number(typeof workspace === "object" ? workspace?.id : workspace);
        return windowList.filter(win => Number(win.workspace?.id) === wsId);
    }

    function hyprlandClientsForWorkspace(workspace) {
        return toplevelsForWorkspace(workspace);
    }

    function clientForToplevel(toplevel) {
        if (!toplevel)
            return null;
        return windowList.find(win => win.toplevel === toplevel
            || (win.class === String(toplevel.appId ?? "") && win.title === String(toplevel.title ?? ""))) ?? null;
    }

    readonly property var visibleWorkspaceIds: {
        const ids = [];
        const activeId = Number(root.activeWorkspace?.id ?? NaN);
        if (isFinite(activeId))
            ids.push(activeId);
        const focused = root.focusedMonitor;
        const specialId = Number(focused?.specialWorkspace?.id ?? 0);
        if (isFinite(specialId) && specialId !== 0)
            ids.push(specialId);
        return ids;
    }

    function toplevelOnScreen(toplevel) {
        const client = root.clientForToplevel(toplevel);
        const ids = root.visibleWorkspaceIds;
        if (!client || ids.length === 0)
            return true;
        const workspaceId = Number(client.workspace?.id ?? NaN);
        return ids.some(id => id === workspaceId);
    }

    function workspaceMapIndex(monitorName) {
        return Math.max(0, root.monitors.findIndex(mon => mon.name === monitorName));
    }

    function monitorHasFullscreenWindow(monitorName) {
        if (!monitorName)
            return false;
        return RyokuUi.Wm.outputHasFullscreen(monitorName);
    }

    function updateWindowList() {
    }
    function updateLayers() {
    }
    function updateMonitors() {
    }
    function updateWorkspaces() {
    }
    function updateAll() {
    }
    function syncAfterEventStream() {
    }
    function syncWorkspaceMap() {
    }
    function syncWorkspaceGroupSize(shown) {
    }

    function specialWindowsShown(monitorName) {
        const monitor = root.monitors.find(candidate => candidate?.name === monitorName);
        if (!monitor)
            return false;
        return Number(monitor.specialWorkspace?.id ?? 0) !== 0
            && windowList.some(win => String(win.workspace?.name ?? "").startsWith("special"));
    }

    function sameWorkspace(a, b) {
        if (!a || !b)
            return false;
        return Number(a.id ?? NaN) === Number(b.id ?? NaN) || String(a.name ?? "") === String(b.name ?? "");
    }

    function biggestWindowForWorkspace(workspaceId) {
        const wins = windowList.filter(win => Number(win.workspace?.id) === Number(workspaceId));
        let best = null;
        for (const win of wins) {
            const area = (win.size?.[0] ?? 0) * (win.size?.[1] ?? 0);
            const bestArea = best ? (best.size?.[0] ?? 0) * (best.size?.[1] ?? 0) : -1;
            if (area > bestArea)
                best = win;
        }
        return best;
    }
}
