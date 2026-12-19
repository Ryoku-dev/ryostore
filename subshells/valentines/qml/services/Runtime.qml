/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: runtime

    property bool isRyoku: false
    property bool sceneMounted: false
    property bool launcherHostedExternally: false
    property bool overviewHostedExternally: false
    property bool controlHostedExternally: false
    property var targetScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    readonly property var _screensList: Quickshell.screens

    on_ScreensListChanged: {
        var list = Quickshell.screens || [];
        if (list.length === 0) {
            targetScreen = null;
            closeAllPopouts();
            return;
        }
        var found = false;
        if (targetScreen) {
            for (var i = 0; i < list.length; ++i) {
                if (list[i] === targetScreen || (list[i] && targetScreen.name && list[i].name === targetScreen.name)) {
                    targetScreen = list[i];
                    found = true;
                    break;
                }
            }
        }
        if (!found) {
            targetScreen = list[0];
        }
    }
    property real barCenterWidth: 320
    property real barRightX: 0
    property real barRightWidth: 280

    property bool stageOpen: false
    property bool trayMenuOpen: false
    property var trayMenuItem: null
    property real trayMenuAnchorX: 0
    property bool dockMenuOpen: false
    property var dockMenuItem: null
    property real dockMenuAnchorX: 0
    property real dockMenuDockX: 0
    property real dockMenuDockW: 0
    property bool controlCenterOpen: false
    property bool ipodOpen: false
    property bool launcherOpen: false
    property bool powerOpen: false
    property bool cheatsheetOpen: false
    property bool wallpaperOpen: false
    property bool overviewOpen: false
    property string overviewLayout: "arc"
    property bool dockForceReveal: false
    property bool settingsOpen: false
    property int settingsPage: 0
    property bool lockActive: false

    property bool osdVisible: false
    property string osdKind: "volume"
    property real osdValue: 0.0
    property bool osdMuted: false
    property string osdLabel: ""

    property var hostToggleLauncher: null
    property var hostToggleOverview: null
    property var hostTogglePower: null
    property var hostToggleWallpapers: null
    property var hostToggleCheatsheet: null

    function closeAllPopouts() {
        stageOpen = false;
        trayMenuOpen = false;
        dockMenuOpen = false;
        controlCenterOpen = false;
        ipodOpen = false;
        launcherOpen = false;
        powerOpen = false;
        cheatsheetOpen = false;
        wallpaperOpen = false;
        overviewOpen = false;
    }

    function openDockMenu(item, screen, anchorX, dockX, dockW) {
        if (screen) targetScreen = screen;
        closeAllPopouts();
        dockMenuItem = item || null;
        dockMenuAnchorX = anchorX || 0;
        dockMenuDockX = dockX || 0;
        dockMenuDockW = dockW || 0;
        dockMenuOpen = true;
    }

    function toggleDockMenu(item, screen, anchorX, dockX, dockW) {
        var sameScreen = !screen || !targetScreen || (!!screen.name && !!targetScreen.name && screen.name === targetScreen.name);
        if (dockMenuOpen && sameScreen && dockMenuItem === (item || null)) {
            dockMenuOpen = false;
            return;
        }
        openDockMenu(item, screen, anchorX, dockX, dockW);
    }

    function closeDockMenu() {
        dockMenuOpen = false;
    }

    function toggleStage(screen) {
        if (screen) targetScreen = screen;
        var next = !stageOpen;
        closeAllPopouts();
        stageOpen = next;
    }

    function toggleTrayMenu(item, screen, anchorX) {
        if (!item || !item.hasMenu) return;
        if (screen) targetScreen = screen;
        if (trayMenuOpen && trayMenuItem === item) {
            trayMenuOpen = false;
            return;
        }
        if (trayMenuOpen) {
            trayMenuAnchorX = anchorX || 0;
            trayMenuItem = item;
            return;
        }
        closeAllPopouts();
        trayMenuAnchorX = anchorX || 0;
        trayMenuItem = item;
        trayMenuOpen = true;
    }

    function toggleControlCenter(screen) {
        if (screen) targetScreen = screen;
        var next = !controlCenterOpen;
        closeAllPopouts();
        controlCenterOpen = next;
    }

    function toggleIpod(screen) {
        if (screen) targetScreen = screen;
        var next = !ipodOpen;
        closeAllPopouts();
        ipodOpen = next;
    }

    function toggleLauncher(screen) {
        if (screen) targetScreen = screen;
        if (isRyoku && typeof hostToggleLauncher === "function") {
            hostToggleLauncher(targetScreen);
            return;
        }
        var next = !launcherOpen;
        closeAllPopouts();
        launcherOpen = next;
    }

    function togglePower(screen) {
        if (screen) targetScreen = screen;
        if (isRyoku && typeof hostTogglePower === "function") {
            hostTogglePower(targetScreen);
            return;
        }
        var next = !powerOpen;
        closeAllPopouts();
        powerOpen = next;
    }

    function toggleCheatsheet(screen) {
        if (screen) targetScreen = screen;
        if (isRyoku && typeof hostToggleCheatsheet === "function") {
            hostToggleCheatsheet(targetScreen);
            return;
        }
        var next = !cheatsheetOpen;
        closeAllPopouts();
        cheatsheetOpen = next;
    }

    function toggleWallpapers(screen) {
        if (screen) targetScreen = screen;
        if (isRyoku && typeof hostToggleWallpapers === "function") {
            hostToggleWallpapers(targetScreen);
            return;
        }
        var next = !wallpaperOpen;
        closeAllPopouts();
        wallpaperOpen = next;
    }

    function toggleOverview(screen) {
        if (screen) targetScreen = screen;
        if (isRyoku && typeof hostToggleOverview === "function") {
            hostToggleOverview(targetScreen);
            return;
        }
        var next = !overviewOpen;
        closeAllPopouts();
        overviewOpen = next;
    }

    function openSettings(screen) {
        if (screen) targetScreen = screen;
        closeAllPopouts();
        settingsOpen = true;
    }

    function showOsd(kind, value, muted, label) {
        osdKind = kind || "volume";
        osdValue = Math.max(0, Math.min(1, value !== undefined ? value : 0));
        osdMuted = !!muted;
        osdLabel = label || "";
        osdVisible = true;
        osdHideTimer.restart();
    }

    readonly property Timer _osdHideTimer: Timer {
        id: osdHideTimer
        interval: 1650
        repeat: false
        onTriggered: runtime.osdVisible = false
    }

    function greetingFor(name) {
        var h = new Date().getHours();
        var part = h < 5 ? "Still up" : (h < 12 ? "Good morning" : (h < 18 ? "Good afternoon" : "Good evening"));
        return name && name.length > 0 ? (part + ", " + name) : part;
    }
}
