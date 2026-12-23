/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/controlCenter"

Item {
    id: sidebar
    width: 0
    height: 0

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "right"

    signal closeRequested()

    readonly property bool _isTarget: !Runtime.targetScreen || !sidebar.screen
        || Runtime.targetScreen.name === sidebar.screen.name
    readonly property bool open: sidebar.active || (Runtime.controlCenterOpen && sidebar._isTarget)

    RyokuAdapter {}

    Component.onCompleted: Runtime.controlHostedExternally = true
    Component.onDestruction: {
        Runtime.controlHostedExternally = false;
        if (sidebar._isTarget) Runtime.controlCenterOpen = false;
    }

    LazyLoader {
        active: sidebar.open
        ControlCenterPanel {
            targetScreen: sidebar.screen || Runtime.targetScreen
            openRequested: sidebar.open
            onCloseRequested: {
                Runtime.controlCenterOpen = false;
                sidebar.closeRequested();
            }
        }
    }
}
