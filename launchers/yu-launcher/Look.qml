import QtQuick
import Ryoku.Ui.Singletons
import "styles"
import "styles/i18n.js" as Translate

// Everything the launcher derives from the active yu-panda style: scheme
// colours, type and motion. Parts read this and never the style itself.
QtObject {
    id: root

    property var style: YuStyle.current
    // ── words: this part's catalog, in the language set in Ryoku ────────
    // Whoever makes the Look passes the catalog (lib/strings.js).
    property var catalog: ({})
    function t(text, args) { return Translate.tr(root.catalog, I18n.lang, text, args); }
    // names a key that t() is given later, so the catalog check sees it
    function mark(text) { return text; }
    readonly property bool galdr: root.style.shape === "chamfer"
    readonly property bool ink: root.style.indicator === "ink"
    readonly property bool brutal: !root.galdr && !root.ink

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
    readonly property color raised: Tokens.role("surfaceVariant", root.mix(root.surface, root.text, 0.07))
    readonly property color accent: Tokens.role(root.style.accentRole, Tokens.sun)
    readonly property color accentInk: Tokens.role("onPrimary", root.surface)
    // the accent, lifted towards the text when it is too weak for small type
    readonly property color accentText: root.contrast(root.accent, root.surface) >= 4.5
        ? root.accent : root.mix(root.accent, root.text, 0.38)
    readonly property color line: root.alpha(root.text, 0.12)
    readonly property color lineStrong: root.alpha(root.text, 0.28)
    readonly property bool light: root.luminance(root.surface) > 0.35
    readonly property color backdrop: root.light
        ? root.alpha(root.mix(root.surface, root.text, 0.35), 0.82)
        : root.alpha(Qt.darker(root.surface, 1.8), 0.78)

    readonly property color selectedFill: root.brutal ? root.accent
        : root.galdr ? root.raised : root.alpha(root.mix(root.raised, root.light ? root.surface : root.text, 0.12), 0.85)
    readonly property color selectedText: root.brutal ? root.accentInk : root.text
    readonly property color controlFill: root.ink ? root.text : root.accent
    readonly property color controlInk: root.brutal ? root.accentInk : root.surface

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
    readonly property string sans: root.pickFamily(["Noto Sans CJK JP", "Source Han Sans JP"], Tokens.jp)
    readonly property string runes: root.pickFamily(["Noto Sans Runic"], root.mono)
    readonly property int displayWeight: root.galdr ? Font.ExtraBold : root.ink ? Font.ExtraLight : Font.Normal
    readonly property int bodyWeight: root.ink ? Font.Light : Font.Normal
    readonly property int strongWeight: root.ink ? Font.Normal : Font.Medium
    // tracking of the small meta lines
    readonly property real track: root.ink ? 3 : root.galdr ? 1.5 : 1.2
    function caps(s) { return root.style.uppercaseLabels ? String(s).toUpperCase() : String(s); }
    readonly property string glyphs: String(root.style.decorGlyphs || "")

    // ── motion ──────────────────────────────────────────────────────────
    // Zero under reduced motion (Tokens.dur) and in Ryoku's game mode.
    function dur(ms) { return Calm.game ? 0 : Tokens.dur(ms); }
    // Each style's own numbers: cut is dry and fast, facet measured, settle slow.
    readonly property int enterMs: root.dur(root.ink ? 900 : root.galdr ? 420 : 360)
    readonly property int exitMs: root.dur(root.ink ? 320 : root.galdr ? 260 : 180)
    readonly property int sweepMs: root.dur(760)
    readonly property int hoverMs: root.dur(root.ink ? 240 : 100)
    // a small part changing state: a chosen row, a switch, a mark
    readonly property int moveMs: root.dur(root.ink ? 380 : root.galdr ? 200 : 110)
    readonly property int ease: root.ink ? Easing.InOutSine : root.galdr ? Easing.OutCubic : Easing.OutQuart
    // decoration that only moves is off under reduced motion
    readonly property bool lively: root.enterMs > 0
}
