/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland

QtObject {
    id: wm

    property var hostWm: null
    readonly property bool usingHost: !!hostWm

    readonly property string provider: (usingHost && hostWm.provider) ? String(hostWm.provider) : "ryoku"
    readonly property int toplevelCount: ToplevelManager.toplevels && ToplevelManager.toplevels.values
        ? ToplevelManager.toplevels.values.length : 0

    readonly property var workspaces: {
        if (usingHost && hostWm.workspaces) {
            var out = [];
            var list = hostWm.workspaces;
            for (var i = 0; i < list.length; ++i) {
                var w = list[i];
                if (!w || w.special) continue;
                out.push({
                    id: w.id !== undefined ? w.id : (i + 1),
                    index: w.index !== undefined ? w.index : (i + 1),
                    name: w.name ? String(w.name) : String(w.index !== undefined ? w.index : (i + 1)),
                    output: w.output ? String(w.output) : "",
                    active: !!w.active,
                    occupied: !!w.occupied || (w.windows && w.windows > 0)
                });
            }
            return out;
        }
        return [];
    }

    readonly property var windows: {
        if (usingHost && hostWm.windows) {
            var out = [];
            var list = hostWm.windows;
            for (var i = 0; i < list.length; ++i) {
                var win = list[i];
                if (!win) continue;
                out.push({
                    id: win.id,
                    appId: String(win.appId || win["class"] || ""),
                    title: String(win.title || win.appId || "Window"),
                    workspaceId: win.workspaceId !== undefined ? win.workspaceId : win.workspace,
                    output: String(win.output || ""),
                    x: Number(win.x || 0),
                    y: Number(win.y || 0),
                    width: Number(win.width || 0),
                    height: Number(win.height || 0),
                    focused: !!win.focused || !!(win.toplevel && win.toplevel.activated),
                    toplevel: win.toplevel || null
                });
            }
            return out;
        }
        return [];
    }

    readonly property var focusedWindow: {
        if (usingHost) {
            var fw = hostWm.focusedWindow || hostWm.activeWindow;
            if (fw) {
                return {
                    title: String(fw.title || fw.appId || ""),
                    appId: String(fw.appId || fw["class"] || "")
                };
            }
        }
        return null;
    }

    // Works across Hyprland, niri, sway, river, and any Wayland compositor supporting foreign-toplevel capture
    function toplevelFor(winObj) {
        if (!winObj) return null;
        if (winObj.toplevel) return winObj.toplevel;
        var _dep = toplevelCount;
        if (!ToplevelManager.toplevels || !ToplevelManager.toplevels.values) return null;
        var tls = ToplevelManager.toplevels.values;
        if (tls.length === 0) return null;

        var wantApp = String(winObj.appId || "");
        var wantTitle = String(winObj.title || "");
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
            else if (wantTitle.length > 0 && tlTitle === wantTitle) score += 60;
            else continue;

            if (wantTitle.length > 0 && tlTitle === wantTitle) score += 50;
            else if (wantTitleLow.length > 0 && tlTitle.toLowerCase() === wantTitleLow) score += 35;
            else if (wantTitleLow.length > 0 && (tlTitle.toLowerCase().indexOf(wantTitleLow) >= 0
                || wantTitleLow.indexOf(tlTitle.toLowerCase()) >= 0)) score += 15;

            if (!!tl.activated === !!winObj.focused) score += 10;

            if (score > bestScore) {
                bestScore = score;
                best = tl;
            }
        }
        return best;
    }

    function focusWorkspace(wsId) {
        if (usingHost && typeof hostWm.focusWorkspace === "function") {
            hostWm.focusWorkspace(wsId);
        }
    }

    function focusWindow(winId) {
        if (usingHost && typeof hostWm.focusWindow === "function") {
            hostWm.focusWindow(winId);
        }
    }

    function moveWindowToWorkspace(winId, wsId) {
        if (!usingHost) return;
        if (typeof hostWm.moveWindowToWorkspace === "function") {
            hostWm.moveWindowToWorkspace(winId, wsId);
        } else if (typeof hostWm.moveToWorkspace === "function") {
            hostWm.moveToWorkspace(winId, wsId);
        }
    }

    function closeWindow(winId) {
        if (usingHost && typeof hostWm.closeWindow === "function") {
            hostWm.closeWindow(winId);
        }
    }
}
