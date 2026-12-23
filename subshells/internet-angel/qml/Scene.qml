/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Io
import "theme"
import "services"
import "ryoku"
import "modules/bar"
import "modules/controlCenter"
import "modules/launcher"
import "modules/notifications"
import "modules/overview"
import "modules/settings"
import "modules/wallpaperPicker"
import "modules/cheatsheet"
import "modules/powerMenu"
import "modules/widgets"

Scope {
    id: root
    required property var modelData

    readonly property bool primary: !!root.modelData && !!root.modelData.name
        && Quickshell.screens.length > 0 && !!Quickshell.screens[0]
        && root.modelData.name === Quickshell.screens[0].name

    RyokuAdapter {}

    Component.onCompleted: if (root.primary) Runtime.sceneMounted = true
    Component.onDestruction: if (root.primary) Runtime.sceneMounted = false

    LazyLoader {
        active: root.primary && Runtime.trayMenuOpen
        TrayMenuPopout {
            targetScreen: Runtime.targetScreen || root.modelData
            trayItem: Runtime.trayMenuItem
            anchorX: Runtime.trayMenuAnchorX
            onCloseRequested: {
                Runtime.trayMenuOpen = false;
                Runtime.trayMenuItem = null;
            }
        }
    }

    LazyLoader {
        active: root.primary && NotificationService.popups.length > 0 && !Runtime.controlCenterOpen
        ToastStack {
            targetScreen: root.modelData
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.controlHostedExternally && Runtime.controlCenterOpen
        ControlCenterPanel {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.controlCenterOpen
            onCloseRequested: Runtime.controlCenterOpen = false
        }
    }

    property bool _launcherClosing: false

    LazyLoader {
        active: root.primary && !Runtime.launcherHostedExternally && (Runtime.launcherOpen || root._launcherClosing)
        StartMenuOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.launcherOpen
            onCloseRequested: {
                root._launcherClosing = true;
                Runtime.launcherOpen = false;
            }
            onExitFinished: root._launcherClosing = false
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.overviewHostedExternally && Runtime.overviewOpen
        WorkspaceOverview {
            targetScreen: Runtime.targetScreen || root.modelData
            onCloseRequested: Runtime.overviewOpen = false
        }
    }

    LazyLoader {
        active: root.primary && Runtime.settingsOpen
        SettingsWindow {
            targetScreen: Runtime.targetScreen || root.modelData
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.wallpaperHostedExternally && Runtime.wallpaperOpen
        WallpaperPickerOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            onCloseRequested: Runtime.wallpaperOpen = false
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.cheatsheetHostedExternally && Runtime.cheatsheetOpen
        CheatsheetOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            onCloseRequested: Runtime.cheatsheetOpen = false
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.powerHostedExternally && Runtime.powerOpen
        PowerMenuOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            onCloseRequested: Runtime.powerOpen = false
        }
    }

    // Toggleable Windose 20 Desktop Windows from Taskbar
    LazyLoader {
        active: root.primary && Runtime.webcamOpen
        DesktopPopoutHost {
            targetScreen: Runtime.targetScreen || root.modelData
            widgetKind: "webcam"
            offsetRight: 24
            offsetBottom: 18
            onCloseRequested: Runtime.webcamOpen = false
        }
    }

    LazyLoader {
        active: root.primary && Runtime.jineOpen
        DesktopPopoutHost {
            targetScreen: Runtime.targetScreen || root.modelData
            widgetKind: "jine"
            offsetRight: Runtime.webcamOpen ? 410 : 24
            offsetBottom: 18
            onCloseRequested: Runtime.jineOpen = false
        }
    }

    LazyLoader {
        active: root.primary && Runtime.taskManagerOpen
        DesktopPopoutHost {
            targetScreen: Runtime.targetScreen || root.modelData
            widgetKind: "taskManager"
            offsetRight: 24
            offsetBottom: Runtime.webcamOpen ? 326 : 18
            onCloseRequested: Runtime.taskManagerOpen = false
        }
    }

    LazyLoader {
        active: root.primary && Runtime.calendarOpen
        DesktopPopoutHost {
            targetScreen: Runtime.targetScreen || root.modelData
            widgetKind: "calendar"
            offsetRight: 24
            offsetBottom: Runtime.webcamOpen ? 326 : 14
            onCloseRequested: Runtime.calendarOpen = false
        }
    }

    IpcHandler {
        target: root.primary ? "internet-angel" : ""
        function settings(): string { Runtime.openSettings(root.modelData); return "ok"; }
        function settingsPage(idx: int): string {
            Runtime.settingsPage = Math.max(0, Math.min(3, idx));
            Runtime.targetScreen = root.modelData;
            Runtime.settingsOpen = true;
            return "ok";
        }
        function closeSettings(): string { Runtime.settingsOpen = false; return "ok"; }
        function launcher(): string { Runtime.toggleLauncher(root.modelData); return "ok"; }
        function controlCenter(): string { Runtime.toggleControlCenter(root.modelData); return "ok"; }
        function overview(): string { Runtime.toggleOverview(root.modelData); return "ok"; }
        function wallpapers(): string { Runtime.toggleWallpapers(root.modelData); return "ok"; }
        function cheatsheet(): string { Runtime.toggleCheatsheet(root.modelData); return "ok"; }
        function power(): string { Runtime.togglePower(root.modelData); return "ok"; }
        function webcam(): string { Runtime.toggleWebcam(root.modelData); return "ok"; }
        function jine(): string { Runtime.toggleJine(root.modelData); return "ok"; }
        function taskManager(): string { Runtime.toggleTaskManager(root.modelData); return "ok"; }
        function calendar(): string { Runtime.toggleCalendar(root.modelData); return "ok"; }
        function toggleMode(): string { AmeStateService.toggleCharacterMode(); return Settings.ameMode; }
        function toggle(): string { Runtime.toggleControlCenter(root.modelData); return "ok"; }
    }
}
