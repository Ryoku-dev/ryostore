/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/controlCenter"

Item {
    id: sidebar
    property var screen
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "right"
    readonly property bool _isTarget: !Runtime.targetScreen || !sidebar.screen
        || (!!Runtime.targetScreen.name && !!sidebar.screen.name && Runtime.targetScreen.name === sidebar.screen.name)
    readonly property bool open: sidebar.active || (Runtime.controlCenterOpen && sidebar._isTarget)
    property bool _closing: false

    signal closeRequested()

    width: 0
    height: 0

    RyokuAdapter {}

    Component.onCompleted: Runtime.controlHostedExternally = true
    Component.onDestruction: {
        if (sidebar._isTarget && Runtime.controlCenterOpen) Runtime.controlCenterOpen = false;
        Runtime.controlHostedExternally = false;
    }

    onActiveChanged: {
        if (active) {
            sidebar._closing = false;
            if (sidebar.screen) Runtime.targetScreen = sidebar.screen;
            Runtime.controlCenterOpen = true;
        } else if (sidebar.open && sidebar._isTarget) {
            sidebar._closing = true;
            Runtime.controlCenterOpen = false;
        }
    }

    onOpenChanged: {
        if (sidebar.open) {
            sidebar._closing = false;
        } else if (sidebar.active) {
            sidebar.closeRequested();
        }
    }

    LazyLoader {
        active: sidebar.open || sidebar._closing
        ControlCenterPanel {
            targetScreen: sidebar.screen || Runtime.targetScreen
            openRequested: sidebar.open
            onCloseRequested: {
                sidebar._closing = true;
                if (sidebar._isTarget) Runtime.controlCenterOpen = false;
                if (sidebar.active) sidebar.closeRequested();
            }
            onExitFinished: {
                sidebar._closing = false;
                if (sidebar._isTarget && !sidebar.active) Runtime.controlCenterOpen = false;
            }
        }
    }
}
