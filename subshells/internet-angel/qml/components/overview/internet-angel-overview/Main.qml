/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/overview"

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
        Runtime.overviewOpen = true;
    }

    function hide() {
        mounted = false;
        Runtime.overviewOpen = false;
    }

    function toggle(mon) {
        if (mounted) hide();
        else show(mon);
    }

    function stateDump() {
        return { shown: root.shown, monitor: root.targetScreen ? String(root.targetScreen.name || "") : "" };
    }

    RyokuAdapter {}

    Component.onCompleted: Runtime.overviewHostedExternally = true
    Component.onDestruction: {
        Runtime.overviewHostedExternally = false;
        Runtime.overviewOpen = false;
    }

    LazyLoader {
        active: root.mounted
        WorkspaceOverview {
            targetScreen: root.targetScreen
            onCloseRequested: root.hide()
        }
    }
}
