/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

// Shared shell state: which mode we run in and which overlays are open.
Singleton {
    id: rt

    property bool isRyoku: false
    property bool sceneMounted: false
    property bool launcherHostedExternally: false
    property bool overviewHostedExternally: false
    property bool settingsHostedExternally: false
    property bool dockHostedExternally: false
    property int controlCenterBarHosts: 0

    property var targetScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    readonly property var _screens: Quickshell.screens
    on_ScreensChanged: {
        var list = Quickshell.screens || [];
        if (list.length === 0) { targetScreen = null; closeAll(); return; }
        for (var i = 0; i < list.length; ++i)
            if (targetScreen && list[i].name === targetScreen.name) { targetScreen = list[i]; return; }
        targetScreen = list[0];
    }

    property bool launcherOpen: false
    property bool overviewOpen: false
    property bool settingsOpen: false
    property bool controlCenterOpen: false
    property string controlCenterMenu: ""
    property string controlCenterInitialMenu: ""
    signal controlCenterJump(string menuId)
    property bool locked: false

    // host routes (Ryoku): the selected launcher/overview wins
    property var hostToggleLauncher: null
    property var hostToggleOverview: null
    property var hostToggleSettings: null

    // host service bridges (optional, set by RyokuAdapter)
    property var hostIconLookup: null
    property var hostAudio: null
    property var hostBattery: null
    property var hostNetwork: null
    property var hostBluetooth: null
    property var hostNightlight: null
    property var hostPowerProfiles: null
    property var hostNotifs: null
    property var hostToggles: null
    property var hostSessionActions: null
    property var hostSession: null
    property var stageGlobalStates: null

    // the city ticker & sandbox
    property string cityCaption: ""
    property string cityEvent: ""
    signal cityReact(string kind)
    signal cityTriggerEvent(string name)
    signal citySandboxTool(string tool, int ax, int ay)

    function screenFor(mon) {
        var list = Quickshell.screens || [];
        for (var i = 0; i < list.length; ++i) if (list[i].name === mon) return list[i];
        return targetScreen;
    }

    function closeAll() {
        launcherOpen = false;
        overviewOpen = false;
        settingsOpen = false;
        controlCenterOpen = false;
        controlCenterInitialMenu = "";
        controlCenterMenu = "";
    }

    function toggleLauncher(screen) {
        if (screen) targetScreen = screen;
        if (isRyoku && typeof hostToggleLauncher === "function") {
            hostToggleLauncher(targetScreen);
            return;
        }
        var next = !launcherOpen;
        closeAll();
        launcherOpen = next;
    }

    function toggleOverview(screen) {
        if (screen) targetScreen = screen;
        if (isRyoku && typeof hostToggleOverview === "function") {
            hostToggleOverview(targetScreen);
            return;
        }
        var next = !overviewOpen;
        closeAll();
        overviewOpen = next;
    }

    function toggleSettings(screen) {
        if (screen) targetScreen = screen;
        if (isRyoku && typeof hostToggleSettings === "function") {
            hostToggleSettings(targetScreen);
            return;
        }
        var next = !settingsOpen;
        closeAll();
        settingsOpen = next;
    }

    function toggleControlCenter(screen) {
        if (screen) targetScreen = screen;
        if (!controlCenterOpen) controlCenterInitialMenu = "";
        controlCenterOpen = !controlCenterOpen;
    }

    function openControlCenterMenu(menuId, screen) {
        if (screen) targetScreen = screen;
        if (controlCenterOpen) {
            if (controlCenterMenu === menuId) {
                controlCenterOpen = false;
                controlCenterInitialMenu = "";
                controlCenterMenu = "";
            } else {
                controlCenterJump(menuId);
            }
            return;
        }
        controlCenterInitialMenu = menuId;
        controlCenterOpen = true;
    }

    onLauncherOpenChanged: if (launcherOpen) cityReact("launcher")
    onOverviewOpenChanged: if (overviewOpen) cityReact("overview")
    onSettingsOpenChanged: if (settingsOpen) cityReact("settings")
}
