/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/launcher"

Scope {
    id: root

    property bool open: false
    property bool closing: false
    property bool mounted: false
    property var targetScreen: null
    readonly property bool shown: root.open || root.closing
    readonly property var surface: surfaceLoader.item

    function screenFor(mon) {
        for (var i = 0; i < Quickshell.screens.length; ++i)
            if (Quickshell.screens[i].name === mon) return Quickshell.screens[i];
        return Quickshell.screens[0] || null;
    }

    function show(mon) {
        closeSettler.stop();
        targetScreen = screenFor(mon);
        Runtime.targetScreen = targetScreen;
        closing = false;
        mounted = true;
        open = true;
        Runtime.launcherOpen = true;
    }

    function hide() {
        if (!open && !closing) return;
        closing = true;
        open = false;
        Runtime.launcherOpen = false;
        closeSettler.restart();
    }

    function finishClose() {
        closeSettler.stop();
        closing = false;
        if (!open) mounted = false;
    }

    function toggle(mon) {
        if (open) hide();
        else show(mon);
    }

    function search(text) {
        if (surfaceLoader.item && typeof surfaceLoader.item.setQuery === "function") {
            surfaceLoader.item.setQuery(String(text || ""));
        }
    }

    function stateDump() {
        return {
            open: root.open,
            query: surfaceLoader.item ? String(surfaceLoader.item.query || "") : "",
            resultCount: surfaceLoader.item && surfaceLoader.item.results ? surfaceLoader.item.results.length : 0,
            monitor: root.targetScreen ? String(root.targetScreen.name || "") : ""
        };
    }

    RyokuAdapter {}

    Component.onCompleted: Runtime.launcherHostedExternally = true
    Component.onDestruction: {
        Runtime.launcherHostedExternally = false;
        Runtime.launcherOpen = false;
    }

    Timer {
        id: closeSettler
        interval: 260
        repeat: false
        onTriggered: root.finishClose()
    }

    Loader {
        id: surfaceLoader
        active: root.mounted
        sourceComponent: StartMenuOverlay {
            targetScreen: root.targetScreen
            openRequested: root.open
            onCloseRequested: root.hide()
            onExitFinished: root.finishClose()
        }
    }
}
