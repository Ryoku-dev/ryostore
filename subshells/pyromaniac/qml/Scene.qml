/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "./ryoku"
import "./services"
import "./modules/city"
import "./modules/launcher"
import "./modules/overview"
import "./modules/settings"

// Pyromaniac complete-subshell extras entrypoint ([shell] entry, frameHost = "each").
// Mounts the 2 a.m. city strip on the primary output, fallback overlays when
// not hosted by standalone component controllers, and the `pyromaniac` IPC target.
Scope {
    id: root

    required property var modelData

    readonly property bool primary: !!modelData && !!modelData.name
        && Quickshell.screens.length > 0
        && modelData.name === Quickshell.screens[0].name

    property bool _launcherMounted: false
    property bool _overviewMounted: false
    property bool _settingsMounted: false

    Component.onCompleted: {
        if (root.primary) Runtime.sceneMounted = true;
    }
    Component.onDestruction: {
        if (root.primary) Runtime.sceneMounted = false;
    }

    RyokuAdapter {}

    // ── City strip (primary screen only) ──────────────────────────────
    LazyLoader {
        active: root.primary && Settings.cityEnabled
        component: CityStrip {
            targetScreen: root.modelData
        }
    }

    // ── Fallback overlays (skipped when component controllers own them) ─
    Connections {
        target: Runtime
        function onLauncherOpenChanged() {
            if (!root.primary || Runtime.launcherHostedExternally) return;
            if (Runtime.launcherOpen) {
                launcherCloseGuard.stop();
                root._launcherMounted = true;
            } else {
                launcherCloseGuard.restart();
            }
        }
        function onOverviewOpenChanged() {
            if (!root.primary || Runtime.overviewHostedExternally) return;
            if (Runtime.overviewOpen) {
                overviewCloseGuard.stop();
                root._overviewMounted = true;
            } else {
                overviewCloseGuard.restart();
            }
        }
        function onSettingsOpenChanged() {
            if (!root.primary || Runtime.settingsHostedExternally) return;
            if (Runtime.settingsOpen) {
                settingsCloseGuard.stop();
                root._settingsMounted = true;
            } else {
                settingsCloseGuard.restart();
            }
        }
    }

    Timer {
        id: launcherCloseGuard
        interval: 900
        onTriggered: if (!Runtime.launcherOpen) root._launcherMounted = false
    }
    Timer {
        id: overviewCloseGuard
        interval: 900
        onTriggered: if (!Runtime.overviewOpen) root._overviewMounted = false
    }
    Timer {
        id: settingsCloseGuard
        interval: 900
        onTriggered: if (!Runtime.settingsOpen) root._settingsMounted = false
    }

    LazyLoader {
        active: root.primary && !Runtime.launcherHostedExternally && root._launcherMounted
        component: LauncherOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            open: Runtime.launcherOpen
            onCloseRequested: Runtime.launcherOpen = false
            onExitFinished: {
                launcherCloseGuard.stop();
                if (!Runtime.launcherOpen) root._launcherMounted = false;
            }
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.overviewHostedExternally && root._overviewMounted
        component: OverviewOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            open: Runtime.overviewOpen
            onCloseRequested: Runtime.overviewOpen = false
            onExitFinished: {
                overviewCloseGuard.stop();
                if (!Runtime.overviewOpen) root._overviewMounted = false;
            }
        }
    }

    LazyLoader {
        active: root.primary && !Runtime.settingsHostedExternally && root._settingsMounted
        component: SettingsOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            open: Runtime.settingsOpen
            onCloseRequested: Runtime.settingsOpen = false
            onExitFinished: {
                settingsCloseGuard.stop();
                if (!Runtime.settingsOpen) root._settingsMounted = false;
            }
        }
    }

    // ── IPC target `pyromaniac` (primary screen only) ─────────────────
    IpcHandler {
        target: root.primary ? "pyromaniac" : ""

        function launcher(): void {
            Runtime.toggleLauncher(root.modelData);
        }
        function overview(): void {
            Runtime.toggleOverview(root.modelData);
        }
        function settings(): void {
            Runtime.toggleSettings(root.modelData);
        }
        function controlCenter(): void {
            Runtime.toggleControlCenter(root.modelData);
        }
        function cityEvent(name: string): void {
            Runtime.cityTriggerEvent(name);
        }
        function cityReact(kind: string): void {
            Runtime.cityReact(kind);
        }
        function cityTool(tool: string, ax: int, ay: int): void {
            Runtime.citySandboxTool(tool, ax, ay);
        }
        function cityQuake(): void {
            Runtime.citySandboxTool("quake", 50, 120);
        }
        function cityReset(): void {
            Runtime.citySandboxTool("reset", 0, 0);
        }
    }
}
