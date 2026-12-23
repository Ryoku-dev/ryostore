/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/wallpaperPicker"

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
        Runtime.wallpaperOpen = true;
    }

    function hide() {
        mounted = false;
        Runtime.wallpaperOpen = false;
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
        Runtime.wallpaperHostedExternally = true;
        Runtime.hostToggleWallpapers = function(scr) { root.toggle(scr && scr.name ? scr.name : ""); };
    }
    Component.onDestruction: {
        Runtime.wallpaperHostedExternally = false;
        Runtime.hostToggleWallpapers = null;
        Runtime.wallpaperOpen = false;
    }

    LazyLoader {
        active: root.mounted
        WallpaperPickerOverlay {
            targetScreen: root.targetScreen
            onCloseRequested: root.hide()
        }
    }
}
