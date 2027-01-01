/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/power"

// Ryoku modular power menu controller (`pyromaniac-power-menu`).
Item {
    id: root

    property bool shown: false
    property bool _mounted: false
    property var _screen: null

    width: 0; height: 0

    function _resolveScreen(mon) {
        const list = Quickshell.screens || [];
        if (list.length === 0) return null;
        const want = String(mon || "");
        for (let i = 0; i < list.length; i++)
            if (String(list[i].name || "") === want) return list[i];
        return list[0];
    }

    function show(mon) {
        root._screen = root._resolveScreen(mon);
        closeGuard.stop();
        root._mounted = true;
        root.shown = true;
    }
    function hide() {
        root.shown = false;
        closeGuard.restart();
    }
    function toggle(mon) {
        if (root.shown) root.hide();
        else root.show(mon);
    }

    Timer { id: closeGuard; interval: 320; onTriggered: if (!root.shown) root._mounted = false }

    RyokuAdapter {}

    LazyLoader {
        active: root._mounted
        component: PyroPowerMenu {
            targetScreen: root._screen
            open: root.shown
            onCloseRequested: root.hide()
            onExitFinished: {
                closeGuard.stop();
                if (!root.shown) root._mounted = false;
            }
        }
    }
}
