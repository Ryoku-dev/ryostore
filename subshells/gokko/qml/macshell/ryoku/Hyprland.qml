pragma Singleton

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku

// MacShell reads the compositor through Quickshell's Hyprland singleton by bare
// name. Gokko registers this file under that name (../qmldir), so MacShell's own
// files run unchanged while every read and action goes through Ryoku's
// provider-neutral Wm facade. Members keep the upstream names and shapes:
// `toplevels`, `monitors`, `workspaces`, `lastIpcObject`, `rawEvent`, and the
// JSON documents MacShell used to read from its compositor's command line.
// Actions Wm cannot express (window props, rounding, Lua config) are refused
// with one warning each instead of becoming a guess on another compositor.
Singleton {
    id: hypr

    readonly property bool ready: Wm.ready

    function shortAddress(id) {
        return String(id === undefined || id === null ? "" : id).replace(/^0x/, "");
    }

    // A numeric workspace label for MacShell's counter; the opaque Wm id stays
    // the key for actions.
    function workspaceNumber(ws, position) {
        const n = Number(ws.id);
        if (isFinite(n) && n > 0 && String(Math.round(n)) === String(ws.id))
            return n;
        return position + 1;
    }

    readonly property var workspaceRows: {
        const source = Wm.workspaces || [];
        const rows = [];
        for (let i = 0; i < source.length; i++) {
            const w = source[i];
            if (w.special === true)
                continue;
            const id = hypr.workspaceNumber(w, i);
            rows.push({
                "id": id,
                "name": String(w.name || id),
                "wmId": String(w.id),
                "active": w.active === true,
                "focused": w.active === true && String(w.output || "") === String(Wm.focusedOutput || ""),
                "urgent": w.urgent === true,
                "output": String(w.output || ""),
                "fullscreen": w.fullscreen === true,
                "lastIpcObject": { "id": id, "name": String(w.name || id), "monitor": String(w.output || ""), "windows": w.windows || 0 }
            });
        }
        return rows;
    }

    function workspaceFor(wmId) {
        const key = String(wmId === undefined || wmId === null ? "" : wmId);
        for (const w of hypr.workspaceRows)
            if (w.wmId === key || w.name === key)
                return w;
        return null;
    }

    function wmWorkspace(value) {
        const key = String(value === undefined || value === null ? "" : value).replace(/^name:/, "");
        for (const w of hypr.workspaceRows)
            if (String(w.id) === key || w.name === key || w.wmId === key)
                return w.wmId;
        return key;
    }

    readonly property var monitorRows: {
        const outputs = Wm.outputs || [];
        const rows = [];
        for (let i = 0; i < outputs.length; i++) {
            const o = outputs[i];
            const ws = hypr.workspaceFor(o.activeWorkspace);
            const active = ws ? { "id": ws.id, "name": ws.name } : { "id": 0, "name": String(o.activeWorkspace || "") };
            const info = {
                "id": i,
                "name": String(o.name || ""),
                "description": String(o.description || o.name || ""),
                "x": Number(o.x || 0),
                "y": Number(o.y || 0),
                "width": Number(o.width || 0),
                "height": Number(o.height || 0),
                "scale": Number(o.scale || 1),
                "refreshRate": Number(o.refreshRate || o.refresh || 60),
                "focused": String(o.name || "") === String(Wm.focusedOutput || ""),
                "activeWorkspace": active,
                "specialWorkspace": { "id": 0, "name": "" },
                "availableModes": o.modes || []
            };
            rows.push({
                "id": i,
                "name": info.name,
                "x": info.x,
                "y": info.y,
                "width": info.width,
                "height": info.height,
                "scale": info.scale,
                "focused": info.focused,
                "activeWorkspace": active,
                "lastIpcObject": info
            });
        }
        return rows;
    }

    function monitorIndex(name) {
        const rows = hypr.monitorRows;
        for (let i = 0; i < rows.length; i++)
            if (rows[i].name === name)
                return i;
        return -1;
    }

    readonly property var clientRows: {
        const wins = Wm.windows || [];
        const rows = [];
        for (const w of wins) {
            const ws = hypr.workspaceFor(w.workspace);
            const tl = w.toplevel || null;
            rows.push({
                "address": "0x" + hypr.shortAddress(w.id),
                "class": w.appId || "",
                "initialClass": w.appId || "",
                "title": w.title || "",
                "initialTitle": w.title || "",
                "at": [Number(w.x || 0), Number(w.y || 0)],
                "size": [Number(w.width || 0), Number(w.height || 0)],
                "monitor": hypr.monitorIndex(w.output),
                "workspace": ws ? { "id": ws.id, "name": ws.name } : { "id": 0, "name": String(w.workspace || "") },
                "floating": w.floating === true,
                "fullscreen": tl && tl.fullscreen === true ? 1 : 0,
                "pinned": false,
                "mapped": true,
                "hidden": false,
                "pid": 0,
                "focusHistoryID": typeof w.focusOrder === "number" ? w.focusOrder : -1
            });
        }
        return rows;
    }

    readonly property var toplevelRows: {
        const wins = Wm.windows || [];
        const clients = hypr.clientRows;
        const rows = [];
        for (let i = 0; i < wins.length; i++) {
            const w = wins[i];
            const ws = hypr.workspaceFor(w.workspace);
            rows.push({
                "address": hypr.shortAddress(w.id),
                "title": w.title || "",
                "appId": w.appId || "",
                "wayland": w.toplevel || null,
                "activated": !!(w.toplevel && w.toplevel.activated),
                "workspace": ws,
                "monitor": hypr.monitorFor(w.output),
                "lastIpcObject": clients[i]
            });
        }
        return rows;
    }

    readonly property var monitors: ({ "values": hypr.monitorRows })
    readonly property var workspaces: ({ "values": hypr.workspaceRows })
    readonly property var toplevels: ({ "values": hypr.toplevelRows })
    readonly property var focusedMonitor: hypr.monitorFor(Wm.focusedOutput)
    readonly property var focusedWorkspace: {
        const value = Wm.focusedWorkspace;
        return value ? hypr.workspaceFor(value.id) : null;
    }

    readonly property var activeClient: {
        const focused = Wm.focusedWindow;
        if (!focused)
            return null;
        const address = "0x" + hypr.shortAddress(focused.id);
        for (const row of hypr.clientRows)
            if (row.address === address)
                return row;
        return null;
    }

    // The documents MacShell parsed from its compositor's JSON output.
    readonly property string activeWindowJson: JSON.stringify(hypr.activeClient || {})
    readonly property string monitorsJson: JSON.stringify(hypr.monitorRows.map(m => m.lastIpcObject))
    readonly property string clientsJson: JSON.stringify(hypr.clientRows)
    readonly property string geometryJson: JSON.stringify({ "m": hypr.monitorRows.map(m => m.lastIpcObject), "c": hypr.clientRows })
    readonly property string devicesJson: {
        const layouts = Wm.keyboardLayouts || [];
        const index = layouts.indexOf(Wm.keyboardLayout);
        return JSON.stringify({ "keyboards": [{
            "name": "ryoku",
            "main": true,
            "layout": layouts.join(","),
            "active_keymap": Wm.keyboardLayout || "",
            "active_layout_index": index
        }] });
    }

    signal rawEvent(var event)

    function monitorFor(screen) {
        if (!screen)
            return null;
        const name = typeof screen === "string" ? screen : screen.name;
        for (const mon of hypr.monitorRows)
            if (mon.name === name)
                return mon;
        return null;
    }

    // Wm streams its state; there is nothing to ask for.
    function refreshToplevels() {
    }

    function refreshMonitors() {
    }

    function refreshWorkspaces() {
    }

    function windowId(address) {
        const wanted = hypr.shortAddress(address);
        for (const w of Wm.windows || [])
            if (hypr.shortAddress(w.id) === wanted)
                return String(w.id);
        return "";
    }

    function windowFor(id) {
        for (const w of Wm.windows || [])
            if (String(w.id) === String(id))
                return w;
        return null;
    }

    function selectedWindow(expr) {
        const address = expr.match(/address:(?:0x)?([^"' ,}]+)/);
        if (address)
            return hypr.windowId(address[1]);
        const title = expr.match(/title:\^?\(?([^"')$]+)/);
        if (title) {
            for (const w of Wm.windows || [])
                if (String(w.title) === title[1])
                    return String(w.id);
        }
        const cls = expr.match(/class:\^?\(?([^"')$]+)/);
        if (cls) {
            for (const w of Wm.windows || [])
                if (String(w.appId) === cls[1])
                    return String(w.id);
        }
        return Wm.focusedWindow ? String(Wm.focusedWindow.id) : "";
    }

    property var refused: ({})
    function refuse(what) {
        if (hypr.refused[what])
            return;
        hypr.refused[what] = true;
        console.info("[gokko] not available through Ryoku's window manager facade:", what);
    }

    function focusAddress(address) {
        const id = hypr.windowId(address);
        if (id !== "")
            Wm.focusWindow(id);
    }

    // One `hl.dsp.*` call, as MacShell builds them.
    function dispatch(command) {
        const expr = String(command || "");
        const id = hypr.selectedWindow(expr);
        const workspace = expr.match(/workspace\s*=\s*["']([^"']+)["']/);
        if (expr.indexOf("hl.dsp.exit") >= 0 || expr === "exit") {
            Ryoku.SessionActions.run("logout");
        } else if (expr.indexOf("hl.dsp.window.close") >= 0 || expr.indexOf("killactive") >= 0) {
            if (id !== "")
                Wm.closeWindow(id);
        } else if (expr.indexOf("hl.dsp.window.move") >= 0 && workspace) {
            if (workspace[1].indexOf("special:") === 0)
                hypr.refuse("hide a window in a special workspace");
            else if (id !== "")
                Wm.moveWindowToWorkspace(id, hypr.wmWorkspace(workspace[1]));
        } else if (expr.indexOf("hl.dsp.window.move") >= 0 || expr.indexOf("hl.dsp.window.resize") >= 0 || expr.indexOf("hl.dsp.window.center") >= 0) {
            hypr.place(id, expr);
        } else if (expr.indexOf("hl.dsp.window.float") >= 0) {
            const w = hypr.windowFor(id);
            if (w && !w.floating)
                Wm.floatWindow(id);
        } else if (expr.indexOf("hl.dsp.workspace.toggle_special") >= 0) {
            const special = expr.match(/toggle_special\s*\(\s*["']([^"']*)/);
            Wm.toggleSpecialWorkspace(special ? special[1] : "");
        } else if (expr.indexOf("hl.dsp.focus") >= 0) {
            if (workspace)
                Wm.focusWorkspace(hypr.wmWorkspace(workspace[1]));
            else if (id !== "")
                Wm.focusWindow(id);
        } else if (expr.indexOf("bring_to_top") >= 0) {
            return;
        } else {
            const name = expr.match(/hl\.dsp\.[a-z_.]+/);
            hypr.refuse(name ? name[0] : expr);
        }
    }

    // Exact moves and resizes become one Wm.placeWindow with the window's
    // current values for whatever the call leaves out.
    function place(id, expr) {
        const w = hypr.windowFor(id);
        if (!w)
            return;
        const xy = expr.match(/x\s*=\s*(-?[0-9.]+)\s*,\s*y\s*=\s*(-?[0-9.]+)/);
        const out = Wm.outputByName(w.output);
        const ox = out ? Number(out.x || 0) : 0;
        const oy = out ? Number(out.y || 0) : 0;
        let x = Number(w.x || 0) - ox, y = Number(w.y || 0) - oy;
        let width = Number(w.width || 0), height = Number(w.height || 0);
        if (expr.indexOf("hl.dsp.window.resize") >= 0 && xy) {
            width = Number(xy[1]);
            height = Number(xy[2]);
        } else if (expr.indexOf("hl.dsp.window.move") >= 0 && xy) {
            x = Number(xy[1]) - ox;
            y = Number(xy[2]) - oy;
        } else if (expr.indexOf("hl.dsp.window.center") >= 0 && out) {
            x = (Number(out.width || 0) - width) / 2;
            y = (Number(out.height || 0) - height) / 2;
        }
        if (width > 0 && height > 0)
            Wm.placeWindow(id, x, y, width, height, w.output || "");
    }

    // Lua handed to the compositor's evaluator: only chains of `hl.dispatch`
    // calls have a neutral meaning. Input, monitor and window-rule
    // configuration belong to Ryoku Settings.
    function evalLua(lua) {
        const text = String(lua || "");
        const calls = text.match(/hl\.dsp\.[a-z_.]+\s*\((?:[^()]|\([^()]*\))*\)/g);
        if (text.indexOf("hl.dispatch") >= 0 && calls) {
            for (const call of calls)
                hypr.dispatch(call);
            return;
        }
        const head = text.match(/hl\.[a-z_]+/);
        hypr.refuse(head ? head[0] : "configuration");
    }

    function switchLayout(index) {
        const layouts = Wm.keyboardLayouts || [];
        if (layouts.length < 2)
            return;
        const current = Math.max(0, layouts.indexOf(Wm.keyboardLayout));
        const steps = ((index - current) % layouts.length + layouts.length) % layouts.length;
        for (let i = 0; i < steps; i++)
            Wm.cycleKeyboardLayout();
    }

    function reload() {
        Wm.reloadConfig("");
    }

    // Synthesised compositor events, named as MacShell listens for them.
    property var knownWindows: ({})
    property string lastActive: ""
    property string lastLayout: ""

    function emit(name, data) {
        hypr.rawEvent({ "name": name, "data": data });
    }

    Connections {
        target: Wm

        function onWindowsChanged() {
            const next = {};
            let moved = false;
            for (const w of Wm.windows || []) {
                const address = hypr.shortAddress(w.id);
                const key = [w.workspace, w.output, w.x, w.y, w.width, w.height, w.floating].join("|");
                next[address] = key;
                if (hypr.knownWindows[address] === undefined)
                    hypr.emit("openwindow", address + "," + (w.workspace || "") + "," + (w.appId || "") + "," + (w.title || ""));
                else if (hypr.knownWindows[address] !== key)
                    moved = true;
            }
            for (const address in hypr.knownWindows)
                if (next[address] === undefined)
                    hypr.emit("closewindow", address);
            hypr.knownWindows = next;
            hypr.emit(moved ? "movewindowv2" : "windowtitlev2", "");
        }

        function onFocusedWindowChanged() {
            const w = Wm.focusedWindow;
            const address = w ? hypr.shortAddress(w.id) : "";
            if (address === hypr.lastActive)
                return;
            hypr.lastActive = address;
            hypr.emit("activewindowv2", address);
        }

        function onWorkspacesChanged() {
            hypr.emit("workspacev2", "");
        }

        function onOutputsChanged() {
            hypr.emit("monitoraddedv2", "");
        }

        function onFocusedOutputChanged() {
            hypr.emit("focusedmonv2", String(Wm.focusedOutput || ""));
        }

        function onKeyboardLayoutChanged() {
            const layout = String(Wm.keyboardLayout || "");
            if (layout === hypr.lastLayout)
                return;
            hypr.lastLayout = layout;
            hypr.emit("activelayout", "ryoku," + layout);
        }
    }
}
