pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../config"

// Ryoku adapter for Ambxst's Colors: the same 98 colour roles, read from
// Ryoku's palette (Theme follows Settings: Ryoku colours or the wallpaper,
// light or dark) instead of ~/.cache/ambxst/colors.json, and without the
// eleven app-theme writers (Ryoku's theme daemon themes apps).
//
// Material roles map one to one (Ambxst's "over*" are Material's "on*").
// The fixed and dim roles fall back to their nearest role when the palette
// does not carry them. Ambxst's red/green/yellow/blue/magenta/cyan family is
// matugen's harmonised custom colours; here each hue is nudged toward the
// primary hue and given the tone matugen uses for the mode.
QtObject {
    id: root

    readonly property bool dark: Ryoku.Theme.dark

    // A role Ryoku's palette carries, else `fallback`. With wallpaper colours
    // Theme.role answers keys outside its 30 roles (background, the fixed and
    // dim roles, inversePrimary) from Scheme's typed properties, which lack
    // them, so it returns undefined; those come from the daemon's verbatim role
    // set (colors.json, written for the current light or dark mode) instead.
    function role(key, fallback) {
        const value = Ryoku.Theme.role(key, undefined);
        if (value !== undefined && value !== null && String(value) !== "")
            return value;
        if (Ryoku.Theme.matchWallpaper) {
            const raw = Ryoku.Scheme.roles[key];
            if (typeof raw === "string" && raw.length > 0)
                return raw;
        }
        return fallback;
    }

    // A fixed hue, harmonised toward primary by up to 15 degrees, at matugen's
    // tone for the role: light on dark, deep on light; containers the reverse.
    function accent(hue, container) {
        const primaryHue = Ryoku.Theme.primary.hslHue >= 0 ? Ryoku.Theme.primary.hslHue * 360 : hue;
        let delta = ((primaryHue - hue + 540) % 360) - 180;
        delta = Math.max(-15, Math.min(15, delta * 0.5));
        const h = (((hue + delta) % 360) + 360) % 360 / 360;
        const s = container ? 0.42 : 0.72;
        const l = container ? (root.dark ? 0.26 : 0.86) : (root.dark ? 0.78 : 0.40);
        return Qt.hsla(h, s, l, 1);
    }

    // Legible ink for a fill, as the "over" roles.
    function onColor(fill) {
        return Ryoku.Theme.inkOn(fill, root.dark ? Qt.rgba(0.08, 0.08, 0.08, 1) : Qt.rgba(1, 1, 1, 1), 4.5);
    }

    // Kept for compatibility: upstream regenerated app themes on this signal.
    signal fileChanged()
    // Upstream's FileView signalled `loaded` after each palette reload, and
    // canvases (the gradient stops editor) repaint on it; here a palette
    // change is a change of its anchoring roles, coalesced to one signal.
    signal loaded()
    function paletteChanged() { Qt.callLater(root.loaded); }
    onBackgroundChanged: root.paletteChanged()
    onPrimaryChanged: root.paletteChanged()
    onOverBackgroundChanged: root.paletteChanged()

    property color backgroundBase: root.role("background", Ryoku.Theme.surfaceContainerLowest)
    property color background: Config.oledMode ? "#000000" : root.backgroundBase

    property color overBackground: Ryoku.Theme.onSurface
    property color surface: Qt.tint(background, Qt.rgba(overBackground.r, overBackground.g, overBackground.b, 0.1))
    property color surfaceBright: Qt.tint(background, Qt.rgba(overBackground.r, overBackground.g, overBackground.b, 0.2))
    property color surfaceContainer: Ryoku.Theme.surfaceContainer
    property color surfaceContainerHigh: Ryoku.Theme.surfaceContainerHigh
    property color surfaceContainerHighest: Ryoku.Theme.surfaceContainerHighest
    property color surfaceContainerLow: Ryoku.Theme.surfaceContainerLow
    property color surfaceContainerLowest: Ryoku.Theme.surfaceContainerLowest
    property color surfaceDim: root.role("surfaceDim", root.backgroundBase)
    property color surfaceTint: Ryoku.Theme.surfaceTint
    property color surfaceVariant: Ryoku.Theme.surfaceVariant

    property color primary: Ryoku.Theme.primary
    property color primaryContainer: Ryoku.Theme.primaryContainer
    property color primaryFixed: root.role("primaryFixed", Ryoku.Theme.primaryContainer)
    property color primaryFixedDim: root.role("primaryFixedDim", Ryoku.Theme.primary)
    property color secondary: Ryoku.Theme.secondary
    property color secondaryContainer: Ryoku.Theme.secondaryContainer
    property color secondaryFixed: root.role("secondaryFixed", Ryoku.Theme.secondaryContainer)
    property color secondaryFixedDim: root.role("secondaryFixedDim", Ryoku.Theme.secondary)
    property color tertiary: Ryoku.Theme.tertiary
    property color tertiaryContainer: Ryoku.Theme.tertiaryContainer
    property color tertiaryFixed: root.role("tertiaryFixed", Ryoku.Theme.tertiaryContainer)
    property color tertiaryFixedDim: root.role("tertiaryFixedDim", Ryoku.Theme.tertiary)
    property color error: Ryoku.Theme.error
    property color errorContainer: Ryoku.Theme.errorContainer

    property color overSurface: Ryoku.Theme.onSurface
    property color overSurfaceVariant: Ryoku.Theme.onSurfaceVariant
    property color overPrimary: Ryoku.Theme.onPrimary
    property color overPrimaryContainer: Ryoku.Theme.onPrimaryContainer
    property color overPrimaryFixed: root.role("onPrimaryFixed", Ryoku.Theme.onPrimaryContainer)
    property color overPrimaryFixedVariant: root.role("onPrimaryFixedVariant", Ryoku.Theme.onPrimaryContainer)
    property color overSecondary: Ryoku.Theme.onSecondary
    property color overSecondaryContainer: Ryoku.Theme.onSecondaryContainer
    property color overSecondaryFixed: root.role("onSecondaryFixed", Ryoku.Theme.onSecondaryContainer)
    property color overSecondaryFixedVariant: root.role("onSecondaryFixedVariant", Ryoku.Theme.onSecondaryContainer)
    property color overTertiary: Ryoku.Theme.onTertiary
    property color overTertiaryContainer: Ryoku.Theme.onTertiaryContainer
    property color overTertiaryFixed: root.role("onTertiaryFixed", Ryoku.Theme.onTertiaryContainer)
    property color overTertiaryFixedVariant: root.role("onTertiaryFixedVariant", Ryoku.Theme.onTertiaryContainer)
    property color overError: Ryoku.Theme.onError
    property color overErrorContainer: Ryoku.Theme.onErrorContainer

    property color inverseOnSurface: Ryoku.Theme.inverseOnSurface
    property color inversePrimary: root.role("inversePrimary", root.dark ? Qt.darker(Ryoku.Theme.primary, 1.8) : Qt.lighter(Ryoku.Theme.primary, 1.6))
    property color inverseSurface: Ryoku.Theme.inverseSurface
    property color outline: Ryoku.Theme.outline
    property color outlineVariant: Ryoku.Theme.outlineVariant
    property color scrim: Ryoku.Theme.scrim
    property color shadow: Ryoku.Theme.shadow
    property color sourceColor: Ryoku.Theme.primary

    property color red: root.accent(0, false)
    property color redContainer: root.accent(0, true)
    property color lightRed: Qt.lighter(root.red, root.dark ? 1.06 : 0.94)
    property color overRed: root.onColor(root.red)
    property color overRedContainer: root.onColor(root.redContainer)
    property color redSource: "#ff0000"
    property color redValue: "#ff0000"
    property color green: root.accent(125, false)
    property color greenContainer: root.accent(125, true)
    property color lightGreen: Qt.lighter(root.green, root.dark ? 1.06 : 0.94)
    property color overGreen: root.onColor(root.green)
    property color overGreenContainer: root.onColor(root.greenContainer)
    property color greenSource: "#00ff00"
    property color greenValue: "#00ff00"
    property color yellow: root.accent(55, false)
    property color yellowContainer: root.accent(55, true)
    property color lightYellow: Qt.lighter(root.yellow, root.dark ? 1.06 : 0.94)
    property color overYellow: root.onColor(root.yellow)
    property color overYellowContainer: root.onColor(root.yellowContainer)
    property color yellowSource: "#ffff00"
    property color yellowValue: "#ffff00"
    property color blue: root.accent(220, false)
    property color blueContainer: root.accent(220, true)
    property color lightBlue: Qt.lighter(root.blue, root.dark ? 1.06 : 0.94)
    property color overBlue: root.onColor(root.blue)
    property color overBlueContainer: root.onColor(root.blueContainer)
    property color blueSource: "#0000ff"
    property color blueValue: "#0000ff"
    property color magenta: root.accent(300, false)
    property color magentaContainer: root.accent(300, true)
    property color lightMagenta: Qt.lighter(root.magenta, root.dark ? 1.06 : 0.94)
    property color overMagenta: root.onColor(root.magenta)
    property color overMagentaContainer: root.onColor(root.magentaContainer)
    property color magentaSource: "#ff00ff"
    property color magentaValue: "#ff00ff"
    property color cyan: root.accent(185, false)
    property color cyanContainer: root.accent(185, true)
    property color lightCyan: Qt.lighter(root.cyan, root.dark ? 1.06 : 0.94)
    property color overCyan: root.onColor(root.cyan)
    property color overCyanContainer: root.onColor(root.cyanContainer)
    property color cyanSource: "#00ffff"
    property color cyanValue: "#00ffff"
    // white is the neutral slot of the terminal set.
    property color white: root.dark ? Qt.rgba(0.88, 0.88, 0.88, 1) : Qt.rgba(0.25, 0.25, 0.25, 1)
    property color whiteContainer: root.dark ? Qt.rgba(0.22, 0.22, 0.22, 1) : Qt.rgba(0.88, 0.88, 0.88, 1)
    property color overWhite: root.onColor(root.white)
    property color overWhiteContainer: root.onColor(root.whiteContainer)
    property color whiteSource: "#ffffff"
    property color whiteValue: "#ffffff"

    property color criticalText: "#FF6B08"
    property color criticalRed: "#FF0028"

    // Semantic aliases
    property color warning: root.yellow
    property color success: root.green

    // List of available color names for color pickers (excludes internal/source colors)
    readonly property var availableColorNames: ["background", "surface", "surfaceBright", "surfaceContainer", "surfaceContainerHigh", "surfaceContainerHighest", "surfaceContainerLow", "surfaceContainerLowest", "surfaceDim", "surfaceTint", "surfaceVariant", "primary", "primaryContainer", "primaryFixed", "primaryFixedDim", "secondary", "secondaryContainer", "secondaryFixed", "secondaryFixedDim", "tertiary", "tertiaryContainer", "tertiaryFixed", "tertiaryFixedDim", "error", "errorContainer", "overBackground", "overSurface", "overSurfaceVariant", "overPrimary", "overPrimaryContainer", "overPrimaryFixed", "overPrimaryFixedVariant", "overSecondary", "overSecondaryContainer", "overSecondaryFixed", "overSecondaryFixedVariant", "overTertiary", "overTertiaryContainer", "overTertiaryFixed", "overTertiaryFixedVariant", "overError", "overErrorContainer", "outline", "outlineVariant", "inversePrimary", "inverseSurface", "inverseOnSurface", "shadow", "scrim", "blue", "blueContainer", "overBlue", "overBlueContainer", "lightBlue", "cyan", "cyanContainer", "overCyan", "overCyanContainer", "lightCyan", "green", "greenContainer", "overGreen", "overGreenContainer", "lightGreen", "magenta", "magentaContainer", "overMagenta", "overMagentaContainer", "lightMagenta", "red", "redContainer", "overRed", "overRedContainer", "lightRed", "yellow", "yellowContainer", "overYellow", "overYellowContainer", "lightYellow", "white", "whiteContainer", "overWhite", "overWhiteContainer"]
}
