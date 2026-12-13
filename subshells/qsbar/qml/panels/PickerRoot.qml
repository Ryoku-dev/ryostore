import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku

// What the image picker panels read from their `root`. On the bar that root
// is Theme; the wallpaper picker part has no bar, so this carries the same
// fields from the same sources: the qsbar settings in shell.json (`qsbar`
// namespace) and Ryoku's palette, with Theme's colour rules.
QtObject {
    id: root

    property bool imagePickerVisible: false
    property string imagePickerMode: "wallpaper"   // "theme" or "wallpaper"
    property var activePopupScreen: null

    readonly property var settings: Ryoku.Config.qsbar || ({})
    readonly property string pickerStyle: root.settings.pickerStyle === "hearthstone"
        || root.settings.pickerStyle === "carousel" ? root.settings.pickerStyle : "tanzaku"

    readonly property string omarchyCurrentRoot: Quickshell.env("HOME") + "/.config/ryoku/current"
    readonly property string omarchyInstallRoot: Quickshell.env("HOME") + "/.local/share/ryoku"
    readonly property string themeNamePath: root.omarchyCurrentRoot + "/theme.name"
    readonly property string currentBackgroundPath: root.omarchyCurrentRoot + "/background"
    readonly property var wallpaperSourcePaths: [
        Paths.picturesDir + "/Wallpapers",
        Paths.picturesDir + "/livewalls"
    ]

    readonly property color paper: Ryoku.Theme.surface
    readonly property color ink: Ryoku.Theme.onSurface
    readonly property color sumi: Ryoku.Theme.onSurfaceVariant
    readonly property color sumiHi: Qt.rgba(sumi.r*0.45 + ink.r*0.55, sumi.g*0.45 + ink.g*0.55, sumi.b*0.45 + ink.b*0.55, 1.0)
    readonly property color foregroundSoft: Qt.rgba(
        ink.r * 0.88 + paper.r * 0.12,
        ink.g * 0.88 + paper.g * 0.12,
        ink.b * 0.88 + paper.b * 0.12,
        1.0)
    readonly property string barColor: typeof root.settings.barColor === "string" ? root.settings.barColor : "color01"
    readonly property color seal: {
        switch (root.barColor) {
        case "color02": return Ryoku.Theme.secondary
        case "color03": return Ryoku.Theme.tertiary
        case "color04": return Ryoku.Theme.primaryContainer
        case "color05": return Ryoku.Theme.secondaryContainer
        case "color06": return Ryoku.Theme.tertiaryContainer
        case "color07": return Ryoku.Theme.inverseSurface
        case "foreground": return root.foregroundSoft
        default: return Ryoku.Theme.primary
        }
    }
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property color sep: Qt.rgba(ink.r, ink.g, ink.b, 0.18)
    readonly property color frameWeak: Qt.rgba(ink.r, ink.g, ink.b, 0.05)

    function evenW(w) { return 2 * Math.round(w / 2) }

    // Opens on the named output (else the focused one) in the given mode.
    function openOn(mon, mode) {
        const name = String(mon || Wm.focusedOutput || "")
        const screens = Quickshell.screens
        let screen = null
        for (let i = 0; i < screens.length; i++)
            if (String(screens[i].name) === name) screen = screens[i]
        root.activePopupScreen = screen || (screens.length > 0 ? screens[0] : null)
        if (root.imagePickerVisible && root.imagePickerMode !== mode)
            root.imagePickerVisible = false
        root.imagePickerMode = mode === "theme" ? "theme" : "wallpaper"
        root.imagePickerVisible = true
    }
}
