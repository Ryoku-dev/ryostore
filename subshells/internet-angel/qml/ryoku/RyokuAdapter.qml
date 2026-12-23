/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../services"
import "../theme"

QtObject {
    id: adapter

    function _syncWallpaper() {
        var wp = Ryoku.Session && Ryoku.Session.wallpaper ? String(Ryoku.Session.wallpaper) : "";
        var lp = Ryoku.Session && Ryoku.Session.livePoster ? String(Ryoku.Session.livePoster) : "";
        var item = Ryoku.Shells && typeof Ryoku.Shells.item === "function"
            ? Ryoku.Shells.item("internet-angel") : null;
        if (item && item.dir) {
            WallpaperService.itemDir = String(item.dir);
            WallpaperService.resolverScript = String(item.dir) + "/bin/resolve-wallpaper.sh";
            WallpaperService.scannerScript = String(item.dir) + "/bin/scan-wallpapers.sh";
        }
        WallpaperService.hostWallpaperInput = wp;
        WallpaperService.hostLivePoster = lp;
        WallpaperService.resolveBackdropWallpaper();
    }

    function _syncBarEdge() {
        if (Ryoku.Shells && "activeBarEdge" in Ryoku.Shells) {
            Ryoku.Shells.activeBarEdge = Settings.barEdge;
        }
    }

    Component.onCompleted: {
        Runtime.isRyoku = true;
        WmBridge.hostWm = Wm;
        if (Ryoku.Dock) DockService.host = Ryoku.Dock;
        if (Ryoku.Notifs) NotificationService.hostNotifs = Ryoku.Notifs;
        if (Ryoku.Recorder) RecorderService.hostRecorder = Ryoku.Recorder;
        if (Ryoku.Nightlight) PowerService.hostNightLight = Ryoku.Nightlight;
        PowerService.hostRunAction = function(action) {
            Ryoku.SessionActions.run(action);
        };
        WallpaperService.hostApplyWallpaper = function(path) {
            Quickshell.execDetached(["ryogami", "wallpaper", "set", path]);
        };
        Runtime.hostToggleLauncher = function() {
            if (Ryoku.ShellState && typeof Ryoku.ShellState.requestSurface === "function") {
                var mon = Runtime.targetScreen && Runtime.targetScreen.name ? Runtime.targetScreen.name : "";
                Ryoku.ShellState.requestSurface("launcher", mon);
            } else {
                Quickshell.execDetached(["ryoku-shell", "launcher"]);
            }
        };
        Runtime.hostToggleOverview = function() {
            Quickshell.execDetached(["ryoku-shell", "overview"]);
        };
        Runtime.hostTogglePower = function() {
            Quickshell.execDetached(["ryoku-shell", "power"]);
        };
        Runtime.hostToggleWallpapers = function() {
            Quickshell.execDetached(["ryogami", "wallpaper", "ui"]);
        };
        Runtime.hostToggleCheatsheet = function() {
            Quickshell.execDetached(["ryoku-shell", "cheatsheet"]);
        };
        Motion.reducedMotion = Settings.reducedMotion || !!(Ryoku.Perf && Ryoku.Perf.reduceMotion);
        Settings.syncRyokuSettings();
        adapter._syncBarEdge();
        adapter._syncWallpaper();
        adapter._syncThemeColors();
    }

    readonly property Connections _edgeConn: Connections {
        target: Settings
        function onBarEdgeChanged() { adapter._syncBarEdge(); }
    }

    readonly property Connections _perfConn: Connections {
        target: Ryoku.Perf
        ignoreUnknownSignals: true
        function onReduceMotionChanged() {
            Motion.reducedMotion = Settings.reducedMotion || !!(Ryoku.Perf && Ryoku.Perf.reduceMotion);
        }
    }

    function _syncThemeColors() {
        if (!Ryoku.Theme) return;
        if (Ryoku.Theme.primary) WindosePalette.wallPrimary = Ryoku.Theme.primary;
        if (Ryoku.Theme.secondary) WindosePalette.wallSecondary = Ryoku.Theme.secondary;
        if (Ryoku.Theme.tertiary) WindosePalette.wallTertiary = Ryoku.Theme.tertiary;
        if (Ryoku.Theme.surface) WindosePalette.wallBg = Ryoku.Theme.surface;
    }

    readonly property Connections _themeConn: Connections {
        target: Ryoku.Theme
        ignoreUnknownSignals: true
        function onPrimaryChanged() { adapter._syncThemeColors(); }
        function onSecondaryChanged() { adapter._syncThemeColors(); }
        function onSurfaceChanged() { adapter._syncThemeColors(); }
    }

    readonly property Connections _sessionConn: Connections {
        target: Ryoku.Session
        ignoreUnknownSignals: true
        function onWallpaperChanged() {
            adapter._syncWallpaper();
            WindosePalette.scheduleColorReload();
        }
        function onLivePosterChanged() {
            adapter._syncWallpaper();
            WindosePalette.scheduleColorReload();
        }
    }
}
