pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../.."
import "../../panels" as Panels
import "../../guide" as Settings
import shell.services as Ryoku
import "../../reusables/behavior" as Lazy
import "../../screenshot" as Shot
import "../../plugins" as Plugins

Item {
    id: runtime
    property int barUsers: 0
    property int dockUsers: 0
    property int launcherUsers: 0
    property int subshellUsers: 0
    // Parts selected on their own in Hub (qml/components/<kind>/python-*):
    // each counts here while Ryoku holds it, so the item stays in use.
    property int componentUsers: 0
    property int osdUsers: 0
    readonly property bool barActive: barUsers > 0
    readonly property bool subshellActive: subshellUsers > 0
    readonly property bool inUse: barUsers + dockUsers + launcherUsers + subshellUsers + componentUsers > 0

    function acquire(part) {
        componentUsers++;
        if (part === "osd") osdUsers++;
    }
    function release(part) {
        componentUsers = Math.max(0, componentUsers - 1);
        if (part === "osd") osdUsers = Math.max(0, osdUsers - 1);
    }
    readonly property var panels: panelLoader.item
    readonly property var dockMenu: dockMenuLoader.item
    readonly property var settingsHost: settings
    property bool panelRequested: false
    // Tab the settings window should show when it opens next ("" = keep).
    property string settingsTab: ""

    onBarActiveChanged: {
        if (!barActive) {
            panelRequested = false;
            OsdController.hide();
            TrayMenuController.hide();
            SideMusicController.hide();
        }
    }

    // Installed plugins run while any python part is in use, and unload with it.
    onInUseChanged: {
        if (inUse) PluginManager.start();
        else PluginManager.stop();
        if (!inUse) {
            panelRequested = false;
            settings.hide();
            DockAppMenuController.hide();
            DashboardController.hide();
            ScreenshotController.hide();
        }
    }

    function openSettings(tab) {
        if (!runtime.inUse) return;
        runtime.settingsTab = tab ? String(tab) : "";
        settings.show();
    }
    function toggleSettings(tab) {
        if (!runtime.inUse) return;
        if (settings.open && !tab) {
            settings.hide();
            return;
        }
        runtime.openSettings(tab);
    }
    function closeSettings() { settings.hide(); }

    // The lock screen editor (upstream lock/redactor/LockRedactor in Shell.qml):
    // loaded when the Lock screen tab or the `lock-redactor` IPC asks for it,
    // unloaded when it closes.
    property bool lockRedactorWanted: false
    property string lockRedactorMonitor: ""
    function openLockRedactor(mon) {
        if (!runtime.inUse) return;
        runtime.lockRedactorMonitor = mon ? String(mon) : "";
        if (lockRedactorLoader.item) lockRedactorLoader.item.open(runtime.lockRedactorMonitor);
        runtime.lockRedactorWanted = true;
    }
    function closeLockRedactor() { runtime.lockRedactorWanted = false; }

    // Every command goes through ShellRouter once the panels host is up; the
    // host loads on demand when no bar keeps it alive.
    function command(action, target, argument) {
        if (!runtime.inUse) return;
        // A bare close shuts the settings window with every panel.
        if (action === "close" && !target) settings.hide();
        if (action !== "close" && !runtime.barActive) runtime.panelRequested = true;
        Qt.callLater(function() {
            ShellRouter.handleCommand(action || "", target || "", argument || "");
            // Hand-offs and settings leave nothing open in the host.
            runtime.releasePanelHost();
        });
    }

    function releasePanelHost() {
        Qt.callLater(function() {
            if (runtime.barActive) return;
            if (runtime.panels && runtime.panels.isVisible) return;
            runtime.panelRequested = false;
        });
    }

    LazyLoader {
        active: runtime.inUse
        Plugins.PluginWindows {}
    }
    LazyLoader {
        active: runtime.inUse && PluginDesktop.placed.length > 0
        Plugins.PluginDesktopLayer {}
    }
    LazyLoader {
        active: runtime.inUse
        Plugins.PluginIpc {}
    }
    LazyLoader {
        active: runtime.inUse && PluginInstaller.popupOpen
        PluginInstallPopup {}
    }

    Settings.SettingsWindow { id: settings }
    Loader {
        id: panelLoader
        active: runtime.inUse && (runtime.barActive || runtime.panelRequested)
        sourceComponent: Panels.Host {}
    }
    Connections {
        target: runtime.panels
        function onIsVisibleChanged() { runtime.releasePanelHost(); }
    }
    Loader {
        id: dockMenuLoader
        active: runtime.dockUsers > 0
        sourceComponent: DockAppMenu {}
    }
    // The OSD selected on its own: the bar's Popouts draws it while the bar is up.
    Loader {
        active: runtime.osdUsers > 0 && !runtime.barActive
        sourceComponent: Osd {}
    }
    // The calendar dashboard is a standalone surface (upstream Shell.qml):
    // built on first open, unloaded once it has stayed closed a while.
    Lazy.IdleLazyLoader {
        wanted: runtime.inUse && DashboardController.isVisible
        Dashboard {}
    }
    // Ryoku: upstream Shell.qml's LazyLoader for the screenshot overlay; the
    // controller (and its python-screenshot IPC target) asks for it on a
    // capture request, and it unloads once it has stayed closed a while.
    Lazy.IdleLazyLoader {
        wanted: runtime.inUse && ScreenshotController.wanted
        Shot.ScreenshotOverlay {}
    }
    Connections {
        target: Ryoku.ShellState
        enabled: runtime.inUse
        function onSurfaceRequested(id, mon, context) {
            if (id === "python-settings") settings.toggle();
        }
    }
    Loader {
        id: lockRedactorLoader
        active: runtime.inUse && runtime.lockRedactorWanted
        source: active ? Qt.resolvedUrl("../../lock/redactor/LockRedactor.qml") : ""
        onLoaded: item.open(runtime.lockRedactorMonitor)
    }
    IpcHandler {
        target: "lock-redactor"
        function open(mon: string): void { runtime.openLockRedactor(mon); }
        function toggle(): void {
            if (lockRedactorLoader.item && lockRedactorLoader.item.isActive) lockRedactorLoader.item.close();
            else runtime.openLockRedactor("");
        }
        function close(): void {
            if (lockRedactorLoader.item) lockRedactorLoader.item.close();
            else runtime.closeLockRedactor();
        }
    }
    IpcHandler {
        target: "python"
        function settings(): void { runtime.openSettings(); }
        function command(action: string, target: string, argument: string): void { runtime.command(action, target, argument); }
    }
}
