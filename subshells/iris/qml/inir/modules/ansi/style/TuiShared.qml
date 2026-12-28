import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.functions

// ANSi's tokens under the names shared surfaces read (the base's FamilyStyle), so what no family draws for itself still
// sits on the same ground, in the same face, with square corners.
QtObject {
    id: root

    // What the apps wear: the panes' ground, their ink and the accent, whole colours.
    readonly property bool forApps: Boolean(Tui.opt("forApps", true))
    readonly property bool overTheme: Tui.palette !== "terminal" || Tui.accentName !== "wallpaper" || Tui.edited
    function layer(share: real): color { return ColorUtils.mix(Tui.rawGround, Tui.rawInk, share) }
    readonly property var appPalette: root.forApps ? ({
        colLayer0Base: Tui.rawGround, colLayer1Base: root.layer(0.95), colLayer2Base: root.layer(0.91),
        colLayer3Base: root.layer(0.87), colLayer4Base: root.layer(0.83),
        colOnLayer0: Tui.rawInk, colOnLayer1: Tui.rawInk, colOnLayer2: Tui.rawInk, colOnLayer3: Tui.rawInk, colOnLayer4: Tui.rawInk,
        colOutline: root.layer(0.58), colOutlineVariant: root.layer(0.78),
        colPrimary: Tui.rawAccent, colOnPrimary: Tui.inkOn(Tui.rawAccent),
        colPrimaryContainer: ColorUtils.mix(Tui.rawGround, Tui.rawAccent, 0.74), colOnPrimaryContainer: Tui.rawInk
    }) : null
    // The generated sixteen are already the terminals' own; a palette of one ink is written over them.
    readonly property var terminalPalette: {
        if (!root.forApps || Tui.palette === "terminal" && !Tui.edited) return null
        const night = Tui.dark || Boolean(Config.options?.appearance?.wallpaperTheming?.terminalGenerationProps?.forceDarkMode)
        const made = Tui.editedFor(Tui.palette, night)
        const step = share => ColorUtils.mix(made.ink, made.ground, share)
        const hues = Tui.palette !== "mono" ? made.hues : [0.7, 0.84, 0.93, 0.66, 0.76, 0.88].map(step)
        const bright = hues.map(hue => ColorUtils.mix(hue, made.ink, 0.5))
        const all = [made.ground].concat(hues, [step(0.88), step(0.62)], bright, [made.ink])
        const out = {}
        all.forEach((tone, i) => out["term" + i] = String(tone))
        return out
    }
    // The desktop's picture in cells (background/AnsiWallpaper.qml), and what is left of a sample of it. The shell's own
    // glyphs, when the person turned them on, are drawn from the picture and not from the cells.
    readonly property string wallpaperTexture: Tui.wallpaper === "picture" || Wallpapers.glyphs ? "" : "cells"
    readonly property string backdropTexture: root.wallpaperTexture.length > 0 ? "backdrop" : ""
    function textured(sample: var): var {
        const ink = Tui.phosphor || Tui.palette === "mono" || Tui.pictureColours === "ink"
        const share = Tui.wallpaper === "halves" ? 1 : Tui.wallpaper === "shades" ? 0.7 : 0.45
        const level = Tui.dark ? sample.level : 1 - sample.level
        const mark = ink ? ColorUtils.mix(Tui.penOf(Tui.wearing, Tui.rawAccent), Tui.rawGround, Math.min(1, level * 1.15)) : sample.color
        const colour = ColorUtils.mix(mark, Tui.rawGround, share)
        const luminance = ColorUtils.relativeLuminance(colour)
        return { level: Math.pow(luminance, 1 / 2.2), spread: sample.spread * share, color: colour, luminance: luminance }
    }

    readonly property string glyphFont: "Material Symbols Sharp"
    readonly property bool light: !Tui.dark
    readonly property bool glassy: true
    readonly property bool motionEnabled: Tui.motion > 0
    readonly property real density: 1

    readonly property color accent: Tui.accent
    readonly property color secondaryAccent: Tui.magenta
    readonly property color wallpaperLight: Tui.accent
    readonly property color text: Tui.fg
    readonly property color textStrong: Tui.fg
    readonly property color textSecondary: Tui.soft
    readonly property color textTertiary: Tui.dim
    readonly property color subtext: Tui.soft
    readonly property color surface: Tui.ground
    readonly property color bodySurface: Qt.alpha(Tui.bg, 0.97)
    readonly property color surfaceHigh: ColorUtils.mix(Tui.bg, Tui.fg, 0.93)
    readonly property color surfaceHighest: ColorUtils.mix(ColorUtils.mix(Tui.bg, Tui.fg, 0.93), Tui.fg, 0.92)
    readonly property color raised: Qt.alpha(Tui.fg, 0.1)
    readonly property color fill: Qt.alpha(Tui.fg, 0.05)
    readonly property color fillQuiet: Qt.alpha(Tui.fg, 0.04)
    readonly property color fillHover: Qt.alpha(Tui.fg, 0.1)
    readonly property color fillActive: Qt.alpha(Tui.fg, 0.14)
    readonly property color border: Tui.line
    readonly property color hairlineStrong: Qt.alpha(Tui.fg, 0.18)
    readonly property color danger: Tui.red
    readonly property color success: Tui.dark ? "#7BD88F" : "#1F8A4C"
    readonly property color inkOnAccent: Tui.inkOnAccent
    readonly property color onTint: "#FFFFFF"
    readonly property color inkOnLight: "#101217"
    readonly property color inkOnDark: "#F3F4F6"
    readonly property color onMedia: "#FFFFFF"
    readonly property color onMediaSecondary: Qt.alpha("#FFFFFF", 0.72)
    readonly property color onMediaFill: Qt.alpha("#FFFFFF", 0.18)
    readonly property color highlightOnMedia: Tui.accent
    readonly property color dangerOnMedia: "#FF7B72"
    readonly property color veilStrong: Qt.alpha(Tui.bg, 0.62)
    readonly property color scrim: Qt.alpha(Tui.bg, 0.6)
    readonly property color shadow: Qt.alpha("#000000", 0.4)
    readonly property color plateShadow: Qt.alpha("#000000", 0.28)

    readonly property var widgetPaletteNames: ["wallpaper", "mono"]
    readonly property string toastSkin: ""

    readonly property string fontMain: Tui.fontFamily
    readonly property string fontNumbers: Tui.fontFamily
    readonly property string fontTitle: Tui.fontFamily
    readonly property var fontKeys: ({ text: "ansi.look.font" })
    readonly property var fontWear: ({})
    readonly property real typeScale: 1
    readonly property int typeFootnote: (Tui.fontSize - 1) - 1
    readonly property int typeMeta: (Tui.fontSize - 1)
    readonly property int typeLabel: Tui.fontSize
    readonly property int typeTitle: (Tui.fontSize + 3)

    readonly property int radiusChip: Math.round(0 * 0.75)
    readonly property int radiusRow: 0
    readonly property int radiusTile: 0
    readonly property int radiusCard: 0
    readonly property int radiusPlate: 0
    readonly property int radiusSheet: Tui.frameRadius(Tui.frame)
    readonly property int radiusPanel: Tui.frameRadius(Tui.frame)
    readonly property int spaceSmall: Tui.cw
    readonly property real shapeScale: 0

    readonly property int revealDuration: Tui.ms(100)
    readonly property int feedbackDuration: Tui.ms(100)
    readonly property int moveDuration: Tui.ms(200)
    readonly property int morphDuration: Tui.ms(200)
    readonly property int emergeDuration: Tui.ms(200)
    readonly property int recedeDuration: Tui.ms(100)
    readonly property var moveCurve: [0.16, 1, 0.3, 1, 1, 1]
    readonly property var morphCurve: [0.16, 1, 0.3, 1, 1, 1]
    readonly property var emergeCurve: [0.05, 0.7, 0.1, 1, 1, 1]
    readonly property var recedeCurve: [0.3, 0, 0.8, 0.15, 1, 1]
    readonly property int feedbackEasing: Easing.OutCubic
    readonly property string morphName: ""

    function duration(ms: int): int { return Tui.ms(ms) }
    function pressScale(base: real): real { return base }
    function weight(base: int): int { return base }
    function concentric(outer: real, inset: real, floor: real): int { return Math.max(Math.round(floor), Math.round(outer - inset)) }
    function concentricPad(outer: real, floor: real): int { return Math.max(Math.round(floor), Math.round(outer * 0.3 + 7)) }
    function iconRadius(size: real): int { return Math.round(size * 0.26) }
    function tintFill(tint: color): color { return ColorUtils.applyAlpha(tint, 0.13) }
    function tintFillHover(tint: color): color { return ColorUtils.applyAlpha(tint, 0.2) }
    function tintBorder(tint: color): color { return ColorUtils.applyAlpha(tint, 0.7) }
    function containerOf(c: color): color { return ColorUtils.mix(Tui.bg, c, Tui.dark ? 0.72 : 0.8) }
    function onTintFor(tint: color): color {
        return ColorUtils.contrastRatio("#FFFFFF", tint) >= ColorUtils.contrastRatio("#101217", tint) ? "#FFFFFF" : "#101217"
    }
    function onContainerOf(c: color): color { return onTintFor(containerOf(c)) }
    function identityOf(c: color): color { return c }
    function deepAccent(seed, fallback): color {
        const c = Qt.color(seed)
        return c.valid ? c : (fallback ?? "#101217")
    }
    function markOn(seed: color, sample: var, darkText: bool, contrast: real): color {
        return sample ? Lume.mark(seed, sample.level, sample.spread, darkText, contrast) : seed
    }
    function legibleVeil(material: string, level: real, spread: real, strength: real): real {
        return material === "clear" ? 0 : Lume.veil(level, spread, 1, Tui.bg, Tui.fg, 4.5, 0.3 * strength, 0.86)
    }
    function widgetPalette(name: string, vibrance: real): var {
        return name === "mono" ? [Tui.fg, Tui.soft, Tui.dim] : [Tui.accent, Tui.accent, Tui.magenta]
    }
}
