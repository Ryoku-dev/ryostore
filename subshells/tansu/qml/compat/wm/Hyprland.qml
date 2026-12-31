pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Tansu reads the window manager through Ryoku's Wm facade only. Upstream files
// import Quickshell.Hyprland; the integration's import transform points that
// import at this folder instead, so the files stay as upstream wrote them while
// every read comes from Wm and every action goes through a Wm verb on Hyprland,
// niri and Wayfire alike.
//
// Workspaces are numbered per output from 1, the way the upstream bar counts them.
// A "window address" is Wm's opaque window id.
Singleton {
    id: root

    // Upstream builds a Lua dispatch when this is not false; the classic form is
    // the one translated below.
    readonly property bool usingLua: false

    function _outputWorkspaces(output) {
        const list = Wm.workspaces.filter(w => !w.special && (output === "" || w.output === output || w.output === ""));
        return list.slice().sort((a, b) => {
            const ai = typeof a.index === "number" ? a.index : list.indexOf(a);
            const bi = typeof b.index === "number" ? b.index : list.indexOf(b);
            return ai - bi;
        });
    }

    function _number(ws) {
        if (!ws)
            return 0;
        const list = root._outputWorkspaces(ws.output || "");
        const i = list.findIndex(w => w.id === ws.id);
        return i >= 0 ? i + 1 : 0;
    }

    function _workspace(ws) {
        if (!ws)
            return null;
        const number = root._number(ws);
        return {
            id: number,
            name: ws.name,
            key: ws.id,
            active: ws.active === true,
            monitor: { name: ws.output || "" },
            // Upstream's `hasfullscreen`, which it refreshed on Hyprland's raw events;
            // Wm keeps the shown workspace's fullscreen state live on every compositor.
            lastIpcObject: {
                id: number, name: ws.name, windows: ws.windows || 0, monitor: ws.output || "",
                hasfullscreen: ws.fullscreen === true || (ws.active === true && Wm.outputHasFullscreen(ws.output || ""))
            }
        };
    }

    function _toplevel(w) {
        const ws = Wm.workspaceById(String(w.workspace)) || Wm.workspaceByName(String(w.workspace));
        const workspace = root._workspace(ws);
        const focused = Wm.focusedWindow && Wm.focusedWindow.id === w.id;
        return {
            address: String(w.id),
            title: w.title,
            appId: w.appId,
            wayland: w.toplevel,
            activated: focused,
            workspace: workspace,
            monitor: { name: w.output },
            lastIpcObject: {
                address: String(w.id),
                class: w.appId,
                initialClass: w.appId,
                title: w.title,
                initialTitle: w.title,
                at: [w.x, w.y],
                size: [w.width, w.height],
                floating: w.floating,
                fullscreen: w.toplevel ? w.toplevel.fullscreen === true : false,
                mapped: true,
                hidden: false,
                workspace: workspace ? { id: workspace.id, name: workspace.name } : { id: 0, name: "" },
                monitor: w.output,
                focusHistoryID: w.focusOrder
            }
        };
    }

    function _monitor(o) {
        if (!o)
            return null;
        const active = root._outputWorkspaces(o.name).find(w => w.active) || null;
        return {
            name: o.name,
            focused: o.name === Wm.focusedOutput,
            x: o.x || 0,
            y: o.y || 0,
            width: o.width || 0,
            height: o.height || 0,
            scale: Wm.outputScale(o.name),
            activeWorkspace: root._workspace(active),
            lastIpcObject: { name: o.name, scale: Wm.outputScale(o.name), activeWorkspace: root._workspace(active) }
        };
    }

    readonly property QtObject toplevels: QtObject {
        readonly property var values: Wm.windows.map(w => root._toplevel(w))
    }

    readonly property QtObject monitors: QtObject {
        readonly property var values: Wm.outputs.map(o => root._monitor(o))
    }

    readonly property QtObject workspaces: QtObject {
        readonly property var values: Wm.workspaces.filter(w => !w.special && w.occupied).map(w => root._workspace(w))
    }

    readonly property var focusedMonitor: root._monitor(Wm.outputByName(Wm.focusedOutput))
        || (Quickshell.screens.length > 0 ? { name: Quickshell.screens[0].name, activeWorkspace: null } : null)
    readonly property var focusedWorkspace: root._workspace(Wm.focusedWorkspace)
    readonly property var activeToplevel: Wm.focusedWindow ? root._toplevel(Wm.focusedWindow) : null

    function monitorFor(screen) {
        return screen ? root._monitor(Wm.outputByName(screen.name)) : null;
    }

    // Wm keeps itself current; the upstream refresh calls have nothing to do.
    function refreshToplevels() {}
    function refreshMonitors() {}
    function refreshWorkspaces() {}

    function _address(text) {
        const m = /address:([^\s,]+)/.exec(text);
        return m ? m[1] : "";
    }

    function _focusNumber(output, value) {
        const n = Number(value);
        if (!Number.isFinite(n)) {
            Wm.focusWorkspace(String(value));
            return;
        }
        // Use the same slot-to-ID resolution as window moves.  In the fixed
        // model this also allocates a free ID for an empty card, so clicking
        // that card creates the workspace and focuses it instead of falling
        // back to the last existing workspace.
        Wm.focusWorkspace(root._workspaceFor(n));
    }

    function _workspaceFor(value) {
        const n = Number(value);
        if (!Number.isFinite(n))
            return String(value);
        const list = root._outputWorkspaces(Wm.focusedOutput);
        const ws = list[n - 1];
        if (ws)
            return ws.id;

        // The overview shows a fixed row of per-output slots.  When the row
        // extends past the workspaces Hyprland has reported on this output,
        // the old fallback reused the last workspace, making a drop on an
        // empty card a silent no-op.  Keep the slot number as the preferred
        // new id, then skip IDs already used by another output.
        if (Wm.workspaceModel === "fixed" && n > 0) {
            let candidate = n;
            const used = Wm.workspaces.map(w => String(w.id));
            while (used.indexOf(String(candidate)) >= 0)
                ++candidate;
            return String(candidate);
        }
        return String(value);
    }

    // The classic dispatcher strings the upstream files send, each mapped onto a
    // Wm verb. Anything else is reported and dropped, never sent to a compositor.
    function dispatch(text) {
        const s = String(text).trim();
        const verb = s.split(/\s+/, 1)[0];
        const rest = s.slice(verb.length).trim();
        switch (verb) {
        case "workspace":
            root._focusNumber(Wm.focusedOutput, rest);
            return;
        case "focusmonitor": {
            const o = Wm.outputByName(rest);
            const active = o ? root._outputWorkspaces(o.name).find(w => w.active) : null;
            if (active)
                Wm.focusWorkspace(active.id);
            return;
        }
        case "focuswindow":
            Wm.focusWindow(root._address(rest));
            return;
        case "closewindow":
            Wm.closeWindow(root._address(rest));
            return;
        case "movetoworkspace":
        case "movetoworkspacesilent": {
            const target = rest.split(",")[0].trim();
            const id = root._address(rest);
            if (!target.startsWith("special:"))
                Wm.moveWindowToWorkspace(id, root._workspaceFor(target));
            else if (Wm.caps.specialWorkspace === true)
                Wm.moveWindowToWorkspace(id, target);
            else
                console.warn("tansu: this window manager has no special workspace for " + target);
            return;
        }
        case "movewindowpixel": {
            const m = /exact\s+(-?\d+)\s+(-?\d+)/.exec(rest);
            const w = Wm.windows.find(x => String(x.id) === root._address(rest));
            if (m && w)
                Wm.placeWindow(w.id, Number(m[1]), Number(m[2]), w.width, w.height, w.output);
            return;
        }
        }
        console.warn("tansu: no Wm verb for dispatch \"" + s + "\"");
    }
}
