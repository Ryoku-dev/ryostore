/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: dock

    property var host: null
    property var _fallbackPins: ["firefox", "kitty", "org.gnome.Nautilus", "discord"]

    readonly property var pinnedIds: {
        if (host && host.pinnedApps) return host.pinnedApps;
        return _fallbackPins;
    }

    function setPinnedIds(ids) {
        if (host && typeof host.setPinnedApps === "function") {
            host.setPinnedApps(ids);
        } else {
            _fallbackPins = ids;
        }
    }

    function launchId(appId) {
        var entry = AppService.findById(appId);
        if (entry) {
            AppService.launch(entry);
        } else {
            Quickshell.execDetached(["sh", "-c", appId]);
        }
    }
}
