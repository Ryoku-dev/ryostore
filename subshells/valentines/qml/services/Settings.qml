/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"

Singleton {
    id: settings

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME")
        || (Quickshell.env("HOME") + "/.config")) + "/valentines"
    readonly property string configPath: configDir + "/settings.json"
    readonly property string ryokuConfigDir: (Quickshell.env("XDG_CONFIG_HOME")
        || (Quickshell.env("HOME") + "/.config")) + "/ryoku/subshells/valentines"
    readonly property string ryokuConfigPath: ryokuConfigDir + "/settings.json"

    property string colorMode: "matugen"
    property string customSeed: "#5AC48A"
    property bool customBlackWall: true
    property real grainStrength: 1.0
    property real washStrength: 1.0
    property bool reducedMotion: false
    property string overlayBackdrop: "blurred"
    property string overviewLayout: "arc"

    property bool glassBlur: true
    property real glassLiquid: 2.0
    property real glassBlurRadius: 6.0
    property real glassTint: 0.15
    property real glassRim: 1.27
    property real glassDispersion: 2.0
    property real glassGrain: 0.018
    property bool glassRealtime: true

    property string barEdge: "top"
    property string barLayout: "unified"
    property bool barVisible: true
    property bool barShowSeconds: false
    property bool barMediaBloom: true
    property bool dockEnabled: true
    property bool dockAutohide: false
    property bool dockMediaStrip: true
    property var dockPinned: ["valen", "kitty", "firefox", "org.gnome.Nautilus", "code"]
    property string notificationPosition: "bottom-center"

    property var launcherPinned: ["valen", "firefox", "kitty", "code", "org.gnome.Nautilus", "spotify", "discord"]
    property var launcherRecent: []
    property string synthViewMode: "compact"
    property bool synthPointerTilt: true
    property string ipodPlacement: "pocket"
    property string ipodFinish: "tinted"
    property bool ipodLcdMesh: true
    property bool ipodPointerTilt: true

    property bool lyricsEnabled: true
    property bool posterSlap: true
    property string userName: Quickshell.env("USER") || "dodo"
    property string userAvatar: ""
    property string wallpaperDir: (Quickshell.env("HOME") || "") + "/Pictures/Wallpapers"
    property string currentWallpaper: ""
    property bool loaded: false

    onColorModeChanged: { ValenPalette.mode = colorMode; _scheduleSave(); }
    onCustomSeedChanged: { ValenPalette.customSeed = customSeed; _scheduleSave(); }
    onCustomBlackWallChanged: { ValenPalette.customBlackWall = customBlackWall; _scheduleSave(); }
    onReducedMotionChanged: { Motion.reducedMotion = reducedMotion; _scheduleSave(); }
    onGlassBlurChanged: _scheduleSave()
    onGlassLiquidChanged: _scheduleSave()
    onGlassBlurRadiusChanged: _scheduleSave()
    onGlassTintChanged: _scheduleSave()
    onGlassRimChanged: _scheduleSave()
    onGlassDispersionChanged: _scheduleSave()
    onGlassGrainChanged: _scheduleSave()
    onGlassRealtimeChanged: _scheduleSave()
    onGrainStrengthChanged: _scheduleSave()
    onWashStrengthChanged: _scheduleSave()
    onOverlayBackdropChanged: _scheduleSave()
    onOverviewLayoutChanged: _scheduleSave()
    onBarEdgeChanged: _scheduleSave()
    onBarLayoutChanged: _scheduleSave()
    onBarVisibleChanged: _scheduleSave()
    onBarShowSecondsChanged: _scheduleSave()
    onBarMediaBloomChanged: _scheduleSave()
    onDockEnabledChanged: _scheduleSave()
    onDockAutohideChanged: _scheduleSave()
    onDockMediaStripChanged: _scheduleSave()
    onDockPinnedChanged: _scheduleSave()
    onNotificationPositionChanged: _scheduleSave()
    onLauncherPinnedChanged: _scheduleSave()
    onLauncherRecentChanged: _scheduleSave()
    onSynthViewModeChanged: _scheduleSave()
    onSynthPointerTiltChanged: _scheduleSave()
    onIpodPlacementChanged: _scheduleSave()
    onIpodFinishChanged: _scheduleSave()
    onIpodLcdMeshChanged: _scheduleSave()
    onIpodPointerTiltChanged: _scheduleSave()
    onLyricsEnabledChanged: _scheduleSave()
    onPosterSlapChanged: _scheduleSave()
    onUserNameChanged: _scheduleSave()
    onUserAvatarChanged: _scheduleSave()
    onWallpaperDirChanged: _scheduleSave()
    onCurrentWallpaperChanged: _scheduleSave()

    property bool _applying: false

    function _scheduleSave() {
        if (_applying || !loaded) return;
        saveTimer.restart();
    }

    function isLauncherPinned(appId) {
        if (!appId) return false;
        var needle = String(appId).toLowerCase();
        var arr = launcherPinned || [];
        for (var i = 0; i < arr.length; ++i) {
            if (String(arr[i]).toLowerCase() === needle) return true;
        }
        return false;
    }

    function toggleLauncherPin(appId) {
        if (!appId) return false;
        var needle = String(appId).toLowerCase();
        var arr = (launcherPinned || []).slice();
        var next = [];
        var removed = false;
        for (var i = 0; i < arr.length; ++i) {
            if (String(arr[i]).toLowerCase() === needle) {
                removed = true;
            } else {
                next.push(arr[i]);
            }
        }
        if (!removed) next.unshift(String(appId));
        launcherPinned = next;
        return !removed;
    }

    function recordLauncherRecent(appId) {
        if (!appId) return;
        var needle = String(appId).toLowerCase();
        var arr = (launcherRecent || []).slice();
        var next = [String(appId)];
        for (var i = 0; i < arr.length && next.length < 16; ++i) {
            if (String(arr[i]).toLowerCase() !== needle) next.push(arr[i]);
        }
        launcherRecent = next;
    }

    function applyDefaults() {
        _applying = true;
        colorMode = "matugen";
        customSeed = "#5AC48A";
        customBlackWall = true;
        glassBlur = true;
        glassLiquid = 2.0;
        glassBlurRadius = 6.0;
        glassTint = 0.15;
        glassRim = 1.27;
        glassDispersion = 2.0;
        glassGrain = 0.018;
        glassRealtime = true;
        grainStrength = 1.0;
        washStrength = 1.0;
        reducedMotion = false;
        overlayBackdrop = "blurred";
        overviewLayout = "arc";
        barEdge = "top";
        barLayout = "unified";
        barVisible = true;
        barShowSeconds = false;
        barMediaBloom = true;
        dockEnabled = true;
        dockAutohide = false;
        dockMediaStrip = true;
        notificationPosition = "bottom-center";
        synthViewMode = "compact";
        synthPointerTilt = true;
        ipodPlacement = "pocket";
        ipodFinish = "tinted";
        ipodLcdMesh = true;
        ipodPointerTilt = true;
        lyricsEnabled = true;
        posterSlap = true;
        _applying = false;
        ValenPalette.mode = colorMode;
        ValenPalette.customSeed = customSeed;
        ValenPalette.customBlackWall = customBlackWall;
        Motion.reducedMotion = reducedMotion;
        _scheduleSave();
    }

    function serialize() {
        return JSON.stringify({
            colorMode: colorMode,
            customSeed: customSeed,
            customBlackWall: customBlackWall,
            glassBlur: glassBlur,
            glassLiquid: glassLiquid,
            glassBlurRadius: glassBlurRadius,
            glassTint: glassTint,
            glassRim: glassRim,
            glassDispersion: glassDispersion,
            glassGrain: glassGrain,
            glassRealtime: glassRealtime,
            grainStrength: grainStrength,
            washStrength: washStrength,
            reducedMotion: reducedMotion,
            overlayBackdrop: overlayBackdrop,
            overviewLayout: overviewLayout,
            barEdge: barEdge,
            barLayout: barLayout,
            barVisible: barVisible,
            barShowSeconds: barShowSeconds,
            barMediaBloom: barMediaBloom,
            dockEnabled: dockEnabled,
            dockAutohide: dockAutohide,
            dockMediaStrip: dockMediaStrip,
            dockPinned: dockPinned,
            notificationPosition: notificationPosition,
            launcherPinned: launcherPinned,
            launcherRecent: launcherRecent,
            synthViewMode: synthViewMode,
            synthPointerTilt: synthPointerTilt,
            ipodPlacement: ipodPlacement,
            ipodFinish: ipodFinish,
            ipodLcdMesh: ipodLcdMesh,
            ipodPointerTilt: ipodPointerTilt,
            lyricsEnabled: lyricsEnabled,
            posterSlap: posterSlap,
            userName: userName,
            userAvatar: userAvatar,
            wallpaperDir: wallpaperDir,
            currentWallpaper: currentWallpaper
        }, null, 2);
    }

    function _loadFromJson(raw) {
        _applying = true;
        try {
            var d = JSON.parse(raw || "{}");
            if (typeof d.colorMode === "string") colorMode = d.colorMode;
            if (typeof d.customSeed === "string") customSeed = d.customSeed;
            if (typeof d.customBlackWall === "boolean") customBlackWall = d.customBlackWall;
            if (typeof d.glassBlur === "boolean") glassBlur = d.glassBlur;
            if (typeof d.glassLiquid === "number") glassLiquid = d.glassLiquid;
            if (typeof d.glassBlurRadius === "number") glassBlurRadius = d.glassBlurRadius;
            if (typeof d.glassTint === "number") glassTint = d.glassTint;
            if (typeof d.glassRim === "number") glassRim = d.glassRim;
            if (typeof d.glassDispersion === "number") glassDispersion = d.glassDispersion;
            if (typeof d.glassGrain === "number") glassGrain = d.glassGrain;
            if (typeof d.glassRealtime === "boolean") glassRealtime = d.glassRealtime;
            if (typeof d.grainStrength === "number") grainStrength = d.grainStrength;
            if (typeof d.washStrength === "number") washStrength = d.washStrength;
            if (typeof d.reducedMotion === "boolean") reducedMotion = d.reducedMotion;
            if (d.overlayBackdrop === "blurred" || d.overlayBackdrop === "valen") overlayBackdrop = d.overlayBackdrop;
            if (d.overviewLayout === "arc" || d.overviewLayout === "wall") overviewLayout = d.overviewLayout;
            if (d.barEdge === "top" || d.barEdge === "bottom") barEdge = d.barEdge;
            if (d.barLayout === "islands" || d.barLayout === "unified") barLayout = d.barLayout;
            if (typeof d.barVisible === "boolean") barVisible = d.barVisible;
            if (typeof d.barShowSeconds === "boolean") barShowSeconds = d.barShowSeconds;
            if (typeof d.barMediaBloom === "boolean") barMediaBloom = d.barMediaBloom;
            if (typeof d.dockEnabled === "boolean") dockEnabled = d.dockEnabled;
            if (typeof d.dockAutohide === "boolean") dockAutohide = d.dockAutohide;
            if (typeof d.dockMediaStrip === "boolean") dockMediaStrip = d.dockMediaStrip;
            if (Array.isArray(d.dockPinned)) dockPinned = d.dockPinned;
            if (d.notificationPosition === "top-left" || d.notificationPosition === "top-center"
                || d.notificationPosition === "top-right" || d.notificationPosition === "bottom-left"
                || d.notificationPosition === "bottom-center" || d.notificationPosition === "bottom-right") {
                notificationPosition = d.notificationPosition;
            }
            if (Array.isArray(d.launcherPinned)) launcherPinned = d.launcherPinned;
            if (Array.isArray(d.launcherRecent)) launcherRecent = d.launcherRecent;
            if (d.synthViewMode === "list" || d.synthViewMode === "grid" || d.synthViewMode === "compact") synthViewMode = d.synthViewMode;
            if (typeof d.synthPointerTilt === "boolean") synthPointerTilt = d.synthPointerTilt;
            if (d.ipodPlacement === "center" || d.ipodPlacement === "pocket") ipodPlacement = d.ipodPlacement;
            if (typeof d.ipodFinish === "string") ipodFinish = d.ipodFinish;
            if (typeof d.ipodLcdMesh === "boolean") ipodLcdMesh = d.ipodLcdMesh;
            if (typeof d.ipodPointerTilt === "boolean") ipodPointerTilt = d.ipodPointerTilt;
            if (typeof d.lyricsEnabled === "boolean") lyricsEnabled = d.lyricsEnabled;
            if (typeof d.posterSlap === "boolean") posterSlap = d.posterSlap;
            if (typeof d.userName === "string" && d.userName.length > 0) userName = d.userName;
            if (typeof d.userAvatar === "string") userAvatar = d.userAvatar;
            if (typeof d.wallpaperDir === "string" && d.wallpaperDir.length > 0) wallpaperDir = d.wallpaperDir;
            if (typeof d.currentWallpaper === "string") currentWallpaper = d.currentWallpaper;
        } catch (e) {}
        _applying = false;
        loaded = true;
        ValenPalette.mode = colorMode;
        ValenPalette.customSeed = customSeed;
        ValenPalette.customBlackWall = customBlackWall;
        Motion.reducedMotion = reducedMotion;
    }

    readonly property Timer _saveTimer: Timer {
        id: saveTimer
        interval: 220
        repeat: false
        onTriggered: {
            mkdirProc.command = Runtime.isRyoku
                ? ["mkdir", "-p", settings.configDir, settings.ryokuConfigDir]
                : ["mkdir", "-p", settings.configDir];
            mkdirProc.running = true;
        }
    }

    readonly property Process _mkdirProc: Process {
        id: mkdirProc
        onExited: {
            var raw = settings.serialize();
            configFile.setText(raw);
            if (Runtime.isRyoku) ryokuConfigFile.setText(raw);
        }
    }

    function syncRyokuSettings() {
        if (!Runtime.isRyoku) return;
        ryokuConfigFile.reload();
        var raw = ryokuConfigFile.text();
        if (raw && raw.trim().length > 0) _loadFromJson(raw);
    }

    readonly property FileView _configFile: FileView {
        id: configFile
        path: settings.configPath
        blockLoading: true
        watchChanges: true
        printErrors: false
        onLoaded: settings._loadFromJson(text())
        onLoadFailed: {
            settings.loaded = true;
            ValenPalette.mode = settings.colorMode;
            Motion.reducedMotion = settings.reducedMotion;
        }
        onFileChanged: reload()
    }

    readonly property FileView _ryokuConfigFile: FileView {
        id: ryokuConfigFile
        path: settings.ryokuConfigPath
        blockLoading: true
        watchChanges: true
        printErrors: false
        onLoaded: if (Runtime.isRyoku) settings._loadFromJson(text())
        onFileChanged: if (Runtime.isRyoku) reload()
    }
}
