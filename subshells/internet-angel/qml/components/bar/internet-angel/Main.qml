/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Quickshell.Io
import "../../../ryoku"
import "../../../services"
import "../../../modules/bar"
import "../../../modules/controlCenter"
import "../../../modules/launcher"
import "../../../modules/overview"
import "../../../modules/settings"
import "../../../modules/wallpaperPicker"
import "../../../modules/cheatsheet"
import "../../../modules/powerMenu"
import "../../../modules/widgets"

Scope {
    id: root
    required property var modelData
    readonly property var surfaces: [bar]

    readonly property bool primary: !!root.modelData && !!root.modelData.name
        && Quickshell.screens.length > 0 && !!Quickshell.screens[0]
        && root.modelData.name === Quickshell.screens[0].name
    readonly property bool ownOverlays: root.primary && !Runtime.sceneMounted

    RyokuAdapter {}

    WindoseTaskbar {
        id: bar
        targetScreen: root.modelData
    }

    LazyLoader {
        active: root.ownOverlays && Runtime.trayMenuOpen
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
        active: root.ownOverlays && !Runtime.controlHostedExternally && Runtime.controlCenterOpen
        ControlCenterPanel {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.controlCenterOpen
            onCloseRequested: Runtime.controlCenterOpen = false
        }
    }

    property bool _launcherClosing: false

    LazyLoader {
        active: root.ownOverlays && !Runtime.launcherHostedExternally && (Runtime.launcherOpen || root._launcherClosing)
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
        active: root.ownOverlays && !Runtime.overviewHostedExternally && Runtime.overviewOpen
        WorkspaceOverview {
            targetScreen: Runtime.targetScreen || root.modelData
            onCloseRequested: Runtime.overviewOpen = false
        }
    }

    LazyLoader {
        active: root.ownOverlays && Runtime.settingsOpen
        SettingsWindow { targetScreen: Runtime.targetScreen || root.modelData }
    }

    LazyLoader {
        active: root.ownOverlays && !Runtime.wallpaperHostedExternally && Runtime.wallpaperOpen
        WallpaperPickerOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            onCloseRequested: Runtime.wallpaperOpen = false
        }
    }

    LazyLoader {
        active: root.ownOverlays && !Runtime.cheatsheetHostedExternally && Runtime.cheatsheetOpen
        CheatsheetOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            onCloseRequested: Runtime.cheatsheetOpen = false
        }
    }

    LazyLoader {
        active: root.ownOverlays && !Runtime.powerHostedExternally && Runtime.powerOpen
        PowerMenuOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            onCloseRequested: Runtime.powerOpen = false
        }
    }

    LazyLoader {
        active: root.ownOverlays && Runtime.webcamOpen
        DesktopPopoutHost {
            targetScreen: Runtime.targetScreen || root.modelData
            widgetKind: "webcam"
            offsetRight: 24
            offsetBottom: 18
            onCloseRequested: Runtime.webcamOpen = false
        }
    }

    LazyLoader {
        active: root.ownOverlays && Runtime.jineOpen
        DesktopPopoutHost {
            targetScreen: Runtime.targetScreen || root.modelData
            widgetKind: "jine"
            offsetRight: Runtime.webcamOpen ? 410 : 24
            offsetBottom: 18
            onCloseRequested: Runtime.jineOpen = false
        }
    }

    LazyLoader {
        active: root.ownOverlays && Runtime.taskManagerOpen
        DesktopPopoutHost {
            targetScreen: Runtime.targetScreen || root.modelData
            widgetKind: "taskManager"
            offsetRight: 24
            offsetBottom: Runtime.webcamOpen ? 326 : 18
            onCloseRequested: Runtime.taskManagerOpen = false
        }
    }

    LazyLoader {
        active: root.ownOverlays && Runtime.calendarOpen
        DesktopPopoutHost {
            targetScreen: Runtime.targetScreen || root.modelData
            widgetKind: "calendar"
            offsetRight: 24
            offsetBottom: Runtime.webcamOpen ? 326 : 14
            onCloseRequested: Runtime.calendarOpen = false
        }
    }

    property bool _ipcDeferredReady: false
    Timer {
        interval: 1500
        running: root.primary && !Runtime.sceneMounted
        onTriggered: root._ipcDeferredReady = true
    }

    Loader {
        active: root._ipcDeferredReady && root.ownOverlays && !Runtime.sceneMounted
        sourceComponent: IpcHandler {
            target: "internet-angel"
            function settings(): string { Runtime.openSettings(root.modelData); return "ok"; }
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
}
