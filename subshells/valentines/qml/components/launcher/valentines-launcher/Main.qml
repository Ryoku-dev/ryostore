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

    RyokuAdapter {}

    Component.onCompleted: Runtime.launcherHostedExternally = true
    Component.onDestruction: Runtime.launcherHostedExternally = false

    function screenFor(mon) {
        for (var i = 0; i < Quickshell.screens.length; ++i) {
            if (Quickshell.screens[i].name === mon) return Quickshell.screens[i];
        }
        return Quickshell.screens[0] || null;
    }

    function show(mon) {
        closeSettler.stop();
        root.targetScreen = root.screenFor(mon);
        Runtime.targetScreen = root.targetScreen;
        root.closing = false;
        root.mounted = true;
        root.open = true;
        Runtime.launcherOpen = true;
    }

    function hide() {
        if (!root.open && !root.closing) return;
        root.closing = true;
        root.open = false;
        Runtime.launcherOpen = false;
        closeSettler.restart();
    }

    function finishClose() {
        closeSettler.stop();
        root.closing = false;
        if (!root.open) root.mounted = false;
    }

    function toggle(mon) { root.open ? root.hide() : root.show(mon); }

    function stateDump() {
        return {
            open: root.open,
            query: (surfaceLoader.item && surfaceLoader.item.query) ? surfaceLoader.item.query : "",
            resultCount: (surfaceLoader.item && surfaceLoader.item.results) ? surfaceLoader.item.results.length : 0,
            monitor: root.targetScreen ? root.targetScreen.name : ""
        };
    }

    function search(text) {
        if (surfaceLoader.item) surfaceLoader.item.setQuery(String(text || ""));
    }

    Timer {
        id: closeSettler
        interval: 900
        onTriggered: root.finishClose()
    }

    Loader {
        id: surfaceLoader
        active: root.mounted
        sourceComponent: SynthLauncherOverlay {
            targetScreen: root.targetScreen
            openRequested: root.open
            onCloseRequested: root.hide()
            onExitFinished: root.finishClose()
        }
    }
}
