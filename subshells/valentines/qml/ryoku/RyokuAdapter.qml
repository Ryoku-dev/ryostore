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
        var item = Ryoku.Shells && typeof Ryoku.Shells.item === "function" ? Ryoku.Shells.item("valentines") : null;
        if (item && item.dir) {
            WallpaperService.resolverScript = String(item.dir) + "/bin/resolve-wallpaper.sh";
        }
        WallpaperService.hostWallpaperInput = wp;
        WallpaperService.hostLivePoster = lp;
    }

    Component.onCompleted: {
        Runtime.isRyoku = true;
        WmBridge.hostWm = Wm;
        if (Ryoku.Dock) DockService.host = Ryoku.Dock;
        NotificationService.hostNotifs = Ryoku.Notifs;
        RecorderService.hostRecorder = Ryoku.Recorder;
        PowerService.hostNightLight = Ryoku.Nightlight;
        PowerService.hostRunAction = function(action) {
            Ryoku.SessionActions.run(action);
        };
        WallpaperService.hostApplyWallpaper = function(path) {
            Quickshell.execDetached(["ryogami", "wallpaper", "set", path]);
        };
        Runtime.hostToggleLauncher = function() {
            Quickshell.execDetached(["ryoku-shell", "launcher"]);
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
        adapter._syncWallpaper();
    }

    readonly property Connections _perfConn: Connections {
        target: Ryoku.Perf
        ignoreUnknownSignals: true
        function onReduceMotionChanged() {
            Motion.reducedMotion = Settings.reducedMotion || !!(Ryoku.Perf && Ryoku.Perf.reduceMotion);
        }
    }

    readonly property Connections _sessionConn: Connections {
        target: Ryoku.Session
        ignoreUnknownSignals: true
        function onWallpaperChanged() { adapter._syncWallpaper(); }
        function onLivePosterChanged() { adapter._syncWallpaper(); }
    }
}
