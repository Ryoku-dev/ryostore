import QtQuick
import Quickshell
import shell.services as Ryoku
import "../"
import "../../"
import "../../reusables"
import "../../bar"
import "ThemeCatalog.js" as Catalog

// Ryoku: upstream's ThemeTabState also holds the wallpaper folder, Matugen and
// custom-theme state. Ryoku owns wallpaper and colours (the tab's "Desktop
// appearance" row opens them). What remains: Serpantinum's themes from
// ThemeCatalog.js, filtered and revealed as upstream does, each applied as its store
// preset through Ryoku; the appearance rows, where light or dark and the font change
// Ryoku's own settings (ryogami theme.mode, shell.json fontFamily), the border radius
// is Python's authored radius (used with Subshell design), and element opacity and
// the blurred wallpaper background are upstream's (theme.elementOpacity,
// theme.blurBackground, theme.blurStyle); and the opt-in christmas decorations
// switch (theme.christmasDecorations).
GuideTab {
    id: themeTabRoot

    ConfigSection {
        id: themeCfg
        section: "theme"
        defaults: ({ "christmasDecorations": false })
    }

    ConfigSection {
        id: barCfg
        section: "bar"
    }

    property var christmasBarRestore: ({})

    JsonStateFile {
        id: christmasBarState
        path: Caching.stateDir + "/christmas_bar_restore.json"
        onLoaded: (json) => themeTabRoot.christmasBarRestore = JSON.parse(json) || {}
    }

    readonly property var themeSettings: themeCfg.values
    readonly property int currentElementOpacity: themeSettings.elementOpacity !== undefined ? Number(themeSettings.elementOpacity) : 100
    readonly property string currentBlurStyle: themeSettings.blurStyle === "liquid" ? "liquid" : "blur"
    readonly property bool currentBlurBackground: themeSettings.blurBackground !== undefined ? Boolean(themeSettings.blurBackground) : false
    readonly property bool currentChristmasDecorations: themeSettings.christmasDecorations === true

    // Light or dark is the desktop's (Ryoku Settings › Style), so it is always choosable.
    readonly property bool useMatugen: true
    readonly property string currentMode: Ryoku.Theme.dark ? "dark" : "light"
    readonly property string effectiveMode: currentMode
    // The font is Ryoku's one system font; the radius is Python's authored radius.
    readonly property string currentFontFamily: ThemeBackend.makerFont || Config.globalFontFamily || ThemeBackend.fontFamily
    readonly property int currentBorderRadius: themeSettings.borderRadius !== undefined ? Number(themeSettings.borderRadius) : 8

    property var curatedFonts: ThemeBackend.bundledNames
    property var blockedFontPatterns: [".notdef", "cursor", "emoji", "symbol", "pcf"]
    property var availableFonts: []

    function loadAvailableFonts() {
        if (availableFonts.length > 0) return;
        let curated = themeTabRoot.curatedFonts;
        let dedupedCurated = [];
        let seen = new Set();

        for (let i = 0; i < curated.length; i++) {
            let key = curated[i].toLowerCase().trim();
            if (!seen.has(key)) {
                seen.add(key);
                dedupedCurated.push(curated[i]);
            }
        }

        let rest = [];
        let raw = Qt.fontFamilies();
        for (let i = 0; i < raw.length; i++) {
            let name = raw[i];
            let key = name.toLowerCase().trim();

            if (seen.has(key)) continue;

            let blocked = false;
            for (let j = 0; j < themeTabRoot.blockedFontPatterns.length; j++) {
                if (key.indexOf(themeTabRoot.blockedFontPatterns[j]) !== -1) {
                    blocked = true;
                    break;
                }
            }
            if (blocked) continue;

            seen.add(key);
            rest.push(name);
        }
        rest.sort(function(a, b) { return a.localeCompare(b); });
        let combined = dedupedCurated.concat(rest);
        if (themeTabRoot.currentFontFamily && combined.indexOf(themeTabRoot.currentFontFamily) === -1) {
            combined.push(themeTabRoot.currentFontFamily);
        }
        themeTabRoot.availableFonts = combined;
    }

    function getSnappedRadius(rawVal) {
        let snapPoints = [0, 2, 4, 8, 10, 16, 24, 32, 48, 52, 58, 64];
        let rounded = Math.round(rawVal);
        let closest = snapPoints[0];
        let minDiff = Math.abs(rounded - snapPoints[0]);
        for (let i = 1; i < snapPoints.length; i++) {
            let diff = Math.abs(rounded - snapPoints[i]);
            if (diff < minDiff) {
                minDiff = diff;
                closest = snapPoints[i];
            }
        }
        if (minDiff <= 2) {
            return closest;
        }
        return rounded;
    }

    // Ryoku: the desktop's wallpaper (Ryoku.Session through the Wallpaper seam); a
    // clip is shown as Ryogami's live still, so the tiles always get an image.
    readonly property string currentWallpaperPath: Wallpaper.currentStill
    readonly property bool isWallpaperVideo: false
    readonly property int wallpaperRevision: Wallpaper.revision

    property var systemPresets: Catalog.themes
    property var userPresets: []
    property string themeSearchText: ""

    // The active theme: one made in the editor, else the one Ryoku applied last (ThemeBackend.appliedPreset).
    readonly property string currentPreset: {
        if (themeSettings.customTheme) return themeSettings.customTheme.name;
        for (let i = 0; i < systemPresets.length; i++) {
            let p = systemPresets[i];
            if (!p.isDivider && p.preset === ThemeBackend.appliedPreset) return p.name;
        }
        return "";
    }

    readonly property var filteredUserPresets: {
        let txt = themeSearchText.trim().toLowerCase();
        return userPresets.filter(p => txt === "" || p.name.toLowerCase().indexOf(txt) !== -1);
    }

    JsonStateFile {
        id: customThemesState
        path: Caching.stateDir + "/custom_themes.json"
        onLoaded: (json) => themeTabRoot.userPresets = JSON.parse(json) || []
    }

    function saveCustomTheme(theme) {
        userPresets = userPresets.filter(p => p.name !== theme.name).concat([theme]);
        customThemesState.save(userPresets);
    }

    function deleteCustomTheme(name) {
        if (currentPreset === name) themeCfg.set("customTheme", null);
        userPresets = userPresets.filter(p => p.name !== name);
        customThemesState.save(userPresets);
    }

    property var filteredSystemPresets: {
        let txt = themeSearchText.trim().toLowerCase();
        let result = [];
        let pendingDivider = false;
        for (let i = 0; i < themeTabRoot.systemPresets.length; i++) {
            let p = themeTabRoot.systemPresets[i];
            if (p.isDivider) {
                pendingDivider = true;
            } else {
                if (txt === "" || (p.name && p.name.toLowerCase().indexOf(txt) !== -1)) {
                    if (pendingDivider) {
                        result.push({ isDivider: true });
                        pendingDivider = false;
                    }
                    result.push(p);
                }
            }
        }
        return result;
    }

    readonly property int presetTotal: Math.max(filteredUserPresets.length, filteredSystemPresets.length)
    property int revealedCount: 0

    function restartReveal() {
        themeTabRoot.revealedCount = Math.min(themeTabRoot.presetTotal, 12);
        if (themeTabRoot.revealedCount < themeTabRoot.presetTotal) revealTimer.restart();
        else revealTimer.stop();
    }

    onFilteredSystemPresetsChanged: restartReveal()
    Component.onCompleted: restartReveal()

    onVisibleChanged: {
        if (!visible) themeCfg.flush();
    }

    FrameAnimation {
        id: revealTimer
        onTriggered: {
            themeTabRoot.revealedCount = Math.min(themeTabRoot.presetTotal, themeTabRoot.revealedCount + 8);
            if (themeTabRoot.revealedCount >= themeTabRoot.presetTotal) revealTimer.stop();
        }
    }

    function getCardBase(m) { return m.colors && m.colors.base ? m.colors.base : ThemeBackend.base; }
    function getCardText(m) { return m.colors && m.colors.text ? m.colors.text : ThemeBackend.text; }
    function getCardSurface(m) { return m.colors && m.colors.surface0 ? m.colors.surface0 : ThemeBackend.surface0; }
    function getCardColor(m, key) { return (m.colors && m.colors[key]) ? m.colors[key] : ThemeBackend[key]; }
    function getCardDots(m) {
        if (m.colors) return [m.colors.text || ThemeBackend.text, m.colors.blue || ThemeBackend.blue, m.colors.mauve || ThemeBackend.mauve, m.colors.peach || ThemeBackend.peach, m.colors.green || ThemeBackend.green, m.colors.red || ThemeBackend.red];
        return [];
    }

    // Ryoku applies the theme's preset (python-<theme>) to the whole desktop and keeps
    // "Restore my previous look" in Hub. A theme made in the editor colours Python only.
    function applyPreset(modelData) {
        if (!modelData) return;
        if (modelData.isCustom === true) {
            themeCfg.set("customTheme", { "name": modelData.name, "colors": modelData.colors });
            return;
        }
        if (!modelData.preset) return;
        themeCfg.set("customTheme", null);
        Quickshell.execDetached(["ryoku-shell", "shells", "apply", "python", modelData.preset]);
    }

    // Ryoku's system font (shell.json fontFamily), the one Settings › Fonts sets.
    // A maker's font is Python's own choice; any other font is Ryoku's global one.
    function setFontFamily(family) {
        let makers = ThemeBackend.makerFamilies.indexOf(family) >= 0 || ThemeBackend.ownFamilies.indexOf(family) >= 0;
        themeCfg.set("makerFont", makers ? family : "");
        if (!makers) Config.setGlobalFontFamily(family);
    }

    // Ryoku has no font installer of its own: picking a font file opens Settings › Fonts.
    function openFontPicker() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "fonts-icons"]);
    }

    function setBorderRadius(val) {
        themeCfg.set("borderRadius", val);
        if (typeof ThemeBackend !== "undefined") {
            ThemeBackend.reloadColors();
        }
    }

    function setBorderRadiusDebounced(val) {
        themeCfg.setDebounced("borderRadius", val, 250);
    }

    // Keep a colour theme's light/dark pair together when it has both variants.
    function updateModeSetting(mode) {
        let current = String(ThemeBackend.appliedPreset || "");
        let sibling = current.replace(/-(dark|light)$/, "-" + mode);
        if (!themeSettings.customTheme && sibling !== current && systemPresets.some(p => !p.isDivider && p.preset === sibling)) {
            Quickshell.execDetached(["ryoku-shell", "shells", "apply", "python", sibling]);
            return;
        }
        Quickshell.execDetached(["ryogami", "settings", "set", "theme.mode", mode]);
    }

    function setElementOpacityDebounced(val) {
        themeCfg.setDebounced("elementOpacity", val, 100);
    }

    function flushThemeSettings() {
        themeCfg.flush();
    }

    function updateBlurBackgroundSetting(val) {
        themeCfg.set("blurBackground", val);
    }

    function updateBlurStyleSetting(val) {
        themeCfg.set("blurStyle", val);
    }

    function updateChristmasDecorationsSetting(val) {
        themeCfg.set("christmasDecorations", val);
        if (val) applyChristmasBarFaces();
        else restoreChristmasBarFaces();
    }

    function applyChristmasBarFaces() {
        let restore = {};
        let patch = {};
        let ids = BarModuleRegistry.moduleIds();
        for (let i = 0; i < ids.length; i++) {
            let t = BarModuleRegistry.types[ids[i]];
            let target = ids[i] === "workspaces" ? "christmas-2" : "christmas";
            if (!t.styleKey || !t.variants || !t.variants[target]) continue;
            let current = BarModuleRegistry.getModuleVariant(ids[i]);
            if (String(current).indexOf("christmas") === 0) continue;
            restore[t.styleKey] = { before: current, applied: target };
            patch[t.styleKey] = target;
        }
        themeTabRoot.christmasBarRestore = restore;
        christmasBarState.save(restore);
        barCfg.setMany(patch);
    }

    function restoreChristmasBarFaces() {
        let restore = themeTabRoot.christmasBarRestore || {};
        let bar = (Config.rawSettings && Config.rawSettings.bar) || {};
        let patch = {};
        let keys = Object.keys(restore);
        for (let i = 0; i < keys.length; i++) {
            let entry = restore[keys[i]];
            if (entry && bar[keys[i]] === entry.applied) patch[keys[i]] = entry.before;
        }
        themeTabRoot.christmasBarRestore = {};
        christmasBarState.save({});
        barCfg.setMany(patch);
    }
}
