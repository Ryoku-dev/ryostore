import QtQuick
import Quickshell
import Quickshell.Io
import "../../hakuspace/services"
import "../../hakuspace/components" as Components
import "../../hakuspace/components/base" as Base
import "../../hakuspace/components/taskmanager" as TaskManager

// Ryoku host, not upstream code: HakuSpace's floating utilities from upstream's
// EphemeralSurfaces (action layer, temp note, task manager, tray and app menus,
// notification centre). Every HakuSpace entry includes one; RyokuBridge lets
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
