/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

/**
 * Neutral dock contract shared by FloatingDock and DockMenuPopout.
 *
 * In Ryoku host mode RyokuAdapter injects the host's live Dock singleton so
 * pins, launch/activate and close-all follow the host store. In standalone
 * mode pins persist in Settings.dockPinned and actions route through
 * AppService / WmBridge.
 */
Singleton {
    id: dockSvc

    property var host: null

    readonly property var pins: {
        if (host && typeof host.pinnedOrStarter === "function") {
            void host.configRevision;
            var hosted = host.pinnedOrStarter();
            return Array.isArray(hosted) ? hosted : [];
        }
        return Array.isArray(Settings.dockPinned) ? Settings.dockPinned : [];
    }

    function canonicalId(appId) {
        if (!appId) return "";
        if (host && typeof host.canonicalId === "function") {
            var hosted = host.canonicalId(appId);
            if (hosted) return String(hosted);
        }
        return String(appId).replace(/\.desktop$/i, "");
    }

    function sameId(a, b) {
        if (!a || !b) return false;
        var la = String(a).toLowerCase();
        var lb = String(b).toLowerCase();
        var ca = canonicalId(a).toLowerCase();
        var cb = canonicalId(b).toLowerCase();
        return ca.length > 0 && ca === cb || la === lb
            || la === lb + ".desktop" || lb === la + ".desktop";
    }

    function _matchesWindow(appId, windowAppId) {
        if (!appId || !windowAppId) return false;
        if (sameId(appId, windowAppId)) return true;
        var key = String(appId).toLowerCase();
        var aid = String(windowAppId).toLowerCase();
        return aid === key || aid.indexOf(key) >= 0
            || (key.indexOf(aid) >= 0 && aid.length > 2);
    }

    function isPinned(appId) {
        if (!appId) return false;
        var list = pins || [];
        for (var i = 0; i < list.length; ++i) {
            if (sameId(list[i], appId)) return true;
        }
        return false;
    }

    function togglePin(appId) {
        if (!appId) return;
        if (host && typeof host.togglePin === "function") {
            host.togglePin(String(appId));
            return;
        }
        var arr = Array.isArray(Settings.dockPinned) ? Settings.dockPinned.slice() : [];
        var next = [];
        var removed = false;
        for (var i = 0; i < arr.length; ++i) {
            if (sameId(arr[i], appId)) removed = true;
            else next.push(arr[i]);
        }
        if (!removed) next.push(String(appId));
        Settings.dockPinned = next;
    }

    function runningCount(appId) {
        if (!appId) return 0;
        var wins = WmBridge.windows || [];
        var count = 0;
        for (var i = 0; i < wins.length; ++i) {
            if (_matchesWindow(appId, wins[i].appId)) count++;
        }
        return count;
    }

    function activate(appId) {
        if (!appId) return;
        if (host && typeof host.activate === "function") {
            host.activate(String(appId));
            return;
        }
        var wants = runningCount(appId);
        if (wants > 0) {
            var wins = WmBridge.windows || [];
            for (var i = 0; i < wins.length; ++i) {
                if (_matchesWindow(appId, wins[i].appId)) {
                    WmBridge.focusWindow(wins[i].id);
                    return;
                }
            }
        }
        launch(appId);
    }

    function launch(appId) {
        if (!appId) return;
        if (host && typeof host.launch === "function") {
            host.launch(String(appId));
            return;
        }
        AppService.launchId(appId);
    }

    function closeAll(appId) {
        if (!appId) return;
        if (host && typeof host.closeAll === "function") {
            host.closeAll(String(appId));
            return;
        }
        var wins = WmBridge.windows || [];
        for (var i = 0; i < wins.length; ++i) {
            if (_matchesWindow(appId, wins[i].appId)) {
                WmBridge.closeWindow(wins[i].id);
            }
        }
    }
}
