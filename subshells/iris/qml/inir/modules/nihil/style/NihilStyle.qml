pragma Singleton

import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.common.functions
import inir.services

// Every colour, measure and material of NiHiL, all of it driven by `nihil.look`: neutral smoked glass over the blurred
// desktop, a bright edge where the light catches it, white text, and what is active drawn as a solid pill in the accent.
Singleton {
    id: root

    readonly property var look: Config.options?.nihil?.look ?? ({})
    function opt(key: string, fallback: var): var {
        const value = root.look?.[key]
        return value === undefined || value === null ? fallback : value
    }
    function clamp(value: real, low: real, high: real): real { return Math.max(low, Math.min(high, value)) }

    // NiHiL can keep its own scheme or follow the shared system palette.
    readonly property string scheme: root.opt("scheme", "dark") === "auto"
        ? ((Appearance.m3colors?.darkmode ?? true) ? "dark" : "light")
        : root.opt("scheme", "dark") === "light" ? "light" : "dark"
    readonly property bool dark: root.scheme === "dark"

    // The accents. "white" follows the text colour (white on dark, near black on light); "wallpaper" takes the
    // representative colour of the effective wallpaper.
    readonly property var accents: ({
        white: "",
        wallpaper: "",
        custom: root.customAccent,
        blue: "#9CCBF2",
        green: "#A8D5A2",
        orange: "#FF8D72",
        yellow: "#F1C76B"
    })
    readonly property string accentName: {
        const name = String(root.opt("accent", "white"))
        return root.accents[name] !== undefined ? name : "white"
    }
    readonly property color customAccent: {
        const value = String(root.opt("customAccent", "#9CCBF2"))
        return /^#[0-9a-fA-F]{6}$/.test(value) ? value : "#9CCBF2"
    }
    readonly property bool fromWallpaper: root.accentName === "wallpaper"
    readonly property bool monochrome: root.accentName === "white"

    readonly property bool worn: Plugins.active === "nihil"
    property color wallpaperColor: Appearance.wallpaperAccent
    Behavior on wallpaperColor {
        enabled: root.worn && root.fromWallpaper
        ColorAnimation { duration: root.durationMedium; easing.type: Easing.OutCubic }
    }
    readonly property color baseColor: root.fromWallpaper ? root.wallpaperColor : root.monochrome ? root.text : root.accents[root.accentName]
    // A colour at the lightness that reads on this glass: pale on dark, deep on light.
    function tone(c: color, lightness: real): color {
        return Qt.hsla(Math.max(0, c.hslHue), Math.min(c.hslSaturation, root.dark ? 0.85 : 0.6), lightness, 1)
    }
    readonly property color accentToned: root.monochrome ? root.text
        : root.dark ? root.tone(root.baseColor, Math.max(0.7, root.baseColor.hslLightness)) : root.tone(root.baseColor, 0.36)
    // Deep or pale enough to read as words on the glass over the worst part of the picture.
    readonly property color accent: root.backdrop ? Lume.mark(root.accentToned, root.glassLevel, 0, !root.dark, 4.5) : root.accentToned
    readonly property color accentText: root.inkFor(root.accent)
    function inkFor(colour: color): color {
        return ColorUtils.contrastRatio("#0D0E11", colour) >= ColorUtils.contrastRatio("#F7F8FA", colour) ? "#0D0E11" : "#F7F8FA"
    }
    // The colour the glass edge and its glow are drawn in: white for the white accent, the accent otherwise.
    readonly property color highlight: root.monochrome ? "#FFFFFF" : root.accent
    // Words and marks over a photo under its own shade: the photo stays as it is in light and dark, so they do too.
    readonly property color pictureInk: "#FFFFFF" // literal: a token, the one ink over photos
    readonly property color pictureShade: "#0B0C0F" // literal: a token, the one shade under it
    readonly property color highlightTint: root.monochrome ? "#DCE6FF" : Qt.lighter(root.accent, 1.25)

    // The glass and what is written on it: neutral graphite and neutral paper.
    readonly property color background: root.dark ? "#0F1013" : "#F1F2F5"
    readonly property color surface: root.dark ? "#1A1B20" : "#E4E6EB"
    readonly property color text: root.dark ? "#F5F6F8" : "#121317"
    readonly property color textSecondary: Qt.alpha(root.text, root.dark ? 0.66 : 0.68)
    readonly property color textTertiary: Qt.alpha(root.text, root.dark ? 0.4 : 0.46)
    readonly property color border: Qt.alpha(root.text, 0.1)
    readonly property color fill: Qt.alpha(root.text, root.dark ? 0.06 : 0.05)
    readonly property color fillHover: Qt.alpha(root.text, root.dark ? 0.11 : 0.09)
    readonly property color fillPressed: Qt.alpha(root.text, 0.14)
    // An inset: a place pressed into the glass, darker along its top edge, lit along its bottom one.
    readonly property color inset: Qt.alpha(root.dark ? "#000000" : "#FFFFFF", root.dark ? 0.18 : 0.45)
    readonly property color insetShadow: Qt.alpha("#000000", root.dark ? 0.4 : 0.08)
    readonly property color insetHighlight: Qt.alpha("#FFFFFF", root.dark ? 0.07 : 0.6)
    readonly property color outline: root.dark ? Qt.alpha("#FFFFFF", 0.18) : Qt.alpha("#000000", 0.12)
    // A veil under a surface that takes the whole screen: the glass colour, so its words read in either mode.
    readonly property color scrim: Qt.alpha(root.background, root.dark ? 0.6 : 0.66)
    readonly property color danger: root.dangerOn(!root.dark)
    function dangerOn(light: bool): color { return light ? "#C62F2F" : "#FF7B72" }

    // Glass.
    // The four original finishes, plus wallpaper glass, liquid lenses and native blur.
    readonly property string material: String(root.opt("material", "smoke"))
    function indexFor(name: string): int {
        return ({ smoke: 0, frost: 1, fluted: 2, prism: 3, glass: 4, liquid: 5, blur: 6 })[name] ?? 0
    }
    readonly property int materialIndex: root.indexFor(root.material)
    readonly property real wallpaperFrost: root.clamp(Number(root.opt("wallpaperFrost", 0.16)), 0, 1)
    // The glass holds its words over the picture it stands on. Lume reads each screen's wallpaper: its darkest and
    // brightest parts (gamma levels), as far as the picture strays either way.
    readonly property var backdrop: {
        void Lume.revision
        let darkest = 1
        let brightest = 0
        let read = false
        for (const screen of Quickshell.screens) {
            const sample = Lume.read(screen.name, 0, 0, screen.width, screen.height)
            if (!sample) continue
            read = true
            darkest = Math.min(darkest, Math.max(0, sample.level - sample.spread))
            brightest = Math.max(brightest, Math.min(1, sample.level + sample.spread))
        }
        return read ? { darkest: darkest, brightest: brightest } : null
    }
    // The least veil, in dark, or frost, in light, that keeps the text at 7:1 over the worst part, so the secondary text
    // still reads. The chosen opacity can thicken the glass, never thin it below that.
    readonly property real legibleGlass: !root.backdrop ? 0 : root.dark
        ? Lume.veil(root.backdrop.brightest, 0, 0, root.glassBase, root.text, 7, 0, 0.95)
        : Lume.frost(root.backdrop.darkest, 0, 0, root.glassBase, root.text, 7, 0, 0.95)
    readonly property real glassOpacity: Math.max(root.clamp(Number(root.opt("glass", 0.62)), 0.05, 1), root.legibleGlass)
    // How light the glass reads over that worst part.
    readonly property real glassLevel: {
        const own = Math.pow(ColorUtils.relativeLuminance(root.glassBase), 1 / 2.2)
        const under = !root.backdrop ? own : root.dark ? root.backdrop.brightest : root.backdrop.darkest
        return under * (1 - root.glassOpacity) + own * root.glassOpacity
    }
    readonly property real glassChroma: root.clamp(Number(root.opt("tint", 0)), 0, 1)
    readonly property color glassBase: root.monochrome ? root.background
        : ColorUtils.mix(root.background, root.baseColor, 1 - root.glassChroma * (root.dark ? 0.14 : 0.20))
    readonly property color glassTint: Qt.alpha(root.glassBase, root.glassOpacity)
    readonly property real glassShadow: Appearance._gameModeDisablesEffects ? 0 : root.clamp(Number(root.opt("shadow", 1)), 0, 1)
    function panelTint(tone: string, opacity: real): color { return root.paneTint(tone, opacity, 0) }
    // A pane in a tone that carries `hue` of the accent's colour in its body (a tinted pane), never thinner than reads.
    function paneTint(tone: string, opacity: real, hue: real): color {
        const tinted = hue > 0 && !root.monochrome
        if (tone === "default" && !tinted) return Qt.alpha(root.glassBase, Math.max(opacity, root.legibleGlass))
        const light = tone === "default" ? !root.dark : tone === "light"
        const plain = tone === "default" ? root.glassBase : Qt.color(light ? "#F1F2F5" : "#0F1013")
        const body = tinted ? ColorUtils.mix(plain, root.tone(root.baseColor, light ? 0.62 : 0.4), 1 - root.clamp(hue, 0, 1)) : plain
        const ink = root.panelInk(tone)
        if (tone === "default" && !root.backdrop) return Qt.alpha(body, root.clamp(opacity, 0, 1))
        const worst = light ? (root.backdrop?.darkest ?? 0) : (root.backdrop?.brightest ?? 1)
        const min = light ? Lume.frost(worst, 0, 0, body, ink, 7, 0, 0.95)
            : Lume.veil(worst, 0, 0, body, ink, 7, 0, 0.95)
        return Qt.alpha(body, Math.max(root.clamp(opacity, 0, 1), min))
    }
    function panelInk(tone: string): color {
        return tone === "light" ? "#121317" : tone === "dark" ? "#F5F6F8" : root.text
    }
    function panelAccent(tone: string, tint: color): color {
        if (tone === "default") return root.accent
        if (root.monochrome) return root.panelInk(tone)
        const light = tone === "light"
        const seed = root.baseColor
        const colour = Qt.hsla(Math.max(0, seed.hslHue), Math.min(seed.hslSaturation, light ? 0.6 : 0.85), light ? 0.36 : Math.max(0.7, seed.hslLightness), 1)
        const own = Math.pow(ColorUtils.relativeLuminance(tint), 1 / 2.2)
        const under = light ? (root.backdrop?.darkest ?? 0) : (root.backdrop?.brightest ?? 1)
        return Lume.mark(colour, under * (1 - tint.a) + own * tint.a, 0, light, 4.5)
    }
    // Menus and lists that open over other controls: dense enough to read over anything, whatever the glass is set to.
    readonly property color menuBackground: Qt.alpha(root.glassBase, Math.max(0.95, root.glassOpacity))
    readonly property bool blur: !Appearance._gameModeDisablesEffects && Boolean(root.opt("blur", true))
    function backendFor(area: string): string {
        return root.materialBackend(area, root.materialIndex)
    }
    function materialBackend(area: string, index: int): string {
        if (!root.blur || !Appearance.effectsEnabled) return "off"
        const options = Config.options?.performance ?? ({})
        const override = options.blurAreas?.[area] ?? "inherit"
        const requested = override === "inherit" ? (options.blurBackend ?? "auto") : override
        if (requested === "off") return "off"
        // Wallpaper glass and Liquid deliberately sample the visible picture. Native blur sees real windows.
        // A desktop widget cannot ask the compositor to blur its own window.
        if (index === 4 || index === 5 || area === "widgets") return "wallpaper"
        return Appearance.blurBackendFor(area, Appearance.blurTopology.roundedRectangle, "compositor")
    }
    readonly property bool nativeBlurAvailable: root.blur && Appearance.compositorBlurActive
    // The compositor's overview draws no blur behind the shell's glass, and a thin pane read as clear there. In it a pane
    // takes `bareGlass` of body, easing in and out with the overview (`bare`).
    property real bare: NiriService.inOverview && root.blur ? 1 : 0
    Behavior on bare { NumberAnimation { duration: root.durationMedium; easing.type: Easing.OutCubic } }
    readonly property real bareGlass: 0.82
    readonly property real glassGrain: root.clamp(Number(root.opt("grain", 0.25)), 0, 1.5)
    readonly property real glassEdgeLight: root.clamp(Number(root.opt("edgeLight", 1)), 0, 1.5)
    readonly property real glassEdgeGlow: root.clamp(Number(root.opt("edgeGlow", 1)), 0, 1.5)
    readonly property real ribWidth: root.s(Number(root.opt("ribWidth", 14)))

    // Measure.
    readonly property real scale: root.clamp(Number(root.opt("scale", 1)), 0.75, 1.5)
    function s(px: real): real { return Math.round(px * root.scale) }
    readonly property real corners: root.clamp(Number(root.opt("corners", 1)), 0, 2)
    function r(px: real): real { return Math.round(px * root.corners * root.scale) }
    readonly property real radiusWindow: root.r(30)
    readonly property real radiusPanel: root.r(26)
    readonly property real radiusCard: root.r(18)
    readonly property real radiusSmall: root.r(12)
    readonly property real spacing: root.s(8)
    readonly property real screenMargin: root.s(16)

    // The bar: NiHiL's panel, a column (or a row) of glass along one edge of the screen.
    readonly property var panel: Config.options?.nihil?.panel
    // "left", "right", "top" or "bottom".
    readonly property string barEdge: {
        const at = String(root.panel?.position ?? "left")
        return ["left", "right", "top", "bottom"].includes(at) ? at : "left"
    }
    readonly property bool barVertical: root.barEdge === "left" || root.barEdge === "right"
    // "float" stands clear of the edge with round ends; "edge" runs the whole side.
    readonly property bool barFloats: String(root.panel?.style ?? "float") !== "edge"
    readonly property real barThickness: root.s(Number(root.panel?.thickness ?? 52))
    readonly property real barMargin: root.barFloats ? root.s(Number(root.panel?.margin ?? 10)) : 0
    // What the bar takes from its edge, margins included.
    readonly property real barSpace: root.barThickness + root.barMargin

    // Type: Geist for everything, set by weight and size alone.
    readonly property FontLoader sans: FontLoader { source: Qt.resolvedUrl("../assets/fonts/Geist.ttf") }
    readonly property string systemFont: String(Config.options?.appearance?.typography?.mainFont ?? "sans-serif")
    readonly property string fontFamily: String(root.opt("font", "geist")) === "system" || root.sans.status !== FontLoader.Ready
        ? root.systemFont : root.sans.name
    readonly property string titleFontFamily: String(root.opt("titleFont", "geist")) === "system" ? root.systemFont : root.sans.status === FontLoader.Ready ? root.sans.name : root.systemFont
    readonly property real textCaption: root.s(12)
    readonly property real textSmall: root.s(13)
    readonly property real textBody: root.s(14)
    readonly property real textLarge: root.s(17)
    readonly property real textTitle: root.s(22)
    readonly property real textHeadline: root.s(34)
    readonly property real textDisplay: root.s(56)
    // One line of body text, for a place that keeps room for its lines before they are written.
    readonly property FontMetrics bodyMetrics: FontMetrics { font.family: root.fontFamily; font.pixelSize: root.textBody }
    readonly property real bodyLine: Math.ceil(root.bodyMetrics.height)
    // An app's place in a grid: its icon, and under it the lines its name keeps ("hidden" keeps none, "expanded" three).
    // However small the icon, the place stays wide enough for a long word of a name on one line.
    function appCellWidth(iconSize: real): real { return Math.max(iconSize + root.s(40), root.s(100)) }
    function appCellHeight(iconSize: real, names: string): real {
        return iconSize + root.s(20) + (names === "hidden" ? 0 : names === "expanded" ? 3 : 2) * root.bodyLine
    }

    // Motion: `travel` (the amount of movement) is how far things move as they come and go, and 0 turns movement off;
    // `motion` (the animation length) multiplies every duration.
    readonly property real travel: root.clamp(Number(root.opt("motion", 1)), 0, 2)
    readonly property real motion: Appearance.animationsEnabled && root.travel > 0
        ? root.clamp(Number(Config.options?.nihil?.motion?.speed ?? 1), 0, 4) : 0
    function ms(value: real): int { return Math.round(value * root.motion) }
    readonly property int durationShort: root.ms(120)
    readonly property int durationMedium: root.ms(260)
    readonly property int durationLong: root.ms(460)
    // How panes open (NFold): "rise" grows one a little out of where it comes from as it clears, "unfold" rolls the
    // dashboard out of the bar, "fade" clears it in place, "none" shows it at once.
    readonly property string opening: ["rise", "unfold", "fade", "none"].includes(Config.options?.nihil?.motion?.open)
        ? Config.options.nihil.motion.open : "rise"
    // Short and decelerating, a quicker way out, nothing that bounces. A roll covers the whole pane, so it takes a
    // little longer on a gentler curve; a rise lands at once on a steep one.
    readonly property int durationEmerge: root.ms(root.opening === "unfold" ? 220 : 180)
    readonly property int durationRecede: root.ms(root.opening === "unfold" ? 150 : 120)
    readonly property var curveFold: root.opening === "unfold" ? [0.2, 0, 0, 1, 1, 1] : [0.16, 1, 0.3, 1, 1, 1]
}
