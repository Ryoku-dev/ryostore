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
    readonly property bool open: Runtime.controlCenterOpen

    signal closeRequested()

    width: 0
    height: 0

    RyokuAdapter {}

    Component.onCompleted: Runtime.controlHostedExternally = true
    Component.onDestruction: Runtime.controlHostedExternally = false

    onActiveChanged: {
        if (active) {
            Runtime.targetScreen = screen || Runtime.targetScreen;
            Runtime.controlCenterOpen = true;
        } else if (Runtime.controlCenterOpen) {
            Runtime.controlCenterOpen = false;
        }
    }

    onOpenChanged: {
        if (sidebar.active && !sidebar.open) sidebar.closeRequested();
    }

    LazyLoader {
        active: sidebar.open
        ControlCenterPanel {
            targetScreen: sidebar.screen || Runtime.targetScreen
        }
    }
}
