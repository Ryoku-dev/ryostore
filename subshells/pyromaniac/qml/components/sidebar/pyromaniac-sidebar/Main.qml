/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/bar"

// Ryoku control menu (`sidebar`, Super+Escape, route `sidebar-left`).
// Delegates to the Matchbox ControlCenter window so it opens in its own
// Overlay PanelWindow (never inside Sidebar.qml's async Loader) and never
// double-mounts when Pyromaniac's TopBar is already active.
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "right"

    signal closeRequested()

    implicitWidth: 1
    implicitHeight: 1

    property bool _lastActive: false
    property bool _ccMounted: false

    function _trigger() {
        Runtime.toggleControlCenter(root.screen);
        Qt.callLater(function() { root.closeRequested(); });
    }

    onActiveChanged: {
        if (root.active && !root._lastActive) {
            root._lastActive = true;
            root._trigger();
        } else if (!root.active) {
            root._lastActive = false;
        }
    }

    Component.onCompleted: {
        if (root.active) {
            root._lastActive = true;
            root._trigger();
        }
    }

    RyokuAdapter {}

    Connections {
        target: Runtime
        function onControlCenterOpenChanged() {
            if (Runtime.controlCenterBarHosts > 0) return;
            if (Runtime.controlCenterOpen) {
                ccCloseGuard.stop();
                root._ccMounted = true;
            } else {
                ccCloseGuard.restart();
            }
        }
    }

    Timer {
        id: ccCloseGuard
        interval: 360
        onTriggered: if (!Runtime.controlCenterOpen) root._ccMounted = false
    }

    LazyLoader {
        active: Runtime.controlCenterBarHosts === 0 && root._ccMounted
        component: ControlCenter {
            targetScreen: Runtime.targetScreen || root.screen
            open: Runtime.controlCenterOpen
            onCloseRequested: Runtime.controlCenterOpen = false
            onExitFinished: {
                ccCloseGuard.stop();
                if (!Runtime.controlCenterOpen) root._ccMounted = false;
            }
        }
    }
}
