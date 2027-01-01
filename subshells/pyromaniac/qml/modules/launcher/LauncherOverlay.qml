/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../services"

// Full-screen overlay PanelWindow wrapping LauncherScene.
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
    WlrLayershell.namespace: "pyromaniac-launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    function setQuery(text) {
        scene.query = String(text || "");
    }

    LauncherScene {
        id: scene
        anchors.fill: parent
        open: win.open
        onCloseRequested: win.closeRequested()
        onClosed: win.exitFinished()
    }
}
