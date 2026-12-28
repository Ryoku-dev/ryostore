import QtQuick
import inir.services
import inir.modules.common.functions

QtObject {
    readonly property bool light: !Lattice.dark
    readonly property bool glassy: Lattice.blurs
    readonly property bool motionEnabled: Lattice.motion
    readonly property real density: 1
    readonly property string glyphFont: ""

    readonly property color accent: Lattice.accent
    readonly property color secondaryAccent: Lattice.accentText
    readonly property color wallpaperLight: Lattice.accentHover
    readonly property color text: Lattice.text
    readonly property color textStrong: Lattice.text
    readonly property color textSecondary: Lattice.textSecondary
    readonly property color textTertiary: Lattice.textTertiary
    readonly property color subtext: Lattice.textSecondary
    readonly property color surface: Lattice.canvas
    readonly property color bodySurface: Lattice.sheet
    readonly property color surfaceHigh: Lattice.flyout
    readonly property color surfaceHighest: Lattice.neutral(Lattice.dark ? 0.2 : 0.99, 1)
    readonly property color raised: Lattice.layerHover
    readonly property color fill: Lattice.fill
    readonly property color fillQuiet: Lattice.layerQuiet
    readonly property color fillHover: Lattice.fillHover
    readonly property color fillActive: Lattice.fillPressed
    readonly property color border: Lattice.strokeSurface
    readonly property color hairlineStrong: Lattice.strong
    readonly property color danger: Lattice.critical
    readonly property color success: Lattice.success
    readonly property color inkOnAccent: Lattice.accentInk
    readonly property color onTint: "#FFFFFF"
    readonly property color inkOnLight: "#141414"
    readonly property color inkOnDark: "#FFFFFF"
    readonly property color onMedia: "#FFFFFF"
    readonly property color onMediaSecondary: Qt.rgba(1, 1, 1, 0.74)
    readonly property color onMediaFill: Qt.rgba(1, 1, 1, 0.18)
    readonly property color highlightOnMedia: Lattice.tone(Lattice.seed, 0.74)
    readonly property color dangerOnMedia: "#FF8F8F"
    readonly property color veilStrong: Lattice.veil(Lattice.neutral(Lattice.dark ? 0.1 : 0.96, 1), 0.66)
    readonly property color scrim: Lattice.smoke
    readonly property color shadow: Lattice.shadow
    readonly property color plateShadow: Qt.rgba(0, 0, 0, Lattice.dark ? 0.32 : 0.14)

    readonly property var widgetPaletteNames: ["accent", "neutral"]
    readonly property string toastSkin: ""

    readonly property string fontMain: Lattice.font
    readonly property string fontNumbers: Lattice.font
    readonly property string fontTitle: Lattice.font
    readonly property var fontKeys: ({ text: "waffles.theming.font.family" })
    readonly property real typeScale: Lattice.scale
    readonly property int typeFootnote: Lattice.s(11)
    readonly property int typeMeta: Lattice.caption
    readonly property int typeLabel: Lattice.body
    readonly property int typeTitle: Lattice.bodyLarge

    readonly property int radiusChip: Lattice.radiusSmall
    readonly property int radiusRow: Lattice.radiusControl
    readonly property int radiusTile: Lattice.radiusCard
    readonly property int radiusCard: Lattice.radiusCard
    readonly property int radiusPlate: Lattice.radiusPanel
    readonly property int radiusSheet: Lattice.radiusPanel
    readonly property int radiusPanel: Lattice.radiusPanel
    readonly property int spaceSmall: Lattice.space3
    readonly property real shapeScale: 1

    readonly property int revealDuration: Lattice.brisk
    readonly property int feedbackDuration: Lattice.quick
    readonly property int moveDuration: Lattice.calm
    readonly property int morphDuration: Lattice.calm
    readonly property int emergeDuration: Lattice.calm
    readonly property int recedeDuration: Lattice.brisk
    readonly property var moveCurve: Lattice.glide
    readonly property var morphCurve: Lattice.glide
    readonly property var emergeCurve: Lattice.decelerate
    readonly property var recedeCurve: Lattice.accelerate
    readonly property int feedbackEasing: Easing.OutCubic
    readonly property string morphName: ""

    function duration(ms: int): int { return Lattice.ms(ms) }
    function pressScale(base: real): real { return base }
    function weight(base: int): int { return base }
    function concentric(outer: real, inset: real, floor: real): int { return Math.max(Math.round(floor), Math.round(outer - inset)) }
    function concentricPad(outer: real, floor: real): int { return Math.max(Math.round(floor), Math.round(outer * 0.5 + 4)) }
    function iconRadius(size: real): int { return Math.round(size * 0.22) }
    function tintFill(tint: color): color { return Lattice.veil(tint, Lattice.dark ? 0.16 : 0.12) }
    function tintFillHover(tint: color): color { return Lattice.veil(tint, Lattice.dark ? 0.22 : 0.17) }
    function tintBorder(tint: color): color { return Lattice.veil(tint, 0.5) }
    function containerOf(c: color): color { return ColorUtils.mix(Lattice.sheet, c, Lattice.dark ? 0.78 : 0.84) }
    function onTintFor(tint: color): color { return Lattice.on(tint) }
    function onContainerOf(c: color): color { return Lattice.on(containerOf(c)) }
    function identityOf(c: color): color { return Lattice.tone(c, Lattice.dark ? 0.72 : 0.42) }
    function deepAccent(seed, fallback): color {
        const c = Qt.color(seed)
        return c.valid ? Lattice.tone(c, Lattice.dark ? 0.72 : 0.42) : (fallback ?? Lattice.accent)
    }
    function markOn(seed: color, sample: var, darkText: bool, contrast: real): color {
        return sample ? Lume.mark(seed, sample.level, sample.spread, darkText, contrast) : seed
    }
    function legibleVeil(material: string, level: real, spread: real, strength: real): real {
        return material === "clear" ? 0 : Lume.veil(level, spread, 1, Lattice.sheet, Lattice.text, 4.5, 0.3 * strength, 0.86)
    }
    function widgetPalette(name: string, vibrance: real): var {
        return name === "neutral" ? [Lattice.text, Lattice.textSecondary, Lattice.textTertiary]
            : [Lattice.accent, Lattice.tone(Lattice.seed, Lattice.dark ? 0.62 : 0.5), Lattice.tone(Lattice.seed, Lattice.dark ? 0.82 : 0.32)]
    }
}
