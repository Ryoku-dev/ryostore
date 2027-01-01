/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/launcher"

// Ryoku modular launcher controller (`pyromaniac-launcher`).
Scope {
    id: root

    property bool open: false
    property bool mounted: false
    property string monitor: ""

    readonly property bool shown: open
    readonly property var surface: loader.item

    onOpenChanged: Runtime.launcherOpen = open

    function show(mon) {
        monitor = String(mon || "");
        Runtime.targetScreen = Runtime.screenFor(monitor);
        closeGuard.stop();
        mounted = true;
        open = true;
        Runtime.cityReact("launcher");
    }

    function hide() {
        if (!open && !mounted) return;
        open = false;
        closeGuard.restart();
    }

    function toggle(mon) {
        if (open) hide();
        else show(mon);
    }

    function search(text) {
        if (!open) show(monitor);
        if (loader.item && typeof loader.item.setQuery === "function")
            loader.item.setQuery(text);
    }

    function stateDump() {
        return { shown: shown, mounted: mounted, monitor: monitor };
    }

    function _finishClose() {
        closeGuard.stop();
        if (!open) mounted = false;
    }

    Component.onCompleted: Runtime.launcherHostedExternally = true
    Component.onDestruction: Runtime.launcherHostedExternally = false

    RyokuAdapter {}

    Timer {
        id: closeGuard
        interval: 900
        onTriggered: root._finishClose()
    }

    LazyLoader {
        id: loader
        active: root.mounted
        component: LauncherOverlay {
            targetScreen: Runtime.targetScreen
            open: root.open
            onCloseRequested: root.hide()
            onExitFinished: root._finishClose()
        }
    }
}
