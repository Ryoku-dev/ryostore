pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import inir.services
import shell.services as Ryoku

// The colour theme in use, in upstream's ThemeService API, decided by Ryoku. Ryoku's theme daemon is the only author
// of colour math: it writes the palette the shell, the terminals and the apps share, so nothing here runs a colour
// pipeline.
//  - A colour theme is one of the schemes Shima installs into Ryoku's theme library (`iris-<theme>`). In the iRiS
//    family choosing one applies the whole look (`ryoku-shell shells apply iris iris-<theme>`); the other families
//    change colours and light or dark only.
//  - "auto" is the wallpaper's palette (`ryoku-shell theme Wallpaper`); a scheme of Ryoku's own reads as "custom".
Singleton {
    id: root

    function _log(...args): void {
        if (Quickshell.env("QS_DEBUG") === "1") console.log(...args);
    }

    readonly property bool ready: true
    readonly property string panelFamily: Config.options?.panelFamily ?? "iris"
    readonly property var _presets: {
        const record = Ryoku.Shells.item("iris")
        return record && record.provides ? Array.from(record.provides.preset ?? []) : []
    }
    function _presetRow(themeId: string): var {
        const id = "iris-" + String(themeId ?? "")
        return root._presets.find(row => row && row.id === id && typeof row?.data?.system?.colorscheme === "string") ?? null
    }
    function presetFor(themeId: string): string {
        return root._presetRow(themeId)?.id ?? ""
    }
    readonly property string currentTheme: {
        const name = String(Ryoku.Config.settingsFrame().theme?.theme ?? "Wallpaper")
        // Both follow the wallpaper; a new account is on Default.
        if (["Default", "Wallpaper"].includes(name) && Ryoku.Config.matchWallpaper) return "auto"
        const id = name.startsWith("iris-") ? name.slice(5) : ""
        return ThemePresets.presets.some(entry => entry.id === id && entry.colors) ? id : "custom"
    }
    readonly property bool isAutoTheme: root.currentTheme === "auto"

    // A family can hand its own surface to the apps (services/ryoku/AppsPalette.qml passes it on).
    readonly property bool familyAppsSurface: Boolean(Plugins.setting(root.panelFamily, "appsSurface", false))
    property string appsSurfaceSeed: ""
    property string appsRoleGeneration: ""
    property string familyMode: ""

    // As upstream: a light or dark scheme picked in a family is the desktop's mode too. A family that keeps one (NiHiL is
    // dark) brings it along when it comes on, and the next family gets back the mode the person had.
    readonly property string familyScheme: Config.ready && Plugins.ready
        ? String(Plugins.setting(root.panelFamily, "scheme", "auto")) : ""
    property string followedScheme: ""
    property string followedFamily: ""
    onFamilySchemeChanged: Qt.callLater(root.followFamilyScheme)
    onPanelFamilyChanged: Qt.callLater(root.followFamilyScheme)
    function followFamilyScheme(): void {
        if (root.familyScheme === "") return
        const started = root.followedFamily !== "", moved = root.followedFamily !== root.panelFamily
        const picked = root.followedScheme !== root.familyScheme && root.familyScheme !== "auto"
        root.followedFamily = root.panelFamily
        root.followedScheme = root.familyScheme
        if (!started || !moved && !picked) return
        const dark = root.familyScheme === "auto" ? root.savedDarkMode : root.familyScheme === "dark"
        if (dark === Appearance.m3colors.darkmode) return
        if (moved) MaterialThemeLoader.askMode(dark)
        else MaterialThemeLoader.setDarkMode(dark)
    }
    // The saved choice follows Ryoku's own switch, except while a family's scheme decides.
    Connections {
        target: Appearance.m3colors
        function onDarkmodeChanged(): void {
            if (root.familyScheme === "auto" && root.savedDarkMode !== Appearance.m3colors.darkmode)
                Config.setNestedValue("appearance.customTheme.darkmode", Appearance.m3colors.darkmode)
        }
    }

    function setTheme(themeId, applyExternal = true): void {
        const id = String(themeId ?? "")
        if (id.length === 0) return
        let recent = Array.from(Config.options?.appearance?.recentThemes ?? []).filter(t => t !== id)
        recent.unshift(id)
        Config.setNestedValues({ "appearance.theme": id, "appearance.recentThemes": recent.slice(0, 4) })
        if (id === "auto") {
            Quickshell.execDetached(["ryoku-shell", "theme", "Wallpaper"])
            return
        }
        const row = root._presetRow(id)
        if (row && root.panelFamily === "iris") {
            Quickshell.execDetached(["ryoku-shell", "shells", "apply", "iris", row.id])
            return
        }
        if (row) {
            Quickshell.execDetached(["ryoku-shell", "theme", row.data.system.colorscheme])
            if (row.data.system.mode) MaterialThemeLoader.setDarkMode(row.data.system.mode !== "light")
            return
        }
        if (id === "dark" || id === "light") {
            MaterialThemeLoader.setDarkMode(id === "dark")
            return
        }
        // "custom" and any theme Shima ships no scheme for are Ryoku's own palette work: its colour settings.
        root._openColours()
    }
    function _openColours(): void {
        Quickshell.execDetached(["ryogami", "wallpaper", "settings", "colours"])
    }

    // A saved or Hub colour theme's own colours become Ryoku's palette in Ryoku's colour settings, never here.
    function applyCustomColors(colors: var): void {
        root._openColours()
    }

    // Upstream re-ran its wallpaper colour pipeline. Ryoku's daemon regenerates on every wallpaper or palette change
    // and pushes it; this re-reads what it wrote.
    function regenerateAutoTheme(): void {
        MaterialThemeLoader.reapplyTheme()
    }
    function applyCurrentTheme(applyExternal = true): void {
        MaterialThemeLoader.reapplyTheme()
    }

    // A light or dark switch made by writing the option (Appearance.toggleDarkMode on a fixed theme) reaches Ryoku.
    readonly property bool savedDarkMode: Config.options?.appearance?.customTheme?.darkmode ?? true
    onSavedDarkModeChanged: if (Config.ready && !root.isAutoTheme && root.savedDarkMode !== Appearance.m3colors.darkmode) MaterialThemeLoader.setDarkMode(root.savedDarkMode)

    // ── Global style ────────────────────────────────────────────────────
    // Single owner of "what does selecting style X write to config". This
    // lived in three places (both settings families and the action registry)
    // that had already drifted: waffle ignored the per-style corner defaults
    // entirely, and the action registry had no cookie branch at all, so cookie
    // silently inherited material's corner style.

    function cornerStyleForGlobalStyle(styleId: string): int {
        const styles = Appearance.styleConfig?.globalStyleCornerStyles
        switch (styleId) {
        case "cards": return styles?.cards ?? 3
        case "aurora": return styles?.aurora ?? 1
        case "liquid": return styles?.liquid ?? 1
        case "inir": return styles?.inir ?? 1
        case "angel": return styles?.angel ?? 1
        case "regalia": return styles?.regalia ?? 1
        case "zzz": return styles?.zzz ?? 0
        case "cookie": return styles?.cookie ?? 1
        case "editorial": return styles?.editorial ?? 1
        default: return styles?.material ?? 1
        }
    }

    function setGlobalStyle(styleId: string): void {
        root._log("[ThemeService] setGlobalStyle:", styleId)
        const cards = styleId === "cards"
        let cornerStyle = root.cornerStyleForGlobalStyle(styleId)
        // Hug (0) leaves no float gap for angel's escalonado shadows to land in.
        if (styleId === "angel" && cornerStyle === 0)
            cornerStyle = 1
        // The style lives where the active family keeps it (plugin.json settings.globalStyle); its cards and corner
        // presets go to the bar, dock and sidebars of the family that owns that style.
        const styleKey = Plugins.settingKey(Plugins.active, "globalStyle")
        if (styleKey.length === 0)
            return
        const owner = styleKey.split(".")[0]
        const values = {}
        values[`${styleKey}.globalStyle`] = styleId
        values[`${owner}.dock.cardStyle`] = cards
        values[`${owner}.sidebar.cardStyle`] = cards
        values[`${owner}.bar.cornerStyle`] = cornerStyle
        Config.setNestedValues(values)
    }

    readonly property var globalStyles: ["material", "cards", "aurora", "liquid", "inir", "angel", "regalia", "zzz", "cookie", "editorial"]

    /// The Global Style every Material surface and desktop widget follows: material, cards, aurora, liquid, inir,
    /// angel, regalia, zzz, cookie or editorial.
    IpcHandler {
        target: "globalStyle"
        /// Switch to a style by name, with its bar corner and card defaults
        function set(style: string): string {
            const id = String(style ?? "").trim().toLowerCase()
            if (!root.globalStyles.includes(id))
                return "Unknown style: " + root.globalStyles.join(", ")
            root.setGlobalStyle(id)
            return id
        }
        /// Return the active style
        function get(): string { return Appearance.styleId }
        /// List the styles
        function list(): string { return root.globalStyles.join(", ") }
    }

    /// The system's light or dark mode, the one the shell and your apps share.
    IpcHandler {
        target: "colorMode"
        /// `dark`, `light` or `toggle`
        function set(mode: string): string {
            const wanted = String(mode ?? "").trim().toLowerCase()
            if (wanted === "toggle") { MaterialThemeLoader.setDarkMode(!Appearance.m3colors.darkmode); return "toggled" }
            if (!["dark", "light"].includes(wanted)) return "Unknown mode: dark, light or toggle"
            MaterialThemeLoader.setDarkMode(wanted === "dark")
            return wanted
        }
        /// JSON: the mode in use, the colour theme and the saved choice
        function get(): string {
            return JSON.stringify({
                mode: Appearance.m3colors.darkmode ? "dark" : "light",
                colourTheme: root.currentTheme,
                saved: (Config.options?.appearance?.customTheme?.darkmode ?? true) ? "dark" : "light"
            })
        }
    }

    // Theme Scheduling
    readonly property bool scheduleEnabled: Config.options?.appearance?.themeSchedule?.enabled ?? false
    
    function isNightTime(): bool {
        const now = new Date()
        const currentMinutes = now.getHours() * 60 + now.getMinutes()
        
        const dayStart = Config.options?.appearance?.themeSchedule?.dayStart ?? "06:00"
        const nightStart = Config.options?.appearance?.themeSchedule?.nightStart ?? "18:00"
        
        const [dayH, dayM] = dayStart.split(":").map(Number)
        const [nightH, nightM] = nightStart.split(":").map(Number)
        
        const dayMinutes = dayH * 60 + dayM
        const nightMinutes = nightH * 60 + nightM
        
        // Night if before day start or after night start
        return currentMinutes < dayMinutes || currentMinutes >= nightMinutes
    }
    
    function applyScheduledTheme(): void {
        if (!scheduleEnabled) return
        
        const schedule = Config.options?.appearance?.themeSchedule
        const targetTheme = isNightTime() ? schedule?.nightTheme : schedule?.dayTheme
        
        if (targetTheme && targetTheme !== currentTheme) {
            root._log("[ThemeService] Schedule: switching to", targetTheme)
            setTheme(targetTheme, true)
        }
    }
    
    Timer {
        interval: 60000  // Check every minute
        running: root.scheduleEnabled
        repeat: true
        triggeredOnStart: true
        onTriggered: root.applyScheduledTheme()
    }
}
