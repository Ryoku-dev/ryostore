/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/overview"

// Ryoku modular overview controller (`pyromaniac-overview`).
Scope {
    id: root

    property bool open: false
    property bool mounted: false
    property string monitor: ""

    readonly property bool shown: open

    onOpenChanged: Runtime.overviewOpen = open

    function show(mon) {
        monitor = String(mon || "");
        Runtime.targetScreen = Runtime.screenFor(monitor);
        closeGuard.stop();
        mounted = true;
        open = true;
        Runtime.cityReact("overview");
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

    function stateDump() {
        return { shown: shown, mounted: mounted, monitor: monitor };
    }

    function _finishClose() {
        closeGuard.stop();
        if (!open) mounted = false;
    }

    Component.onCompleted: Runtime.overviewHostedExternally = true
    Component.onDestruction: Runtime.overviewHostedExternally = false

    RyokuAdapter {}

    Timer {
        id: closeGuard
        interval: 900
        onTriggered: root._finishClose()
    }

    LazyLoader {
        id: loader
        active: root.mounted
        component: OverviewOverlay {
            targetScreen: Runtime.targetScreen
            open: root.open
            onCloseRequested: root.hide()
            onExitFinished: root._finishClose()
        }
    }
}
