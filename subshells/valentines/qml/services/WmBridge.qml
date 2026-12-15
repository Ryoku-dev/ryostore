/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Singleton {
    id: wm

    property var hostWm: null

    property string standaloneHelperPath: ""

    readonly property bool usingHost: hostWm !== null && hostWm !== undefined
    readonly property bool _hasStandaloneWm: !usingHost && standaloneHelperPath.length > 0

    readonly property string provider: {
        if (usingHost) return String(hostWm.provider || "ryoku");
        return _detectedProvider.length > 0 ? _detectedProvider : "wayland";
    }
    property string _detectedProvider: ""

    property var _nativeWorkspaces: []
    property var _nativeWindows: []
    property var _nativeOutputs: []
    property string _nativeActiveTitle: ""
    property string _nativeActiveAppId: ""
    property string _nativeFocusedOutput: ""

    readonly property var outputs: {
        if (usingHost && Array.isArray(hostWm.outputs)) {
            return hostWm.outputs.map(function(o) {
                return {
                    name: String(o.name || ""),
                    x: Number(o.x || 0),
                    y: Number(o.y || 0),
                    width: Number(o.width || 0),
                    height: Number(o.height || 0),
                    scale: Number(o.scale || 1),
                    activeWorkspace: o.activeWorkspace !== undefined ? String(o.activeWorkspace) : ""
                };
            });
        }
        return _nativeOutputs;
    }

    readonly property var workspaces: {
        if (usingHost && Array.isArray(hostWm.workspaces)) {
            return hostWm.workspaces.filter(function(w) { return !w.special; }).map(function(w, idx) {
                return {
                    id: w.id,
                    index: typeof w.index === "number" ? w.index : (idx + 1),
                    name: String(w.name || (idx + 1)),
                    output: String(w.output || ""),
                    active: !!w.active,
                    occupied: !!w.occupied || (w.windows || 0) > 0,
                    windowCount: Number(w.windows || 0),
                    fullscreen: !!w.fullscreen
                };
            });
        }
        return _nativeWorkspaces;
    }

    readonly property var windows: {
        if (usingHost && Array.isArray(hostWm.windows)) {
            return hostWm.windows.map(function(win) {
                var tl = win.toplevel || null;
                return {
                    id: win.id,
                    appId: String(win.appId || win.class || ""),
                    title: String(win.title || ""),
                    workspaceId: win.workspaceId !== undefined ? win.workspaceId : win.workspace,
                    output: String(win.output || ""),
                    x: Number(win.x || 0),
                    y: Number(win.y || 0),
                    width: Number(win.width || 0),
                    height: Number(win.height || 0),
                    floating: win.floating === true,
                    fullscreen: !!(tl && tl.fullscreen === true) || !!win.fullscreen,
                    focused: !!win.focused || !!(tl && tl.activated),
                    focusOrder: typeof win.focusOrder === "number" ? win.focusOrder : 0,
                    toplevel: tl
                };
            });
        }
        return _nativeWindows;
    }

    readonly property string activeWindowTitle: {
        if (usingHost) {
            if (hostWm.focusedWindow && hostWm.focusedWindow.title) return String(hostWm.focusedWindow.title);
            if (hostWm.activeWindow && hostWm.activeWindow.title) return String(hostWm.activeWindow.title);
            for (var i = 0; i < windows.length; ++i) {
                if (windows[i].focused) return windows[i].title;
            }
            return "";
        }
        return _nativeActiveTitle;
    }

    readonly property string activeWindowAppId: {
        if (usingHost) {
            if (hostWm.focusedWindow && (hostWm.focusedWindow.appId || hostWm.focusedWindow.class))
                return String(hostWm.focusedWindow.appId || hostWm.focusedWindow.class);
            if (hostWm.activeWindow && (hostWm.activeWindow.appId || hostWm.activeWindow.class))
                return String(hostWm.activeWindow.appId || hostWm.activeWindow.class);
            for (var i = 0; i < windows.length; ++i) {
                if (windows[i].focused) return windows[i].appId;
            }
            return "";
        }
        return _nativeActiveAppId;
    }

    readonly property string focusedOutput: {
        if (usingHost && hostWm.focusedOutput) return String(hostWm.focusedOutput);
        return _nativeFocusedOutput;
    }

    function workspacesForOutput(outputName) {
        var list = workspaces.filter(function(w) {
            return !outputName || outputName === "" || w.output === "" || w.output === outputName;
        });
        list.sort(function(a, b) { return a.index - b.index; });
        return list;
    }

    function activeWorkspaceForOutput(outputName) {
        var list = workspacesForOutput(outputName);
        for (var i = 0; i < list.length; ++i) {
            if (list[i].active) return list[i];
        }
        return list.length > 0 ? list[0] : null;
    }

    function windowsOnOutputActiveWorkspace(outputName) {
        var activeWs = activeWorkspaceForOutput(outputName);
        var activeId = activeWs ? String(activeWs.id) : "";
        return windows.filter(function(win) {
            if (outputName && win.output && win.output !== outputName) return false;
            if (activeId && String(win.workspaceId) !== activeId) return false;
            return true;
        });
    }

    function windowsForWorkspace(wsId) {
        var target = String(wsId);
        return windows.filter(function(win) {
            return String(win.workspaceId) === target;
        });
    }

    readonly property bool supportsToplevelCapture: provider === "hyprland"

    readonly property int toplevelCount: ToplevelManager.toplevels ? ToplevelManager.toplevels.values.length : 0

    function toplevelFor(winId) {
        if (!supportsToplevelCapture) return null;
        var _dep = toplevelCount;
        if (!ToplevelManager.toplevels || !ToplevelManager.toplevels.values) return null;
        var tls = ToplevelManager.toplevels.values;
        if (tls.length === 0) return null;

        var target = String(winId);
        var win = null;
        var list = windows;
        for (var i = 0; i < list.length; ++i) {
            if (list[i] && String(list[i].id) === target) {
                win = list[i];
                break;
            }
        }
        if (!win) return null;

        var wantApp = String(win.appId || "");
        var wantTitle = String(win.title || "");
        var wantAppLow = wantApp.toLowerCase();
        var wantTitleLow = wantTitle.toLowerCase();
        var best = null;
        var bestScore = -1;

        for (var j = 0; j < tls.length; ++j) {
            var tl = tls[j];
            if (!tl) continue;
            var tlApp = String(tl.appId || "");
            var tlTitle = String(tl.title || "");
            var score = 0;

            if (wantApp.length > 0 && tlApp === wantApp) score += 100;
            else if (wantAppLow.length > 0 && tlApp.toLowerCase() === wantAppLow) score += 80;
            else continue;

            if (wantTitle.length > 0 && tlTitle === wantTitle) score += 50;
            else if (wantTitleLow.length > 0 && tlTitle.toLowerCase() === wantTitleLow) score += 35;
            else if (wantTitleLow.length > 0 && (tlTitle.toLowerCase().indexOf(wantTitleLow) >= 0 || wantTitleLow.indexOf(tlTitle.toLowerCase()) >= 0)) score += 15;

            if (!!tl.activated === !!win.focused) score += 10;

            if (score > bestScore) {
                bestScore = score;
                best = tl;
            }
        }
        return best;
    }

    function focusWorkspace(wsId, index) {
        if (usingHost && typeof hostWm.focusWorkspace === "function") {
            hostWm.focusWorkspace(wsId);
            return;
        }
        if (standaloneHelperPath.length > 0) {
            Quickshell.execDetached([standaloneHelperPath, "focus-workspace", String(wsId), String(index || wsId)]);
        }
    }

    function focusWindow(winId) {
        if (usingHost && typeof hostWm.focusWindow === "function") {
            hostWm.focusWindow(winId);
            return;
        }
        if (standaloneHelperPath.length > 0) {
            Quickshell.execDetached([standaloneHelperPath, "focus-window", String(winId)]);
        }
    }

    function moveWindowToWorkspace(winId, wsId) {
        if (usingHost) {
            if (typeof hostWm.moveWindowToWorkspace === "function") {
                hostWm.moveWindowToWorkspace(winId, wsId);
                return;
            }
            if (typeof hostWm.moveToWorkspace === "function") {
                hostWm.moveToWorkspace(winId, wsId);
                return;
            }
        }
        if (standaloneHelperPath.length > 0) {
            Quickshell.execDetached([standaloneHelperPath, "move-window", String(winId), String(wsId)]);
        }
    }

    function closeWindow(winId) {
        if (usingHost && typeof hostWm.closeWindow === "function") {
            hostWm.closeWindow(winId);
            return;
        }
        if (standaloneHelperPath.length > 0) {
            Quickshell.execDetached([standaloneHelperPath, "close-window"]);
        }
    }

    function toggleNativeOverview() {
        if (usingHost) {
            Runtime.toggleOverview();
            return;
        }
        if (standaloneHelperPath.length > 0) {
            Quickshell.execDetached([standaloneHelperPath, "overview"]);
        }
    }

    readonly property Process _wmStream: Process {
        running: wm._hasStandaloneWm
        command: [wm.standaloneHelperPath, "stream"]
        stdout: SplitParser {
            onRead: (line) => wm._handleEvent(line)
        }
    }

    function _handleEvent(line) {
        try {
            var ev = JSON.parse(line);
            if (ev.HyprSnapshot) {
                var arr = ev.HyprSnapshot.workspaces || [];
                var aw = ev.HyprSnapshot.activeWindow || {};
                var activeWs = aw.workspace ? aw.workspace.id : -1;
                wm._nativeActiveTitle = String(aw.title || "");
                wm._nativeActiveAppId = String(aw.class || aw.initialClass || "");
                wm._nativeWorkspaces = arr.filter(function(w) { return w.id > 0; }).map(function(w) {
                    return {
                        id: w.id,
                        index: w.id,
                        name: String(w.name || w.id),
                        output: String(w.monitor || ""),
                        active: w.id === activeWs,
                        occupied: (w.windows || 0) > 0,
                        windowCount: Number(w.windows || 0),
                        fullscreen: false
                    };
                });
                return;
            }
            if (ev.WorkspacesChanged && Array.isArray(ev.WorkspacesChanged.workspaces)) {
                var rawWs = ev.WorkspacesChanged.workspaces;
                wm._nativeWorkspaces = rawWs.map(function(w) {
                    return {
                        id: w.id,
                        index: Number(w.idx || 1),
                        name: w.name ? String(w.name) : String(w.idx || 1),
                        output: String(w.output || ""),
                        active: !!w.is_active,
                        occupied: w.active_window_id !== null && w.active_window_id !== undefined,
                        windowCount: w.active_window_id ? 1 : 0,
                        fullscreen: false
                    };
                });
                for (var i = 0; i < rawWs.length; ++i) {
                    if (rawWs[i].is_focused) wm._nativeFocusedOutput = String(rawWs[i].output || "");
                }
            } else if (ev.WorkspaceActivated) {
                var aid = ev.WorkspaceActivated.id;
                wm._nativeWorkspaces = wm._nativeWorkspaces.map(function(w) {
                    var copy = Object.assign({}, w);
                    if (copy.id === aid) copy.active = true;
                    else if (ev.WorkspaceActivated.focused) copy.active = false;
                    return copy;
                });
            } else if (ev.WindowsChanged && Array.isArray(ev.WindowsChanged.windows)) {
                wm._applyWindows(ev.WindowsChanged.windows);
            } else if (ev.WindowOpenedOrChanged && ev.WindowOpenedOrChanged.window) {
                var wObj = ev.WindowOpenedOrChanged.window;
                var list = wm._nativeWindows.filter(function(x) { return x.id !== wObj.id; });
                list.push({
                    id: wObj.id,
                    appId: String(wObj.app_id || ""),
                    title: String(wObj.title || ""),
                    workspaceId: wObj.workspace_id,
                    output: "",
                    x: 0,
                    y: 0,
                    width: 0,
                    height: 0,
                    floating: !!wObj.is_floating,
                    fullscreen: false,
                    focused: !!wObj.is_focused,
                    focusOrder: 0,
                    toplevel: null
                });
                wm._nativeWindows = list;
                if (wObj.is_focused) {
                    wm._nativeActiveTitle = String(wObj.title || "");
                    wm._nativeActiveAppId = String(wObj.app_id || "");
                }
                wm._recomputeOccupancy();
            } else if (ev.WindowClosed) {
                var cid = ev.WindowClosed.id;
                wm._nativeWindows = wm._nativeWindows.filter(function(x) { return x.id !== cid; });
                wm._recomputeOccupancy();
            } else if (ev.WindowFocusChanged) {
                var fid = ev.WindowFocusChanged.id;
                wm._nativeWindows = wm._nativeWindows.map(function(x) {
                    var copy = Object.assign({}, x);
                    copy.focused = (copy.id === fid);
                    if (copy.focused) {
                        wm._nativeActiveTitle = copy.title;
                        wm._nativeActiveAppId = copy.appId;
                    }
                    return copy;
                });
            }
        } catch (e) {}
    }

    function _applyWindows(rawList) {
        wm._nativeWindows = rawList.map(function(w) {
            if (w.is_focused) {
                wm._nativeActiveTitle = String(w.title || "");
                wm._nativeActiveAppId = String(w.app_id || "");
            }
            return {
                id: w.id,
                appId: String(w.app_id || ""),
                title: String(w.title || ""),
                workspaceId: w.workspace_id,
                output: "",
                x: 0,
                y: 0,
                width: 0,
                height: 0,
                floating: !!w.is_floating,
                fullscreen: false,
                focused: !!w.is_focused,
                focusOrder: 0,
                toplevel: null
            };
        });
        wm._recomputeOccupancy();
    }

    function _recomputeOccupancy() {
        var counts = {};
        for (var i = 0; i < wm._nativeWindows.length; ++i) {
            var wid = wm._nativeWindows[i].workspaceId;
            if (wid !== null && wid !== undefined) counts[wid] = (counts[wid] || 0) + 1;
        }
        wm._nativeWorkspaces = wm._nativeWorkspaces.map(function(w) {
            var copy = Object.assign({}, w);
            copy.windowCount = counts[copy.id] || 0;
            copy.occupied = copy.windowCount > 0;
            return copy;
        });
    }
}
