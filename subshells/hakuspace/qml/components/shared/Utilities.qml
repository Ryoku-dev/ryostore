import QtQuick
import Quickshell
import Quickshell.Io
import "../../hakuspace/services"
import "../../hakuspace/components" as Components
import "../../hakuspace/components/base" as Base
import "../../hakuspace/components/taskmanager" as TaskManager

// Ryoku host, not upstream code: HakuSpace's floating utilities from upstream's
// EphemeralSurfaces (action layer, temp note, task manager, tray and app menus,
// notification centre, app previews, centre prompt, work area tooltips). Every HakuSpace entry includes one; RyokuBridge lets
// only the first loaded draw them, so a full desktop hosts them once. The
// others keep an empty screen list and a disabled IPC handler.
Item {
    id: root
    readonly property bool owner: RyokuBridge.utilityOwner === root
    Component.onCompleted: RyokuBridge.claimUtilities(root)
    Component.onDestruction: RyokuBridge.releaseUtilities(root)

    Variants {
        model: root.owner ? Quickshell.screens : []
        Item {
            id: host
            required property var modelData
            // Upstream shows its centre prompt while the top bar is hidden. Ryoku's
            // notification column draws the popups, so they do not count here.
            readonly property bool centerPromptWanted: ChromeLayout.topBarMode
                && ChromeLayout.statusBarAutoHide
                && !BarTransitionState.active
                && CenterState.promptVisible
                && !CenterState.osdVisible && CenterState.osdExpansion === 0
                && !UiState.dashboardVisuallyActive
                && !(UiState.activePanel === "hakumenu" && UiState.hakuMenuMode !== "closed" && UiState.hakuMenuScreenName === host.modelData.name)
                && !ScreenGeometry.isStatusBarRevealed("top", host.modelData.name)
            Base.LifecycleLoader {
                requested: UiState.activePanel === "actionMenu" && UiState.actionMenuScreenName === host.modelData.name
                Components.ActionMenuPanel { modelData: host.modelData }
            }
            Base.LifecycleLoader {
                requested: UiState.tempNoteOpen && UiState.tempNoteScreenName === host.modelData.name
                Components.TempNoteOverlay { modelData: host.modelData }
            }
            Components.TaskManagerHost { modelData: host.modelData }
            Base.LifecycleLoader {
                requested: TaskManagerOverlayState.screenHasOverlayOrDrag(host.modelData.name)
                TaskManager.TaskManagerOverlayMonitor { modelData: host.modelData }
            }
            Base.LifecycleLoader {
                requested: UiState.activePanel === "tray" && !!UiState.trayMenu && UiState.trayMenu.screenName === host.modelData.name
                Components.TrayMenuPanel { modelData: host.modelData }
            }
            Base.LifecycleLoader {
                requested: UiState.activePanel === "appMenu" && !!UiState.appMenu && UiState.appMenu.screenName === host.modelData.name
                Components.AppBarMenuPanel { modelData: host.modelData }
            }
            Base.LifecycleLoader {
                requested: AppBarPreviewService.open && AppBarPreviewService.screenName === host.modelData.name
                Components.AppBarPreviewPanel { modelData: host.modelData }
            }
            Base.LifecycleLoader {
                requested: host.centerPromptWanted
                Components.CenterPromptOverlay { modelData: host.modelData; wanted: host.centerPromptWanted }
            }
            Base.LifecycleLoader {
                requested: TooltipManager.workareaRequestedFor(host.modelData.name)
                Components.WorkareaTooltipHost { modelData: host.modelData }
            }
            Base.LifecycleLoader {
                requested: UiState.activePanel === "notifications" && !!UiState.notificationPanel && UiState.notificationPanel.screenName === host.modelData.name
                Components.NotificationCenterPanel { modelData: host.modelData }
            }
        }
    }
    // The item's own verbs (`qs -c shell ipc call hakuspace <verb>`); see data/KEYBINDINGS.md.
    IpcHandler {
        target: "hakuspace"
        enabled: root.owner
        function tempNote(): void { UiState.toggleTempNote(RyokuBridge.focusedScreen()) }
        function taskManager(): void { UiState.toggleTaskManager(RyokuBridge.focusedScreen()) }
        function notifications(): void { UiState.toggleNotifications(RyokuBridge.focusedScreen(), null) }
        function windowNext(): void { WindowNavigator.step(1) }
        function windowPrevious(): void { WindowNavigator.step(-1) }
        function windowCommit(): void { WindowNavigator.commitSwitcher() }
    }
}
