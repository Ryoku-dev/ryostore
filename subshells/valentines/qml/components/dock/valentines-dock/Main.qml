/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../services"
import "../../../modules/dock"

Item {
    id: root
    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    property bool _dockMenuMounted: false
    readonly property var surface: dockLoader.item

    RyokuAdapter {}

    Connections {
        target: Runtime
        function onDockMenuOpenChanged() {
            if (Runtime.dockMenuOpen && Runtime.targetScreen && root.screen
                    && !!Runtime.targetScreen.name && !!root.screen.name
                    && Runtime.targetScreen.name === root.screen.name) {
                root._dockMenuMounted = true;
            }
        }
    }

    Component.onDestruction: {
        if (Runtime.dockMenuOpen && Runtime.targetScreen && root.screen
                && !!Runtime.targetScreen.name && !!root.screen.name
                && Runtime.targetScreen.name === root.screen.name) {
            Runtime.dockMenuOpen = false;
        }
    }

    Loader {
        id: dockLoader
        active: (root.surfaceVisible || root.stageEditing) && !!root.screen
        sourceComponent: FloatingDock {
            targetScreen: root.screen
            hostManaged: true
            hostVisible: root.surfaceVisible || root.stageEditing
            forceReveal: root.stageEditing || Runtime.dockForceReveal
        }
    }

    LazyLoader {
        id: dockMenuLoader
        active: root._dockMenuMounted
        DockMenuPopout {
            targetScreen: Runtime.targetScreen || root.screen
            openRequested: Runtime.dockMenuOpen && Runtime.targetScreen && root.screen
                && !!Runtime.targetScreen.name && !!root.screen.name
                && Runtime.targetScreen.name === root.screen.name
            dockMenuItem: Runtime.dockMenuItem
            anchorX: Runtime.dockMenuAnchorX
            dockX: Runtime.dockMenuDockX
            dockW: Runtime.dockMenuDockW
            onCloseRequested: {
                if (Runtime.dockMenuOpen && Runtime.targetScreen && root.screen
                        && !!Runtime.targetScreen.name && !!root.screen.name
                        && Runtime.targetScreen.name === root.screen.name) {
                    Runtime.dockMenuOpen = false;
                }
            }
            onExitFinished: {
                root._dockMenuMounted = false;
                if (!Runtime.dockMenuOpen) Runtime.dockMenuItem = null;
            }
        }
    }
}
