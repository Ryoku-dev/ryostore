/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"

// Item-store preferences: ~/.config/ryoku/subshells/pyromaniac/settings.json.
// The Hub's descriptor (data/settings) writes the same file and keys.
Singleton {
    id: s

    readonly property string path: {
        var cfg = Quickshell.env("XDG_CONFIG_HOME");
        if (!cfg || cfg.length === 0) cfg = Quickshell.env("HOME") + "/.config";
        return cfg + "/ryoku/subshells/pyromaniac/settings.json";
    }

    readonly property bool cityEnabled: adapter.cityEnabled
    readonly property bool cityAutohide: adapter.cityAutohide
    readonly property int cityWidth: Math.max(240, Math.min(360, adapter.cityWidth))
    readonly property int cityPixel: Math.max(2, Math.min(4, adapter.cityPixel))
    readonly property string launcherIntro: ["full", "quick", "off"].indexOf(adapter.launcherIntro) >= 0 ? adapter.launcherIntro : "full"
    readonly property int launcherSpeed: [50, 100, 150, 200].indexOf(adapter.launcherSpeed) >= 0 ? adapter.launcherSpeed : 100
    readonly property bool clock24: adapter.clock24
    readonly property bool reducedMotion: adapter.reducedMotion
    readonly property int stagePixel: Math.max(2, Math.min(4, adapter.stagePixel))
    readonly property bool cityTicker: adapter.cityTicker
    readonly property bool screencopy: adapter.screencopy
    readonly property bool ditherIcons: adapter.ditherIcons
    readonly property string paletteMode: ["pyro", "accent", "full"].indexOf(adapter.paletteMode) >= 0 ? adapter.paletteMode : "pyro"
    readonly property bool cityFollowsPalette: adapter.cityFollowsPalette
    readonly property bool barAutohide: adapter.barAutohide

    property bool hostReducedMotion: false
    readonly property bool motionReduced: reducedMotion || hostReducedMotion
    property var hostPalette: null

    readonly property string _matugenPath: {
        var cache = Quickshell.env("XDG_CACHE_HOME");
        if (!cache || cache.length === 0) cache = Quickshell.env("HOME") + "/.cache";
        return cache + "/ryoku/colors.json";
    }
    property var _cachedPalette: null

    function _syncPalette() {
        Pyro.paletteMode = paletteMode;
        Pyro.wallpaperColors = hostPalette ? hostPalette : _cachedPalette;
    }

    onPaletteModeChanged: _syncPalette()
    onHostPaletteChanged: _syncPalette()
    on_CachedPaletteChanged: _syncPalette()
    Component.onCompleted: _syncPalette()

    function set(key, value) {
        if (key === "cityEnabled") adapter.cityEnabled = Boolean(value);
        else if (key === "cityAutohide") adapter.cityAutohide = Boolean(value);
        else if (key === "cityWidth") adapter.cityWidth = Math.max(240, Math.min(360, Number(value) || 300));
        else if (key === "cityPixel") adapter.cityPixel = Math.max(2, Math.min(4, Number(value) || 3));
        else if (key === "launcherIntro") adapter.launcherIntro = ["full", "quick", "off"].indexOf(String(value)) >= 0 ? String(value) : "full";
        else if (key === "launcherSpeed") adapter.launcherSpeed = [50, 100, 150, 200].indexOf(Number(value)) >= 0 ? Number(value) : 100;
        else if (key === "clock24") adapter.clock24 = Boolean(value);
        else if (key === "reducedMotion") adapter.reducedMotion = Boolean(value);
        else if (key === "stagePixel") adapter.stagePixel = Math.max(2, Math.min(4, Number(value) || 3));
        else if (key === "cityTicker") adapter.cityTicker = Boolean(value);
        else if (key === "screencopy") adapter.screencopy = Boolean(value);
        else if (key === "ditherIcons") adapter.ditherIcons = Boolean(value);
        else if (key === "paletteMode") adapter.paletteMode = ["pyro", "accent", "full"].indexOf(String(value)) >= 0 ? String(value) : "pyro";
        else if (key === "cityFollowsPalette") adapter.cityFollowsPalette = Boolean(value);
        else if (key === "barAutohide") adapter.barAutohide = Boolean(value);
        else return;
        file.writeAdapter();
    }

    function resetDefaults() {
        adapter.cityEnabled = true;
        adapter.cityAutohide = true;
        adapter.cityWidth = 360;
        adapter.cityPixel = 4;
        adapter.launcherIntro = "full";
        adapter.launcherSpeed = 150;
        adapter.clock24 = true;
        adapter.reducedMotion = false;
        adapter.stagePixel = 4;
        adapter.cityTicker = true;
        adapter.screencopy = true;
        adapter.ditherIcons = true;
        adapter.paletteMode = "accent";
        adapter.cityFollowsPalette = true;
        adapter.barAutohide = false;
        file.writeAdapter();
    }

    FileView {
        id: file
        path: s.path
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onLoadFailed: function(error) {
            if (error === FileViewError.FileNotFound) {
                Quickshell.execDetached(["mkdir", "-p", s.path.replace(/\/[^/]*$/, "")]);
                writeAdapter();
            }
        }
        JsonAdapter {
            id: adapter
            property bool cityEnabled: true
            property bool cityAutohide: true
            property int cityWidth: 360
            property int cityPixel: 4
            property string launcherIntro: "full"
            property int launcherSpeed: 150
            property bool clock24: true
            property bool reducedMotion: false
            property int stagePixel: 4
            property bool cityTicker: true
            property bool screencopy: true
            property bool ditherIcons: true
            property string paletteMode: "accent"
            property bool cityFollowsPalette: true
            property bool barAutohide: false
        }
    }

    // Standalone/fallback matugen palette reader (live RyokuAdapter overrides via hostPalette)
    FileView {
        id: matugenFile
        path: s._matugenPath
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                s._cachedPalette = JSON.parse(text());
            } catch (_e) {}
        }
    }
}
