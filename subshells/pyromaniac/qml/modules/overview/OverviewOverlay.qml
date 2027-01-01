/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../services"

// Full-screen overlay PanelWindow wrapping OverviewScene.
PanelWindow {
    id: win

    property var targetScreen: Runtime.targetScreen
    property bool open: false
    signal closeRequested()
    signal exitFinished()

    screen: targetScreen
    visible: true
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-overview"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    OverviewScene {
        anchors.fill: parent
        open: win.open
        outputName: win.targetScreen ? String(win.targetScreen.name || "") : ""
        onCloseRequested: win.closeRequested()
        onClosed: win.exitFinished()
    }
}
