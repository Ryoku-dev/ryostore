/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: rt

    property bool isRyoku: false
    property bool sceneMounted: false

    property bool launcherHostedExternally: false
    property bool controlHostedExternally: false
    property bool overviewHostedExternally: false
    property bool dockHostedExternally: false
    property bool powerHostedExternally: false
    property bool wallpaperHostedExternally: false
    property bool cheatsheetHostedExternally: false

    property var targetScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null

    // Popout & overlay states
    property bool launcherOpen: false
    property bool controlCenterOpen: false
    property bool calendarOpen: false
    property bool jineOpen: false
    property bool webcamOpen: false
    property bool taskManagerOpen: false
    property bool overviewOpen: false
    property bool wallpaperOpen: false
    property bool cheatsheetOpen: false
    property bool powerOpen: false
    property bool settingsOpen: false
    property int settingsPage: 0

    property bool trayMenuOpen: false
    property var trayMenuItem: null
    property real trayMenuAnchorX: 0

    property bool dockForceReveal: false
    property bool dockMenuOpen: false
    property var dockMenuItem: null
    property real dockMenuAnchorX: 0

    // Optional Ryoku host delegation hooks
    property var hostToggleLauncher: null
    property var hostToggleOverview: null
    property var hostTogglePower: null
    property var hostToggleWallpapers: null
    property var hostToggleCheatsheet: null

    function resolveScreen(scr) {
        if (scr) return scr;
        if (targetScreen) return targetScreen;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0] : null;
    }

    function closeAllPopouts() {
        launcherOpen = false;
        controlCenterOpen = false;
        calendarOpen = false;
        overviewOpen = false;
        wallpaperOpen = false;
        cheatsheetOpen = false;
        powerOpen = false;
        trayMenuOpen = false;
        dockMenuOpen = false;
    }

    function toggleLauncher(scr) {
        targetScreen = resolveScreen(scr);
        if (hostToggleLauncher && launcherHostedExternally) {
            closeAllPopouts();
            hostToggleLauncher(targetScreen);
            return;
        }
        var next = !launcherOpen;
        closeAllPopouts();
        launcherOpen = next;
    }

    function toggleControlCenter(scr) {
        targetScreen = resolveScreen(scr);
        var next = !controlCenterOpen;
        closeAllPopouts();
        controlCenterOpen = next;
    }

    function toggleCalendar(scr) {
        targetScreen = resolveScreen(scr);
        var next = !calendarOpen;
        closeAllPopouts();
        calendarOpen = next;
    }

    function toggleJine(scr) {
        targetScreen = resolveScreen(scr);
        jineOpen = !jineOpen;
    }

    function toggleWebcam(scr) {
        targetScreen = resolveScreen(scr);
        webcamOpen = !webcamOpen;
    }

    function toggleTaskManager(scr) {
        targetScreen = resolveScreen(scr);
        taskManagerOpen = !taskManagerOpen;
    }

    function toggleOverview(scr) {
        targetScreen = resolveScreen(scr);
        if (hostToggleOverview && overviewHostedExternally) {
            closeAllPopouts();
            hostToggleOverview(targetScreen);
            return;
        }
        var next = !overviewOpen;
        closeAllPopouts();
        overviewOpen = next;
    }

    function togglePower(scr) {
        targetScreen = resolveScreen(scr);
        if (hostTogglePower && powerHostedExternally) {
            closeAllPopouts();
            hostTogglePower(targetScreen);
            return;
        }
        var next = !powerOpen;
        closeAllPopouts();
        powerOpen = next;
    }

    function toggleWallpapers(scr) {
        targetScreen = resolveScreen(scr);
        if (hostToggleWallpapers && wallpaperHostedExternally) {
            closeAllPopouts();
            hostToggleWallpapers(targetScreen);
            return;
        }
        var next = !wallpaperOpen;
        closeAllPopouts();
        wallpaperOpen = next;
    }

    function toggleCheatsheet(scr) {
        targetScreen = resolveScreen(scr);
        if (hostToggleCheatsheet && cheatsheetHostedExternally) {
            closeAllPopouts();
            hostToggleCheatsheet(targetScreen);
            return;
        }
        var next = !cheatsheetOpen;
        closeAllPopouts();
        cheatsheetOpen = next;
    }

    function openSettings(scr) {
        targetScreen = resolveScreen(scr);
        closeAllPopouts();
        settingsOpen = true;
    }

    readonly property Connections _screensConn: Connections {
        target: Quickshell
        function onScreensChanged() {
            if (Quickshell.screens.length === 0) {
                rt.targetScreen = null;
                rt.closeAllPopouts();
                return;
            }
            if (!rt.targetScreen) {
                rt.targetScreen = Quickshell.screens[0];
                return;
            }
            var found = false;
            for (var i = 0; i < Quickshell.screens.length; ++i) {
                if (Quickshell.screens[i].name === rt.targetScreen.name) {
                    found = true;
                    break;
                }
            }
            if (!found) {
                rt.targetScreen = Quickshell.screens[0];
                rt.closeAllPopouts();
            }
        }
    }
}
