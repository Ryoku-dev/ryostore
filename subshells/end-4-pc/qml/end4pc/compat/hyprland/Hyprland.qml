pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../.."

// The slice of Quickshell's Hyprland API the vendored tree reads, served from
// Ryoku's Wm facade so it works on every compositor Ryoku runs. Monitor and
// workspace objects are created once per output name and workspace id and
// updated in place, so typed `property HyprlandMonitor` bindings keep one
// object. monitors, workspaces and toplevels are models with `values`, the
// ObjectModel shape upstream reads. (A `var` property copies an array and
// drops any own member, so an array cannot carry `values` itself.)
Singleton {
    id: root

    readonly property ScriptModel monitors: ScriptModel {}
    readonly property ScriptModel workspaces: ScriptModel {}
    readonly property ScriptModel toplevels: ScriptModel {}
    property HyprlandMonitor focusedMonitor: null
    property HyprlandWorkspace focusedWorkspace: null
    readonly property var activeToplevel: {
        const w = Wm.focusedWindow;
        return w ? root._toplevel(w, null, null) : null;
    }

    // Upstream listens for raw compositor events; Ryoku pushes state through
    // Wm instead, so this exists for those handlers and is never emitted.
    signal rawEvent(var event)

    function monitorFor(screen) {
        if (!screen || !screen.name)
            return null;
        return root._monitor(screen.name);
    }

    // Stable numeric id per output name, shared with HyprlandData's records.
    // Called from bindings, so the registry is mutated in place: assigning a
    // property here would re-run the binding that asked.
    function monitorId(name) {
        const key = String(name || "");
        const ids = root._monitorIds;
        if (ids.byName[key] === undefined)
            ids.byName[key] = ids.next++;
        return ids.byName[key];
    }

    // The number upstream addresses a workspace by: the provider's one-based
    // rank (Hyprland's own id, niri's per-output index), then a numeric id or
    // name, then list position. Scratchpads get negative numbers like upstream.
    function workspaceNumber(ws, position) {
        if (!ws)
            return -1;
        const pos = typeof position === "number" ? position : (Wm.workspaces || []).indexOf(ws);
        if (ws.special === true)
            return -100 - Math.max(pos, 0);
        const index = Number(ws.index);
        if (index > 0)
            return index;
        if (/^\d+$/.test(String(ws.id)))
            return Number(ws.id);
        const parsed = parseInt(ws.name, 10);
        if (parsed > 0)
            return parsed;
        return Math.max(pos, 0) + 1;
    }

    function workspaceNumberForKey(key) {
        const list = Wm.workspaces || [];
        for (let i = 0; i < list.length; i++)
            if (String(list[i].id) === String(key))
                return root.workspaceNumber(list[i], i);
        const parsed = parseInt(key, 10);
        return parsed > 0 ? parsed : -1;
    }

    // Wm workspace id for workspace number n. A fixed model numbers workspaces
    // globally, so any output's match counts and an unknown number is passed on
    // for the compositor to create. A dynamic model numbers per output, so only
    // `output` (default: the focused one) is searched; "" means no such slot.
    function workspaceKeyFor(n, output) {
        const number = Number(n);
        const out = output || Wm.focusedOutput;
        const dynamic = Wm.workspaceModel === "dynamic";
        const list = Wm.workspaces || [];
        let any = "";
        for (let i = 0; i < list.length; i++) {
            const ws = list[i];
            if (ws.special === true || root.workspaceNumber(ws, i) !== number)
                continue;
            if (ws.output === out || (!out && !dynamic))
                return String(ws.id);
            if (!dynamic && any === "")
                any = String(ws.id);
        }
        if (any !== "")
            return any;
        return dynamic || !(number > 0) ? "" : String(number);
    }

    // Window "address" is the Wm window id. Upstream prefixes Hyprland
    // addresses with 0x or address:, so both are stripped when they do not
    // name a window as written.
    function windowId(address) {
        let s = String(address ?? "").trim();
        if (s.startsWith("address:"))
            s = s.slice(8);
        if (root._window(s))
            return s;
        if (s.startsWith("0x") && root._window(s.slice(2)))
            return s.slice(2);
        return s;
    }

    function dispatch(request) {
        const cmd = String(request ?? "").trim();
        let m = cmd.match(/^workspace\s+(\S+)$/);
        if (m) {
            root._focusWorkspaceRef(m[1]);
            return;
        }
        m = cmd.match(/^hl\.dsp\.global\(\s*["']quickshell:([\w-]+)["']\s*\)$/);
        if (m) {
            root._toggleGlobal(m[1]);
            return;
        }
        // Compositor configuration belongs to Ryoku, not to this shell.
        if (/^hl\.config\(/.test(cmd))
            return;
        m = cmd.match(/^hl\.dsp\.([\w.]+)\(\s*\{([\s\S]*)\}\s*\)$/);
        if (!m) {
            root._warnOnce(cmd);
            return;
        }
        const args = root._args(m[2]);
        const target = args.window !== undefined
            ? root.windowId(args.window)
            : (Wm.focusedWindow ? String(Wm.focusedWindow.id) : "");
        switch (m[1]) {
        case "focus":
            if (args.window !== undefined)
                Wm.focusWindow(target);
            else if (args.workspace !== undefined)
                root._focusWorkspaceRef(args.workspace);
            else
                root._warnOnce(cmd);
            return;
        case "window.close":
            if (target !== "")
                Wm.closeWindow(target);
            return;
        case "window.move": {
            const win = root._window(target);
            if (target === "")
                return;
            if (args.workspace !== undefined) {
                const key = root.workspaceKeyFor(args.workspace, win ? win.output : "");
                if (key !== "")
                    Wm.moveWindowToWorkspace(target, key);
            } else if (args.x !== undefined && args.y !== undefined && win) {
                // Output-relative position, size kept; gated on caps.windowFloat.
                Wm.placeWindow(target, Number(args.x), Number(args.y), win.width, win.height, win.output);
            } else {
                root._warnOnce(cmd);
            }
            return;
        }
        case "window.swap":
            // Ryoku has no swap action; the focus half of upstream's swap still runs.
            return;
        default:
            root._warnOnce(cmd);
        }
    }

    // Upstream global shortcut names that toggle a shell flag.
    readonly property var _globalFlags: ({
        wallpaperSelectorToggle: "wallpaperSelectorOpen",
        searchToggle: "overviewOpen",
        overviewToggle: "overviewOpen",
        overviewWorkspacesToggle: "overviewOpen",
        sidebarLeftToggle: "sidebarLeftOpen",
        sidebarRightToggle: "sidebarRightOpen",
        sessionToggle: "sessionOpen",
        settingsToggle: "settingsOpen"
    })

    function _toggleGlobal(name) {
        const flag = root._globalFlags[name];
        if (!flag) {
            root._warnOnce("hl.dsp.global quickshell:" + name);
            return;
        }
        GlobalStates[flag] = !GlobalStates[flag];
    }

    function _focusWorkspaceRef(ref) {
        const s = String(ref).trim();
        const rel = s.match(/^[re]?([+-]\d+)$/);
        if (rel) {
            Wm.cycleWorkspace(Number(rel[1]));
            return;
        }
        if (/^\d+$/.test(s)) {
            const key = root.workspaceKeyFor(Number(s), Wm.focusedOutput);
            if (key !== "")
                Wm.focusWorkspace(key);
            return;
        }
        Wm.focusWorkspace(s.startsWith("name:") ? s.slice(5) : s);
    }

    // `key = value, key = "value"` pairs of an hl.dsp argument table.
    function _args(body) {
        const out = ({});
        const re = /(\w+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^,\s}]+))/g;
        let m;
        while ((m = re.exec(body)) !== null)
            out[m[1]] = m[2] !== undefined ? m[2] : (m[3] !== undefined ? m[3] : m[4]);
        return out;
    }

    property var _warned: ({})
    function _warnOnce(cmd) {
        const head = String(cmd).split("(")[0].slice(0, 48);
        if (root._warned[head])
            return;
        root._warned[head] = true;
        console.warn("[end-4-pc] compositor command not supported here, ignored:", cmd);
    }

    function _window(id) {
        if (id === "")
            return null;
        const list = Wm.windows || [];
        for (let i = 0; i < list.length; i++)
            if (String(list[i].id) === id)
                return list[i];
        return null;
    }

    readonly property var _monitorIds: ({ byName: ({}), next: 0 })
    property var _monitorObjects: ({})
    property var _workspaceObjects: ({})

    function _monitor(name) {
        const key = String(name);
        let m = root._monitorObjects[key];
        if (!m) {
            m = monitorComponent.createObject(root, {
                name: key,
                id: root.monitorId(key)
            });
            root._monitorObjects[key] = m;
            const o = Wm.outputByName(key);
            if (o)
                root._fillMonitor(m, o);
        }
        return m;
    }

    function _fillMonitor(m, o) {
        const scale = typeof o.scale === "number" && o.scale > 0 ? o.scale : 1;
        m.make = o.make || "";
        m.model = o.model || "";
        m.description = [o.make, o.model].filter(s => !!s).join(" ");
        m.x = o.x || 0;
        m.y = o.y || 0;
        m.scale = scale;
        m.width = Math.round((o.width || 0) * scale);
        m.height = Math.round((o.height || 0) * scale);
        m.transform = o.transform || 0;
        m.disabled = o.disabled === true;
        m.focused = o.name === Wm.focusedOutput;
        m.lastIpcObject = o;
    }

    function _toplevel(w, wsObj, monObj) {
        return {
            address: String(w.id),
            title: w.title || "",
            wayland: w.toplevel || null,
            workspace: wsObj,
            monitor: monObj,
            activated: !!(w.toplevel && w.toplevel.activated),
            urgent: false,
            lastIpcObject: ({
                address: String(w.id),
                class: w.appId || "",
                title: w.title || "",
                floating: w.floating === true
            })
        };
    }

    function _sameList(a, b) {
        if (a.length !== b.length)
            return false;
        for (let i = 0; i < a.length; i++)
            if (a[i] !== b[i])
                return false;
        return true;
    }

    function _sync() {
        const outs = Wm.outputs || [];
        const wss = Wm.workspaces || [];
        const wins = Wm.windows || [];
        const focusedName = Wm.focusedOutput;

        const monitors = [];
        for (let i = 0; i < outs.length; i++) {
            if (outs[i].disabled === true)
                continue;
            const m = root._monitor(outs[i].name);
            root._fillMonitor(m, outs[i]);
            monitors.push(m);
        }

        const byWorkspace = ({});
        for (let i = 0; i < wins.length; i++)
            (byWorkspace[wins[i].workspace] || (byWorkspace[wins[i].workspace] = [])).push(wins[i]);

        const seen = ({});
        const workspaces = [];
        const toplevels = [];
        for (let i = 0; i < wss.length; i++) {
            const ws = wss[i];
            const key = String(ws.id);
            seen[key] = true;
            let obj = root._workspaceObjects[key];
            if (!obj) {
                obj = workspaceComponent.createObject(root, { key: key });
                root._workspaceObjects[key] = obj;
            }
            const mon = ws.output ? root._monitor(ws.output) : null;
            const own = byWorkspace[key] || [];
            const records = own.map(w => root._toplevel(w, obj, mon));
            obj.id = root.workspaceNumber(ws, i);
            obj.name = ws.name || key;
            obj.monitor = mon;
            obj.active = ws.active === true;
            obj.focused = ws.active === true && ws.output === focusedName;
            obj.urgent = ws.urgent === true;
            obj.special = ws.special === true;
            obj.hasFullscreen = ws.fullscreen === true;
            obj.windows = Math.max(ws.windows || 0, own.length);
            obj.toplevels = ({ values: records });
            obj.lastIpcObject = ws;
            workspaces.push(obj);
            for (let j = 0; j < records.length; j++)
                toplevels.push(records[j]);
        }
        for (const key in root._workspaceObjects) {
            if (seen[key])
                continue;
            const gone = root._workspaceObjects[key];
            delete root._workspaceObjects[key];
            gone.destroy();
        }

        for (let i = 0; i < outs.length; i++) {
            const m = root._monitorObjects[outs[i].name];
            if (m)
                m.activeWorkspace = root._workspaceObjects[String(outs[i].activeWorkspace || "")] || null;
        }

        if (!root._sameList(root.monitors.values, monitors))
            root.monitors.values = monitors;
        if (!root._sameList(root.workspaces.values, workspaces))
            root.workspaces.values = workspaces;
        root.toplevels.values = toplevels;

        let focused = focusedName ? root._monitor(focusedName) : (monitors.length > 0 ? monitors[0] : null);
        if (!focused && Quickshell.screens.length > 0)
            focused = root._monitor(Quickshell.screens[0].name);
        root.focusedMonitor = focused;
        const fw = Wm.focusedWorkspace;
        root.focusedWorkspace = (focused && focused.activeWorkspace)
            || (fw ? root._workspaceObjects[String(fw.id)] || null : null);
    }

    Component {
        id: monitorComponent
        HyprlandMonitor {}
    }

    Component {
        id: workspaceComponent
        HyprlandWorkspace {}
    }

    Connections {
        target: Wm
        function onOutputsChanged() { Qt.callLater(root._sync); }
        function onWorkspacesChanged() { Qt.callLater(root._sync); }
        function onWindowsChanged() { Qt.callLater(root._sync); }
        function onFocusedOutputChanged() { Qt.callLater(root._sync); }
        function onWorkspaceModelChanged() { Qt.callLater(root._sync); }
    }

    Component.onCompleted: root._sync()
}
