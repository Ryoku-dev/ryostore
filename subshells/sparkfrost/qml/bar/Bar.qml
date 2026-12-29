pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The top bar on every screen, in the style chosen in Settings → Bar.
Scope {
    id: root

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData

            screen: win.modelData
            // Game mode can take the bar away (Settings → Game mode).
            visible: !(ShellState.quiet && Settings.o.gameHideBar)
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: Math.round(Theme.barHeight * Theme.zoom)
            exclusiveZone: win.implicitHeight
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-bar"
            WlrLayershell.layer: Compositor.barLayer(win.modelData?.name ?? "")

            Component.onCompleted: ShellState.registerBar(win)
            Component.onDestruction: ShellState.unregisterBar(win)

            Scaled {
                BarContent {
                    anchors.fill: parent
                    screen: win.modelData
                }
            }
        }
    }
}
