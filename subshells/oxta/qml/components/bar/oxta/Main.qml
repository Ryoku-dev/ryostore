import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../modules/shell"
import "../../../modules/corners"
import "../../../modules/components"
import "../../../modules/widgets/presets"
import "../../../modules/tools"
import "../../../modules/services"
import "../../../modules/globals"
import "../../../config"

// 0xta's bar entry, one per monitor. It is Ambxst's per-screen shell
// container from shell.qml: the unified panel (frame, bar, island and, when
// the whole 0xta desktop and 0xta's dock are selected, the dock), the screen
// corners and the exclusive-zone reservations. The island opens the
// launcher, dashboard, overview and power menu inline only when those parts
// are 0xta's own selections (Visibilities); otherwise Ryoku's routes open
// whatever the user picked.
Item {
    id: root

    required property var modelData

    UnifiedShellPanel {
        id: unifiedPanel
        targetScreen: root.modelData
    }

    Loader {
        active: Config.theme.enableCorners && Config.roundness > 0
        sourceComponent: ScreenCorners {
            screen: root.modelData
        }
    }

    ReservationWindows {
        screen: root.modelData
        barEnabled: {
            const list = (Config.bar && Config.bar.screenList !== undefined ? Config.bar.screenList : []);
            return (!list || list.length === 0 || list.indexOf(screen.name) !== -1);
        }
        barPosition: unifiedPanel.barPosition
        barPinned: unifiedPanel.pinned
        barSize: (unifiedPanel.barPosition === "left" || unifiedPanel.barPosition === "right") ? unifiedPanel.barTargetWidth : unifiedPanel.barTargetHeight
        barOuterMargin: unifiedPanel.barOuterMargin
        dockEnabled: unifiedPanel.dockEnabled
        dockPosition: unifiedPanel.dockPosition
        dockPinned: unifiedPanel.dockPinned
        dockHeight: unifiedPanel.dockHeight
        containBar: unifiedPanel.containBar
        frameEnabled: (Config.bar && Config.bar.frameEnabled !== undefined ? Config.bar.frameEnabled : false)
        frameThickness: (Config.bar && Config.bar.frameThickness !== undefined ? Config.bar.frameThickness : 6)
        sidebarEnabled: GlobalStates.assistantVisible && root.modelData.name === GlobalStates.assistantScreenName
        sidebarPinned: GlobalStates.assistantPinned
        sidebarWidth: GlobalStates.assistantWidth
        sidebarPosition: GlobalStates.assistantPosition
    }

    // Ambxst's shared right-click menu; the first bar instance provides it.
    ContextMenu {
        id: contextMenu
        screen: root.modelData
        Component.onCompleted: {
            if (!Visibilities.contextMenu)
                Visibilities.setContextMenu(contextMenu);
        }
        Component.onDestruction: {
            if (Visibilities.contextMenu === contextMenu)
                Visibilities.setContextMenu(null);
        }
    }

    // Ambxst's presets switcher (upstream shell.qml's presetsLoader): the bar's
    // magic wand opens it on the focused screen; applying a preset goes
    // through Ryoku (PresetsService).
    Loader {
        id: presetsLoader
        active: SuspendManager.wakeReady && (Visibilities.getForScreen(root.modelData.name) ? Visibilities.getForScreen(root.modelData.name).presets : false)
        sourceComponent: PresetsPopup {
            screen: root.modelData
        }
    }

    // Ambxst's screen record tool (upstream shell.qml's screenRecordLoader):
    // the tools menu's record button raises GlobalStates.screenRecordToolVisible.
    // It opens on the monitor focused at that moment, and only while 0xta's
    // recording part is the user's recording design (GlobalStates hands the
    // flag to Ryoku Capture otherwise). Ryoku Recorder records what it picks.
    Loader {
        id: screenRecordLoader

        // Latched when the flag rises, so a focus change never moves an open tool.
        property bool here: false
        readonly property bool focusedHere: {
            const focused = AxctlService.focusedMonitor;
            if (focused)
                return focused.name === root.modelData.name;
            return Quickshell.screens.length > 0 && Quickshell.screens[0].name === root.modelData.name;
        }

        active: SuspendManager.wakeReady && GlobalStates.screenRecordToolVisible && here
        sourceComponent: ScreenrecordTool {
            screen: root.modelData
        }

        onLoaded: {
            if (GlobalStates.screenRecordToolVisible && item) {
                item.open();
            }
        }

        Connections {
            target: GlobalStates
            function onScreenRecordToolVisibleChanged() {
                screenRecordLoader.here = GlobalStates.screenRecordToolVisible
                    && OxtaDesktop.mine("recording") && screenRecordLoader.focusedHere;
                if (screenRecordLoader.status === Loader.Ready) {
                    if (GlobalStates.screenRecordToolVisible) {
                        screenRecordLoader.item.open();
                    } else {
                        screenRecordLoader.item.close();
                    }
                }
            }
        }

        Connections {
            target: screenRecordLoader.item
            ignoreUnknownSignals: true
            function onVisibleChanged() {
                if (!screenRecordLoader.item.visible && GlobalStates.screenRecordToolVisible) {
                    GlobalStates.screenRecordToolVisible = false;
                }
            }
        }
    }

    // Ambxst's screenshot tool (upstream shell.qml's screenshotLoader): every
    // output opens one while GlobalStates.screenshotToolVisible is set; each
    // freezes its own frame and the window goes away when the tool closes.
    Loader {
        id: screenshotLoader
        active: GlobalStates.screenshotToolVisible
        sourceComponent: ScreenshotTool {
            targetScreen: root.modelData
        }
    }

    // Ambxst's screenshot preview (upstream shell.qml's screenshotOverlayLoader),
    // loaded only while a saved shot is previewed on this output.
    Loader {
        active: SuspendManager.wakeReady && Screenshot.previewPath !== "" && Screenshot.previewScreen === root.modelData.name
        sourceComponent: ScreenshotOverlay {
            targetScreen: root.modelData
        }
    }

    // Ryoku's own surfaces keep clear of the edge the bar sits on.
    Binding {
        target: Ryoku.Shells
        property: "activeBarEdge"
        value: Config.bar.position
    }

    // Ambxst's run table answers 0xta's IPC target (`qs -c shell ipc call oxta run
    // <cmd>`) while the bar is in use; the singleton is created on first use.
    Component.onCompleted: GlobalShortcuts.mediaSeekStepMs
}
