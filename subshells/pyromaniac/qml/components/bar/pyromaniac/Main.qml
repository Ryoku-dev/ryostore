/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../../ryoku"
import "../../../services"
import "../../../modules/bar"
import "../../../modules/launcher"
import "../../../modules/overview"
import "../../../modules/settings"

// Independent Pyromaniac top bar ([shell] barEntry, standaloneBar = true).
// Works inside Pyromaniac AND when mixed alone into any other Ryoku subshell.
Scope {
    id: root

    required property var modelData
    readonly property var surfaces: [bar]

    readonly property bool primary: !!modelData && !!modelData.name
        && Quickshell.screens.length > 0
        && modelData.name === Quickshell.screens[0].name
    readonly property bool ownOverlays: primary && !Runtime.sceneMounted && Ryoku.Shells.subshell !== "pyromaniac"

    property bool _ipcReady: false
    property bool _launcherMounted: false
    property bool _overviewMounted: false
    property bool _settingsMounted: false

    RyokuAdapter {}

    TopBar {
        id: bar
        targetScreen: root.modelData
    }

    // Defer fallback IPC so Scene.qml claims `pyromaniac` first when both mount
    Timer {
        interval: 850
        running: root.primary
        repeat: false
        onTriggered: root._ipcReady = true
    }

    Connections {
        target: Runtime
        function onLauncherOpenChanged() {
            if (!root.ownOverlays || Runtime.launcherHostedExternally) return;
            if (Runtime.launcherOpen) { launcherGuard.stop(); root._launcherMounted = true; }
            else launcherGuard.restart();
        }
        function onOverviewOpenChanged() {
            if (!root.ownOverlays || Runtime.overviewHostedExternally) return;
            if (Runtime.overviewOpen) { overviewGuard.stop(); root._overviewMounted = true; }
            else overviewGuard.restart();
        }
        function onSettingsOpenChanged() {
            if (!root.ownOverlays || Runtime.settingsHostedExternally) return;
            if (Runtime.settingsOpen) { settingsGuard.stop(); root._settingsMounted = true; }
            else settingsGuard.restart();
        }
    }

    Timer { id: launcherGuard; interval: 900; onTriggered: if (!Runtime.launcherOpen) root._launcherMounted = false }
    Timer { id: overviewGuard; interval: 900; onTriggered: if (!Runtime.overviewOpen) root._overviewMounted = false }
    Timer { id: settingsGuard; interval: 900; onTriggered: if (!Runtime.settingsOpen) root._settingsMounted = false }

    LazyLoader {
        active: root.ownOverlays && !Runtime.launcherHostedExternally && root._launcherMounted
        component: LauncherOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            open: Runtime.launcherOpen
            onCloseRequested: Runtime.launcherOpen = false
            onExitFinished: { launcherGuard.stop(); if (!Runtime.launcherOpen) root._launcherMounted = false; }
        }
    }

    LazyLoader {
        active: root.ownOverlays && !Runtime.overviewHostedExternally && root._overviewMounted
        component: OverviewOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            open: Runtime.overviewOpen
            onCloseRequested: Runtime.overviewOpen = false
            onExitFinished: { overviewGuard.stop(); if (!Runtime.overviewOpen) root._overviewMounted = false; }
        }
    }

    LazyLoader {
        active: root.ownOverlays && !Runtime.settingsHostedExternally && root._settingsMounted
        component: SettingsOverlay {
            targetScreen: Runtime.targetScreen || root.modelData
            open: Runtime.settingsOpen
            onCloseRequested: Runtime.settingsOpen = false
            onExitFinished: { settingsGuard.stop(); if (!Runtime.settingsOpen) root._settingsMounted = false; }
        }
    }

    Loader {
        active: root._ipcReady && root.ownOverlays && !Runtime.sceneMounted
        sourceComponent: Component {
            IpcHandler {
                target: "pyromaniac"
                function launcher(): void { Runtime.toggleLauncher(root.modelData); }
                function overview(): void { Runtime.toggleOverview(root.modelData); }
                function settings(): void { Runtime.toggleSettings(root.modelData); }
            }
        }
    }
}
