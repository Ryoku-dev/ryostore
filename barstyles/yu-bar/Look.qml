import QtQuick
import Ryoku.Ui.Singletons
import "styles"
import "styles/i18n.js" as I18nText
import "lib/strings.js" as Strings

// Everything the bar derives from the active yu-panda style: scheme colours,
// type, shape and motion, plus the bar's text. Parts read this and never the
// style itself.
QtObject {
    id: root

    property var style: YuStyle.current
    readonly property bool galdr: root.style.shape === "chamfer"
    readonly property bool ink: root.style.indicator === "ink"
    readonly property bool brutal: !root.galdr && !root.ink

    // ── size on the bar ─────────────────────────────────────────────────
    // Desk sets `unit` from the chosen bar height. The bar is laid out at its
    // real size, never scaled as a whole, so text stays sharp at every height.
    // Panels do not use it.
    property real unit: 1
    function px(n) { return Math.round(n * root.unit); }
    // text on the bar: never under 8 px
    function type(n) { return Math.max(Math.min(n, 8), Math.round(n * root.unit)); }
    // native text is the sharpest at 1:1, which is how the bar draws it
    readonly property int barRender: Text.NativeRendering

    // ── text ────────────────────────────────────────────────────────────
    // Ryoku's language; a test may set it.
    property string lang: I18n.lang
    readonly property var locale: Qt.locale(root.lang)
    readonly property string decimalPoint: root.locale.decimalPoint
    // "(one)" marks a singular form that English writes like the plural
    function tr(text, args) {
        return I18nText.tr(Strings.CATALOG, root.lang, text, args).replace(" (one)", "");
    }

    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }
    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }
    function luminance(c) {
        const f = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
    }
    function contrast(a, b) {
        const x = root.luminance(a), y = root.luminance(b);
        return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
    }

    // ── colour: role names only, resolved on the user's scheme ──────────
    readonly property color surface: Tokens.role(root.style.surfaceRole, Tokens.paper)
    readonly property color text: Tokens.ink
    readonly property color muted: Tokens.inkDim
    // the scheme's second ink: marks and dots of the decoration
    readonly property color second: Tokens.role("secondary", root.muted)
    readonly property color raised: Tokens.role("surfaceVariant", root.mix(root.surface, root.text, 0.07))
    readonly property color accent: Tokens.role(root.style.accentRole, Tokens.sun)
    readonly property color accentInk: Tokens.role("onPrimary", root.surface)
    // the accent, lifted towards the text when it is too weak for small type
    readonly property color accentText: root.contrast(root.accent, root.surface) >= 4.5
        ? root.accent : root.mix(root.accent, root.text, 0.38)
    // a level past what is safe, where the accent is already the level
    readonly property color hot: Tokens.role("error", root.accent)
    readonly property color line: root.alpha(root.text, 0.12)
    readonly property color lineStrong: root.alpha(root.text, 0.28)
    readonly property color faint: root.alpha(root.text, 0.2)
    readonly property bool light: root.luminance(root.surface) > 0.35
    readonly property color shade: root.alpha(Qt.darker(root.surface, root.light ? 3.2 : 4), root.light ? 0.2 : 0.55)

    readonly property color hoverFill: root.alpha(root.text, 0.08)
    // a chosen row or tile
    readonly property color selectedFill: root.brutal ? root.accent
        : root.galdr ? root.raised : root.alpha(root.mix(root.raised, root.light ? root.surface : root.text, 0.12), 0.85)
    readonly property color selectedText: root.brutal ? root.accentInk : root.text
    readonly property color selectedLine: root.brutal ? "transparent" : root.galdr ? root.accent : root.text
    // filled controls: buttons, switches, the play button
    readonly property color controlFill: root.ink ? root.text : root.accent
    readonly property color controlInk: root.brutal ? root.accentInk : root.surface
    // the small live marks of the bar: bars under numbers, badges
    readonly property color mark: root.ink ? root.text : root.accent

    // ── type ────────────────────────────────────────────────────────────
    readonly property var installed: Qt.fontFamilies()
    function pickFamily(list, fallback) {
        for (let i = 0; i < list.length; i++)
            if (root.installed.indexOf(list[i]) >= 0)
                return list[i];
        return fallback;
    }
    readonly property string family: root.pickFamily([root.style.fontFamily], Tokens.ui)
    readonly property string display: root.pickFamily([root.style.displayFamily, root.style.fontFamily], Tokens.ui)
    readonly property string mono: root.pickFamily([root.style.monoFamily, "JetBrains Mono"], Tokens.ui)
    readonly property string serif: root.pickFamily(["Shippori Mincho", "Noto Serif CJK JP",
        "Noto Sans CJK JP", "Source Han Serif JP"], Tokens.jp)
    readonly property string runes: root.pickFamily(["Noto Sans Runic"], root.mono)
    readonly property int displayWeight: root.galdr ? Font.Bold : root.ink ? Font.ExtraLight : Font.Normal
    readonly property int bodyWeight: root.ink ? Font.Light : Font.Normal
    readonly property int strongWeight: root.ink ? Font.Normal : Font.Medium
    // tracking of the small meta lines
    readonly property real track: root.ink ? 2.4 : root.galdr ? 1.2 : 1
    function caps(s) { return root.style.uppercaseLabels ? String(s).toUpperCase() : String(s); }
    readonly property string glyphs: String(root.style.decorGlyphs || "")

    // ── shape ───────────────────────────────────────────────────────────
    // corner radius of a control and of a panel
    readonly property real radius: root.ink ? 12 : root.galdr ? 0 : 4
    readonly property real panelRadius: root.ink ? 20 : root.galdr ? 0 : 4
    readonly property real chamfer: root.galdr ? 8 : 0

    // ── motion ──────────────────────────────────────────────────────────
    // Zero under reduced motion (Tokens.dur) and in Ryoku's game mode.
    function dur(ms) { return Calm.game ? 0 : Tokens.dur(ms); }
    readonly property int enterMs: root.dur(root.ink ? 420 : root.galdr ? 240 : 140)
    readonly property int hoverMs: root.dur(root.ink ? 240 : 100)
    // leaving is quicker than arriving
    readonly property int exitMs: root.dur(root.ink ? 320 : root.galdr ? 190 : 120)
    // a small part changing state: a switch, a mark, a chosen row. Brutalismo
    // cuts short and hard, Galdr glides, Shizuka settles slowly.
    readonly property int moveMs: root.dur(root.ink ? 380 : root.galdr ? 200 : 110)
    readonly property int ease: root.ink ? Easing.InOutSine : root.galdr ? Easing.OutCubic : Easing.OutQuart
    // a colour or a plate fading in; Brutalismo does not fade, it cuts
    readonly property int fadeMs: root.brutal ? 0 : root.dur(root.ink ? 280 : 150)
    // a pressed fill, a little deeper than the hover
    readonly property color pressFill: root.alpha(root.text, 0.14)
    // decoration that only moves (glints, pops, blooms) is off under reduced motion
    readonly property bool lively: root.enterMs > 0
}
