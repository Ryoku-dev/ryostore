/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Compositor-neutral windows and workspaces.
//  - Ryoku: RyokuAdapter sets `hostWm` to Ryoku.Ui.Singletons.Wm.
//  - Standalone: shell.qml sets `helperPath` to an executable that prints one
//    JSON snapshot per line ({outputs, workspaces, windows}) and accepts
//    `<helper> act <verb> <args...>` for actions. The item ships no
//    compositor-specific code.
Singleton {
    id: wm

    property var hostWm: null
    property string helperPath: ""

    readonly property bool usingHost: hostWm !== null && hostWm !== undefined
    readonly property bool ready: usingHost || _snap !== null

    property var _snap: null

    readonly property var outputs: {
        if (usingHost) {
            return (hostWm.outputs || []).map(function(o) {
                return { name: String(o.name || ""), x: Number(o.x || 0), y: Number(o.y || 0),
                         width: Number(o.width || 0), height: Number(o.height || 0),
                         activeWorkspace: o.activeWorkspace !== undefined ? String(o.activeWorkspace) : "" };
            });
        }
        return _snap ? (_snap.outputs || []) : [];
    }

    readonly property var workspaces: {
        var list;
        if (usingHost) {
            list = (hostWm.workspaces || []).filter(function(w) { return !w.special; }).map(function(w, i) {
                return { id: String(w.id), name: String(w.name || ""),
                         index: typeof w.index === "number" ? w.index : (parseInt(w.name) || i + 1),
                         output: String(w.output || ""), active: !!w.active,
                         windows: Number(w.windows || 0), urgent: !!w.urgent,
                         fullscreen: !!w.fullscreen };
            });
        } else {
            list = _snap ? (_snap.workspaces || []) : [];
        }
        return list.slice().sort(function(a, b) { return a.index - b.index; });
    }

    readonly property var windows: {
        if (usingHost) {
            var focusId = hostWm.focusedWindow ? String(hostWm.focusedWindow.id) : "";
            return (hostWm.windows || []).map(function(w) {
                return { id: String(w.id), appId: String(w.appId || ""), title: String(w.title || ""),
                         workspace: String(w.workspace || ""), output: String(w.output || ""),
                         x: Number(w.x || 0), y: Number(w.y || 0), width: Number(w.width || 0), height: Number(w.height || 0),
                         floating: !!w.floating, focused: String(w.id) === focusId,
                         focusOrder: typeof w.focusOrder === "number" ? w.focusOrder : -1,
                         toplevel: w.toplevel || null };
            });
        }
        return _snap ? (_snap.windows || []) : [];
    }

    readonly property var focusedWindow: {
        var list = windows;
        for (var i = 0; i < list.length; ++i) if (list[i].focused) return list[i];
        return null;
    }

    readonly property string focusedOutput: usingHost ? String(hostWm.focusedOutput || "")
        : (_snap ? String(_snap.focusedOutput || "") : "")

    function outputNamed(name) {
        var o = outputs;
        for (var i = 0; i < o.length; ++i) if (o[i].name === name) return o[i];
        return o.length > 0 ? o[0] : null;
    }

    function workspacesOn(output) {
        return workspaces.filter(function(w) { return !output || !w.output || w.output === output; });
    }

    function activeWorkspace(output) {
        var list = workspacesOn(output);
        for (var i = 0; i < list.length; ++i) if (list[i].active) return list[i];
        return list.length > 0 ? list[0] : null;
    }

    function windowsOn(workspaceId) {
        var key = String(workspaceId);
        return windows.filter(function(w) { return w.workspace === key; });
    }

    function outputHasFullscreen(output) {
        if (usingHost && typeof hostWm.outputHasFullscreen === "function")
            return !!hostWm.outputHasFullscreen(output);
        var ws = activeWorkspace(output);
        return !!(ws && ws.fullscreen);
    }

    function focusWindow(id) {
        if (usingHost) hostWm.focusWindow(id);
        else _act(["focus-window", String(id)]);
    }
    function closeWindow(id) {
        if (usingHost) hostWm.closeWindow(id);
        else _act(["close-window", String(id)]);
    }
    function focusWorkspace(ws) {
        if (usingHost) hostWm.focusWorkspace(ws.id !== undefined ? ws.id : ws);
        else _act(["focus-workspace", String(ws.index !== undefined ? ws.index : ws)]);
    }
    function cycleWorkspace(delta) {
        if (usingHost) hostWm.cycleWorkspace(delta);
        else _act(["cycle-workspace", String(delta)]);
    }

    function _act(args) {
        if (helperPath.length === 0) return;
        Quickshell.execDetached([helperPath, "act"].concat(args));
    }

    Process {
        id: stream
        running: !wm.usingHost && wm.helperPath.length > 0
        command: [wm.helperPath, "stream"]
        stdout: SplitParser {
            onRead: function(line) {
                try { wm._snap = JSON.parse(line); } catch (e) {}
            }
        }
        onExited: if (!wm.usingHost && wm.helperPath.length > 0) restart.start()
    }
    Timer { id: restart; interval: 2000; onTriggered: stream.running = true }
}
