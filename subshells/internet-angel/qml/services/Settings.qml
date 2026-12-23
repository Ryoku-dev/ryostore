/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"

QtObject {
    id: cfg

    property string colorMode: "classic"
    property bool followWallpaper: true
    property string wallpaperThemeTone: "light" // "light" | "dark"
    property string wallpaperDir: ""
    property string barEdge: "bottom"
    property bool barVisible: true
    property bool dockEnabled: true
    property bool dockAutohide: true
    property bool reducedMotion: false
    property bool gameFlavorLabels: false
    property string ameMode: "ame"
    property string ameRoom: "bg_stream_angel_lv3"
    property bool showTaskbarWidgets: true
    property bool crtScanlines: false
    property int dayCounter: 1
    property string userName: "P-chan"
    property string userAvatar: ""

    property bool _loading: true
    readonly property string _cfgHome: Quickshell.env("XDG_CONFIG_HOME")
        || ((Quickshell.env("HOME") || "") + "/.config")
    readonly property string settingsPath: _cfgHome + "/ryoku/subshells/internet-angel/settings.json"

    function _syncPaletteMode() {
        if (followWallpaper) {
            WindosePalette.mode = wallpaperThemeTone === "dark" ? "wallpaper-dark" : "wallpaper";
            WindosePalette.reloadColors();
        } else {
            WindosePalette.mode = colorMode;
        }
    }

    onColorModeChanged: {
        _syncPaletteMode();
        if (!_loading) _saveDebounced();
    }
    onFollowWallpaperChanged: {
        _syncPaletteMode();
        if (!_loading) _saveDebounced();
    }
    onWallpaperThemeToneChanged: {
        _syncPaletteMode();
        if (!_loading) _saveDebounced();
    }
    onWallpaperDirChanged: if (!_loading) _saveDebounced()
    onBarEdgeChanged: if (!_loading) _saveDebounced()
    onBarVisibleChanged: if (!_loading) _saveDebounced()
    onDockEnabledChanged: if (!_loading) _saveDebounced()
    onDockAutohideChanged: if (!_loading) _saveDebounced()
    onReducedMotionChanged: {
        Motion.reducedMotion = reducedMotion;
        if (!_loading) _saveDebounced();
    }
    onGameFlavorLabelsChanged: if (!_loading) _saveDebounced()
    onAmeModeChanged: if (!_loading) _saveDebounced()
    onAmeRoomChanged: if (!_loading) _saveDebounced()
    onShowTaskbarWidgetsChanged: if (!_loading) _saveDebounced()
    onCrtScanlinesChanged: if (!_loading) _saveDebounced()
    onDayCounterChanged: if (!_loading) _saveDebounced()
    onUserNameChanged: if (!_loading) _saveDebounced()

    function applyObject(obj) {
        if (!obj || typeof obj !== "object") return;
        _loading = true;
        if (typeof obj.colorMode === "string") colorMode = obj.colorMode;
        if (typeof obj.followWallpaper === "boolean") followWallpaper = obj.followWallpaper;
        if (obj.wallpaperThemeTone === "light" || obj.wallpaperThemeTone === "dark") wallpaperThemeTone = obj.wallpaperThemeTone;
        if (typeof obj.wallpaperDir === "string") wallpaperDir = obj.wallpaperDir;
        if (obj.barEdge === "top" || obj.barEdge === "bottom") barEdge = obj.barEdge;
        if (typeof obj.barVisible === "boolean") barVisible = obj.barVisible;
        if (typeof obj.dockEnabled === "boolean") dockEnabled = obj.dockEnabled;
        if (typeof obj.dockAutohide === "boolean") dockAutohide = obj.dockAutohide;
        if (typeof obj.reducedMotion === "boolean") reducedMotion = obj.reducedMotion;
        if (typeof obj.gameFlavorLabels === "boolean") gameFlavorLabels = obj.gameFlavorLabels;
        if (obj.ameMode === "ame" || obj.ameMode === "kangel") ameMode = obj.ameMode;
        if (typeof obj.ameRoom === "string") ameRoom = obj.ameRoom;
        if (typeof obj.showTaskbarWidgets === "boolean") showTaskbarWidgets = obj.showTaskbarWidgets;
        if (typeof obj.crtScanlines === "boolean") crtScanlines = obj.crtScanlines;
        if (typeof obj.dayCounter === "number" && obj.dayCounter >= 1) dayCounter = Math.round(obj.dayCounter);
        if (typeof obj.userName === "string" && obj.userName.length > 0) userName = obj.userName;
        _syncPaletteMode();
        Motion.reducedMotion = reducedMotion;
        _loading = false;
    }

    function syncRyokuSettings() {
        _fileView.reload();
    }

    function _saveDebounced() {
        _saveTimer.restart();
    }

    function saveNow() {
        var payload = JSON.stringify({
            colorMode: colorMode,
            followWallpaper: followWallpaper,
            wallpaperThemeTone: wallpaperThemeTone,
            wallpaperDir: wallpaperDir,
            barEdge: barEdge,
            barVisible: barVisible,
            dockEnabled: dockEnabled,
            dockAutohide: dockAutohide,
            reducedMotion: reducedMotion,
            gameFlavorLabels: gameFlavorLabels,
            ameMode: ameMode,
            ameRoom: ameRoom,
            showTaskbarWidgets: showTaskbarWidgets,
            crtScanlines: crtScanlines,
            dayCounter: dayCounter,
            userName: userName
        }, null, 2);
        var dir = _cfgHome + "/ryoku/subshells/internet-angel";
        Quickshell.execDetached(["sh", "-c", "mkdir -p \"$1\" && printf '%s\\n' \"$2\" > \"$3\"", "sh", dir, payload, settingsPath]);
    }

    readonly property Timer _saveTimer: Timer {
        interval: 260
        repeat: false
        onTriggered: cfg.saveNow()
    }

    readonly property FileView _fileView: FileView {
        path: cfg.settingsPath
        blockLoading: false
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                var txt = text();
                if (txt && txt.trim().length > 0) {
                    cfg.applyObject(JSON.parse(txt));
                } else {
                    cfg._loading = false;
                }
            } catch (e) {
                cfg._loading = false;
            }
        }
        onLoadFailed: cfg._loading = false
    }

    Component.onCompleted: {
        _syncPaletteMode();
        Motion.reducedMotion = reducedMotion;
    }
}
