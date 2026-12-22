/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/cheatsheet"

Scope {
    id: root

    property bool mounted: false
    property var targetScreen: null
    readonly property bool shown: root.mounted

    function screenFor(mon) {
        for (var i = 0; i < Quickshell.screens.length; ++i)
            if (Quickshell.screens[i].name === mon) return Quickshell.screens[i];
        return Quickshell.screens[0] || null;
    }

    function show(mon) {
        targetScreen = screenFor(mon);
        Runtime.targetScreen = targetScreen;
        mounted = true;
        Runtime.cheatsheetOpen = true;
    }

    function hide() {
        mounted = false;
        Runtime.cheatsheetOpen = false;
    }

    function toggle(mon) {
        if (mounted) hide();
        else show(mon);
    }

    function stateDump() {
        return { shown: root.shown, monitor: root.targetScreen ? String(root.targetScreen.name || "") : "" };
    }

    RyokuAdapter {}

    Component.onCompleted: {
        Runtime.cheatsheetHostedExternally = true;
        Runtime.hostToggleCheatsheet = function(scr) { root.toggle(scr && scr.name ? scr.name : ""); };
    }
    Component.onDestruction: {
        Runtime.cheatsheetHostedExternally = false;
        Runtime.hostToggleCheatsheet = null;
        Runtime.cheatsheetOpen = false;
    }

    LazyLoader {
        active: root.mounted
        CheatsheetOverlay {
            targetScreen: root.targetScreen
            onCloseRequested: root.hide()
        }
    }
}
