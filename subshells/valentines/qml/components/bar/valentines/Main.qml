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

Scope {
    id: root
    required property var modelData
    readonly property var surfaces: [bar]

    readonly property bool primary: !!root.modelData && !!root.modelData.name
        && Quickshell.screens.length > 0 && !!Quickshell.screens[0]
        && root.modelData.name === Quickshell.screens[0].name
    readonly property bool ownOverlays: root.primary && !Runtime.sceneMounted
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

    TopBar {
        id: bar
        targetScreen: root.modelData
    }

    LazyLoader {
        active: root.ownOverlays && root._stageMounted
        StagePopout {
            targetScreen: Runtime.targetScreen || root.modelData
            openRequested: Runtime.stageOpen
            onCloseRequested: Runtime.stageOpen = false
            onExitFinished: root._stageMounted = false
        }
    }
    LazyLoader {
        active: root.ownOverlays && root._trayMenuMounted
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
        active: root.ownOverlays && !Runtime.controlHostedExternally && (Runtime.controlCenterOpen || root._ccClosing)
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
        active: root.ownOverlays && !Runtime.overviewHostedExternally && Runtime.overviewOpen
        WorkspaceOverview { targetScreen: Runtime.targetScreen || root.modelData }
    }
    LazyLoader {
        active: root.ownOverlays && Runtime.settingsOpen
        SettingsWindow { targetScreen: Runtime.targetScreen || root.modelData }
    }
    LazyLoader {
        active: root.ownOverlays && (Runtime.ipodOpen || root._ipodClosing)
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
        active: root.ownOverlays && !Runtime.launcherHostedExternally && (Runtime.launcherOpen || root._synthClosing)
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

    property bool _ipcDeferredReady: false
    Timer {
        interval: 850
        running: root.primary
        onTriggered: root._ipcDeferredReady = true
    }

    Loader {
        active: root._ipcDeferredReady && root.ownOverlays && !Runtime.sceneMounted
        sourceComponent: IpcHandler {
            target: "valentines"
            function settings(): string { Runtime.openSettings(root.modelData); return "ok"; }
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
                Runtime.toggleLauncher(root.modelData);
                return "ok";
            }
            function toggle(): string { Runtime.toggleControlCenter(root.modelData); return "ok"; }
        }
    }
}
