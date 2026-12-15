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
    property real barCenterWidth: 320
    property real barRightX: 0
    property real barRightWidth: 280

    property bool stageOpen: false
    property bool trayMenuOpen: false
    property var trayMenuItem: null
    property real trayMenuAnchorX: 0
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
        controlCenterOpen = false;
        ipodOpen = false;
        launcherOpen = false;
        powerOpen = false;
        cheatsheetOpen = false;
        wallpaperOpen = false;
        overviewOpen = false;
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
