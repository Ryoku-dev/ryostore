pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import shell.services as Ryoku

// The colour theme in use, in upstream's ThemeService API, decided by Ryoku. Ryoku's theme daemon is the only author
// of colour math: it writes the palette the shell, the terminals and the apps share (the palette bridge carries it to
// Spotify, Vesktop and Zen), so nothing here writes another app's config or runs a colour pipeline.
//  - A colour theme is one of the item's store presets, `iris-<theme>` (each names its colorscheme and light or
//    dark); choosing one applies it whole with `ryoku-shell shells apply iris iris-<theme>`.
//  - "auto" is the wallpaper's palette: `ryoku-shell theme Wallpaper`.
//  - The theme in use is the iRiS preset Ryoku applied last (its shells index `lookApplied`) while Ryoku is not
//    following the wallpaper; anything else is "auto".
Singleton {
    id: root

    readonly property bool ready: true
    readonly property string panelFamily: "iris"
    readonly property var _presets: {
        const record = Ryoku.Shells.item("iris")
        return record && record.provides ? Array.from(record.provides.preset ?? []) : []
    }
    function presetFor(themeId: string): string {
        const id = "iris-" + String(themeId ?? "")
        return root._presets.some(row => row && row.id === id && typeof row?.data?.system?.colorscheme === "string") ? id : ""
    }
    readonly property string currentTheme: {
        if (Ryoku.Config.matchWallpaper) return "auto"
        const applied = Ryoku.Shells.index ? Ryoku.Shells.index.lookApplied : null
        const preset = applied && applied.item === "iris" ? String(applied.preset ?? "") : ""
        if (!preset.startsWith("iris-")) return "auto"
        const id = preset.slice(5)
        return ThemePresets.presets.some(entry => entry.id === id && entry.colors) && root.presetFor(id).length > 0 ? id : "auto"
    }
    readonly property bool isAutoTheme: root.currentTheme === "auto"

    // Upstream let a family hand its own surface to the apps' palette (plugin.json setting `appsSurface`). Ryoku's
    // palette is one for the whole desktop, so the shell never seeds it; IrisAppsSync binds its seed here all the same.
    readonly property bool familyAppsSurface: false
    property string appsSurfaceSeed: ""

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
        const preset = root.presetFor(id)
        if (preset.length > 0) {
            Quickshell.execDetached(["ryoku-shell", "shells", "apply", "iris", preset])
            return
        }
        // "custom" and any theme the item ships no preset for are Ryoku's own palette work: its colour settings.
        Quickshell.execDetached(["ryogami", "wallpaper", "settings", "colours"])
    }

    // A saved or Hub colour theme's own colours become Ryoku's palette in Ryoku's colour settings, never here.
    function applyCustomColors(colors: var): void {
        Quickshell.execDetached(["ryogami", "wallpaper", "settings", "colours"])
    }

    // Upstream re-ran its wallpaper colour pipeline. Ryoku's daemon regenerates on every wallpaper or palette change
    // and pushes it; this re-reads what it wrote.
    function regenerateAutoTheme(): void {
        Ryoku.Scheme.reload()
    }
    function applyCurrentTheme(applyExternal = true): void {
        Ryoku.Scheme.reload()
    }
}
