pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../modules/dock"
import "../../../modules/services"
import "../../../config"

// 0xta's dock (upstream DockContent: pinned and running apps, the pin and
// overview buttons, the default and floating themes, hover reveal) as a Ryoku
// dock design. Ryoku's UniversalDockHost creates one entry per monitor.
// - With the whole 0xta desktop selected, the unified panel draws the dock in
//   upstream's own place, so this entry stays empty.
// - With upstream's "integrated" theme and the 0xta bar on screen, the bar
//   draws the dock as one of its segments.
// - Otherwise the dock gets the window upstream's Dock.qml defines for it; with
//   no 0xta bar to sit in, the integrated theme draws as the default one.
// Upstream's own settings (oxta.dock.*) pick its monitors, edge and reveal.
Item {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: dockLoader.item

    readonly property bool inPanel: OxtaDesktop.hosted("dock")
    readonly property bool inBar: OxtaDesktop.barActive && (Config.dock.theme ?? "default") === "integrated"
    readonly property bool onThisScreen: {
        if (!root.screen)
            return false;
        const list = Config.dock.screenList;
        return !list || list.length === 0 || list.indexOf(root.screen.name) !== -1;
    }

    Loader {
        id: dockLoader

        active: Config.dockReady && (Config.dock.enabled ?? false) && (root.surfaceVisible || root.stageEditing)
            && !root.inPanel && !root.inBar && root.onThisScreen

        // Upstream Dock.qml's per-screen window.
        sourceComponent: PanelWindow {
            id: dockWindow

            screen: root.screen

            readonly property alias reveal: dockContent.reveal

            anchors {
                bottom: dockContent.isBottom
                left: dockContent.isLeft
                right: dockContent.isRight
            }

            exclusiveZone: (dockContent.pinned && dockContent.barPinned && !dockContent.activeWindowFullscreen) ? dockContent.dockSize + dockContent.totalMargin : 0

            implicitWidth: dockContent.implicitWidth
            implicitHeight: dockContent.implicitHeight

            WlrLayershell.namespace: "ryoku:oxta-dock"
            WlrLayershell.layer: WlrLayer.Overlay
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore

            mask: Region {
                item: dockContent.dockHitbox
            }

            DockContent {
                id: dockContent
                anchors.fill: parent
                screen: dockWindow.screen

                // Upstream's unified panel registers its dock per screen; this
                // window does too, so 0xta's recording part keeps clear of it.
                Component.onCompleted: Visibilities.registerDock(dockWindow.screen.name, dockContent)
                Component.onDestruction: {
                    if (Visibilities.getDockForScreen(dockWindow.screen.name) === dockContent)
                        Visibilities.unregisterDock(dockWindow.screen.name);
                }
            }
        }
    }
}
