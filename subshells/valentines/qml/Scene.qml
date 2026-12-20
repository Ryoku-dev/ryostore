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

Scope {
    id: root
    required property var modelData

    readonly property bool primary: !!root.modelData && !!root.modelData.name
        && Quickshell.screens.length > 0 && !!Quickshell.screens[0]
        && root.modelData.name === Quickshell.screens[0].name

    property bool _ipodClosing: false
    property bool _synthClosing: false
    property bool _ccClosing: false
    property bool _stageMounted: false
    property bool _trayMenuMounted: false

    Connections {
        target: Runtime
        function onStageOpenChanged() { if (Runtime.stageOpen) root._stageMounted = true; }
        function onTrayMenuOpenChanged() { if (Runtime.trayMenuOpen) root._trayMenuMounted = true; }
    }

    RyokuAdapter {}

    Component.onCompleted: if (root.primary) Runtime.sceneMounted = true
    Component.onDestruction: if (root.primary) Runtime.sceneMounted = false

    LazyLoader {
        active: root.primary && root._stageMounted
        StagePopout {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.stageOpen
            onCloseRequested: Runtime.stageOpen = false
            onExitFinished: root._stageMounted = false
        }
    }

    LazyLoader {
        active: root.primary && root._trayMenuMounted
        TrayMenuPopout {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.trayMenuOpen
            trayItem: Runtime.trayMenuItem
            anchorX: Runtime.trayMenuAnchorX
            onCloseRequested: Runtime.trayMenuOpen = false
            onExitFinished: {
                root._trayMenuMounted = false;
                if (!Runtime.trayMenuOpen) Runtime.trayMenuItem = null;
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
        active: root.primary && !Runtime.controlHostedExternally && (Runtime.controlCenterOpen || root._ccClosing)
        ControlCenterPanel {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.controlCenterOpen
            onCloseRequested: {
                root._ccClosing = true;
                Runtime.controlCenterOpen = false;
            }
            onExitFinished: root._ccClosing = false
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.overviewHostedExternally && Runtime.overviewOpen
        WorkspaceOverview { targetScreen: Runtime.targetScreen || root.modelData }
    }

    LazyLoader {
        active: root.primary && Runtime.settingsOpen
        SettingsWindow { targetScreen: Runtime.targetScreen || root.modelData }
    }

    LazyLoader {
        active: root.primary && !Runtime.hostToggleWallpapers && Runtime.wallpaperOpen
        PosterWallpaperPicker { targetScreen: Runtime.targetScreen || root.modelData }
    }

    LazyLoader {
        active: root.primary && !Runtime.hostToggleCheatsheet && Runtime.cheatsheetOpen
        NotebookCheatsheet { targetScreen: Runtime.targetScreen || root.modelData }
    }

    LazyLoader {
        active: root.primary && !Runtime.hostTogglePower && Runtime.powerOpen
        PowerMenuOverlay { targetScreen: Runtime.targetScreen || root.modelData }
    }

    LazyLoader {
        active: root.primary && (Runtime.ipodOpen || root._ipodClosing)
        LauncherOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.ipodOpen
            onCloseRequested: {
                root._ipodClosing = true;
                Runtime.ipodOpen = false;
            }
            onExitFinished: root._ipodClosing = false
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.launcherHostedExternally && (Runtime.launcherOpen || root._synthClosing)
        SynthLauncherOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.launcherOpen
            onCloseRequested: {
                root._synthClosing = true;
                Runtime.launcherOpen = false;
            }
            onExitFinished: root._synthClosing = false
        }
    }

    IpcHandler {
        target: root.primary ? "valentines" : ""
        function settings(): string { Runtime.openSettings(root.modelData); return "ok"; }
        function settingsPage(idx: int): string {
            Runtime.settingsPage = Math.max(0, Math.min(5, idx));
            Runtime.targetScreen = root.modelData;
            Runtime.settingsOpen = true;
            return "ok";
        }
        function closeSettings(): string { Runtime.settingsOpen = false; return "ok"; }
        function wallpapers(): string { Runtime.toggleWallpapers(root.modelData); return "ok"; }
        function cheatsheet(): string { Runtime.toggleCheatsheet(root.modelData); return "ok"; }
        function power(): string { Runtime.togglePower(root.modelData); return "ok"; }
        function stage(): string { Runtime.toggleStage(root.modelData); return "ok"; }
        function controlCenter(): string {
            if (Runtime.controlCenterOpen) {
                root._ccClosing = true;
                Runtime.controlCenterOpen = false;
            } else {
                root._ccClosing = false;
                Runtime.closeAllPopouts();
                Runtime.targetScreen = root.modelData;
                Runtime.controlCenterOpen = true;
            }
            return "ok";
        }
        function overview(): string {
            if (Runtime.overviewHostedExternally) {
                Runtime.toggleOverview(root.modelData);
                return "ok";
            }
            var next = !Runtime.overviewOpen;
            Runtime.closeAllPopouts();
            Runtime.targetScreen = root.modelData;
            Runtime.overviewOpen = next;
            return "ok";
        }
        function ipod(): string {
            if (Runtime.ipodOpen) {
                root._ipodClosing = true;
                Runtime.ipodOpen = false;
            } else {
                root._ipodClosing = false;
                Runtime.closeAllPopouts();
                Runtime.targetScreen = root.modelData;
                Runtime.ipodOpen = true;
            }
            return "ok";
        }
        function launcher(): string {
            if (Runtime.launcherHostedExternally) {
                Runtime.toggleLauncher(root.modelData);
                return "ok";
            }
            if (Runtime.launcherOpen) {
                root._synthClosing = true;
                Runtime.launcherOpen = false;
            } else {
                root._synthClosing = false;
                Runtime.closeAllPopouts();
                Runtime.targetScreen = root.modelData;
                Runtime.launcherOpen = true;
            }
            return "ok";
        }
        function overviewLayout(mode: string): string {
            var m = (mode === "wall") ? "wall" : "arc";
            Runtime.overviewLayout = m;
            Settings.overviewLayout = m;
            return m;
        }
        function dockReveal(show: bool): string {
            Runtime.dockForceReveal = show;
            return show ? "revealed" : "auto";
        }
        function toggle(): string { Runtime.toggleControlCenter(root.modelData); return "ok"; }
    }
}
