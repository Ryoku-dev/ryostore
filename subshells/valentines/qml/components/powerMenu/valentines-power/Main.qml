/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/powerMenu"

Scope {
    id: root
    property bool open: false
    property bool mounted: false
    property var targetScreen: null
    readonly property bool shown: root.mounted

    RyokuAdapter {}

    Component.onCompleted: {
        Runtime.hostTogglePower = function(scr) {
            root.toggle(scr && scr.name ? scr.name : "");
        };
    }
    Component.onDestruction: {
        Runtime.hostTogglePower = null;
    }

    function screenFor(mon) {
        for (var i = 0; i < Quickshell.screens.length; ++i)
            if (Quickshell.screens[i].name === mon) return Quickshell.screens[i];
        return Quickshell.screens[0] || null;
    }
    function show(mon) {
        root.targetScreen = root.screenFor(mon);
        root.mounted = true;
        root.open = true;
        Runtime.powerOpen = true;
    }
    function hide() {
        root.open = false;
        root.mounted = false;
        Runtime.powerOpen = false;
    }
    function toggle(mon) { root.shown ? root.hide() : root.show(mon); }
    function stateDump() { return { shown: root.shown, monitor: root.targetScreen ? root.targetScreen.name : "" }; }

    LazyLoader {
        active: root.mounted
        PowerMenuOverlay {
            targetScreen: root.targetScreen
            onCloseRequested: root.hide()
        }
    }
}
