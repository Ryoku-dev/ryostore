import QtQuick
import Ryoku.Ui.Singletons

// Everything the dock derives from the active yu-panda style: scaled sizes,
// scheme colours, type and motion. Parts read this and never the style itself.
//
// The style contract's numbers are sized for notification cards. At the
// reference icon size (44) the dock uses:
//   plank padding   padding x 0.25   (OB 7, Galdr 7, Shizuka 8)
//   gap per icon    gap x 0.375      (OB 6, Galdr 6, Shizuka 8)
//   radius, radiusSmall, chamferSize: x 1, capped by the plank thickness
//   tag padding     fixed 10 x 6
// All of them then scale with the icon size (k = iconSize / 44).
QtObject {
    id: root

    // Ryoku's game mode, told by the dock; Yu Settings draws without it
    property bool game: false

    // The style object (styles/<id>/Style.qml).
    required property var style
    // Icon size asked for, room along the edge, and the number of apps.
    required property real wantedSize
    required property real room
    required property int appCount
    required property string edge
    // Detached from the screen edge by a small gap, every corner shaped.
    property bool floating: false
    // Whether the music pill stands beside the plank, so both must fit the edge.
    property bool hasMedia: false
    // Whether the plank starts with the launcher button.
    property bool launcherButton: false
    // Height of the screen, which the music card must fit.
    property real tallest: 1080

    function val(name, fallback) {
        const v = root.style ? root.style[name] : undefined;
        return v === undefined || v === null ? fallback : v;
    }

    readonly property bool horizontal: root.edge === "top" || root.edge === "bottom"

    // ── shape and decoration ────────────────────────────────────────────
    readonly property bool chamfered: root.val("shape", "rect") === "chamfer"
    readonly property bool diagonal: root.val("chamferCorners", "all") === "diagonal"
    readonly property string motion: String(root.val("motionKind", "cut"))
    readonly property bool cut: root.motion === "cut"
    readonly property bool facet: root.motion === "facet"
    readonly property bool settle: root.motion === "settle"
    readonly property bool ink: root.val("indicator", "bar") === "ink"
    readonly property string decor: " " + String(root.val("decor", "")) + " "
    function has(token) { return root.decor.indexOf(" " + token + " ") >= 0; }
    readonly property string glyphs: String(root.val("decorGlyphs", ""))

    // ── sizes at the reference icon size ────────────────────────────────
    readonly property real basePad: Math.max(3, root.val("padding", 28) * 0.25)
    // Straight and chamfered planks: a gap of about a quarter of the icon, so
    // the apps read apart. The ink plank keeps its tighter, softer rhythm.
    readonly property real baseGap: Math.max(2, root.val("gap", 16) * (root.ink ? 0.375 : 0.75))
    readonly property real baseChamfer: root.chamfered ? root.val("chamferSize", 0) : 0
    // Plank ends: room for the decorations before the first and after the last
    // app. With the end decorations off, only the padding (and a chamfer) stays.
    property bool sideDecor: true
    readonly property real bareEnd: root.baseChamfer + Math.max(12, root.basePad * 2)
    readonly property real baseLead: !root.sideDecor ? root.bareEnd
        : root.has("runes") ? root.baseChamfer + 50
        : root.has("halftone") ? 40
        : root.has("ink") ? 32 : root.basePad * 2
    readonly property real baseTail: !root.sideDecor ? root.bareEnd
        : root.has("hanko") ? 40
        : root.has("ruler") ? root.baseChamfer + 22
        : root.has("ink") ? 42 : root.basePad * 2

    // The launcher button's slot and the break that sets it apart from the apps,
    // at the reference icon size.
    readonly property real baseButtonBreak: 8
    readonly property real baseButton: root.launcherButton ? 44 + root.baseGap + root.baseButtonBreak : 0

    // ── the music pill, a second plank beside the dock ──────────────────
    // Along the pill, at the reference icon size: lead, cover, break, words,
    // break, three buttons, tail. The words give way first, from the most to the
    // least, then the plank moves over, and only then do the icons shrink.
    readonly property real basePillGap: 14
    readonly property real basePillLead: root.has("halftone") ? 28 : root.has("runes") ? 26 : 22
    // The pill ends plainly after the buttons; only the chamfered one keeps
    // room for its ruler.
    readonly property real basePillTail: root.has("ruler") ? root.baseChamfer + 16
        : Math.max(16, root.basePad * 2)
    readonly property real basePillBreak: 12
    // a little shorter on a side edge
    readonly property real basePillTextMax: root.horizontal ? 168 : 128
    readonly property real basePillTextMin: 96
    readonly property real basePillMin: root.basePillLead + 44 + 2 * root.basePillBreak
        + root.basePillTextMin + 86 + root.basePillTail

    // The icon size, shrunk when the plank (and the pill) would not fit along
    // the edge.
    readonly property real wanted: root.wantedSize * root.val("iconScale", 1)
    readonly property real baseLength: root.baseLead + root.baseButton + root.baseTail
        + root.appCount * (44 + root.baseGap)
        + (root.hasMedia ? root.basePillGap + root.basePillMin : 0)
    readonly property real iconSize: Math.max(12, Math.min(root.wanted,
        Math.floor(44 * root.room / Math.max(1, root.baseLength))))
    readonly property real k: root.iconSize / 44
    function px(n) { return Math.round(n * root.k); }

    readonly property real pad: root.px(root.basePad)
    readonly property real gap: root.px(root.baseGap)
    // The strip between the icons and the screen edge: indicator and count marks.
    readonly property real band: Math.max(8, root.px(11))
    readonly property real depth: Math.round(root.pad + root.iconSize + root.band)
    // Space between the screen edge and the plank, and how far in it reaches.
    readonly property real edgeGap: root.floating ? Math.max(4, root.px(8)) : 0
    readonly property real extent: root.depth + root.edgeGap
    // One app's slot along the plank: the icon and its share of the gaps.
    readonly property real slot: Math.round(root.iconSize + root.gap)
    readonly property real lead: root.px(root.baseLead)
    // What the launcher button takes before the first app; 0 without it.
    readonly property real buttonSpace: root.launcherButton ? root.slot + root.px(root.baseButtonBreak) : 0
    readonly property real tail: root.px(root.baseTail)
    readonly property real pillGap: Math.max(8, root.px(root.basePillGap))
    readonly property real pillLead: root.px(root.basePillLead)
    readonly property real pillTail: root.px(root.basePillTail)
    readonly property real pillBreak: root.px(root.basePillBreak)
    readonly property real pillButton: root.px(24)
    readonly property real pillMain: root.px(30)
    readonly property real pillSpace: root.px(4)
    readonly property real pillTransport: 2 * root.pillButton + root.pillMain + 2 * root.pillSpace
    // Everything along the pill except the words.
    readonly property real pillFixed: root.pillLead + root.iconSize + 2 * root.pillBreak
        + root.pillTransport + root.pillTail
    readonly property real pillTextMax: root.px(root.basePillTextMax)
    readonly property real pillTextMin: root.px(root.basePillTextMin)

    // ── the music card ──────────────────────────────────────────────────
    // Drawn on a 288 x 448 sheet. It follows the icon size within limits, and
    // shrinks further on a screen too low to hold it.
    readonly property real cardScale: Math.max(0.5, Math.min(Math.max(0.9, Math.min(1.2, root.k)),
        (root.tallest - (root.horizontal ? root.extent : 0) - 56) / 460))
    readonly property real cardGap: Math.round(12 * root.cardScale)
    readonly property real cardWidth: Math.round(288 * root.cardScale)
    readonly property real cardHeight: Math.round(448 * root.cardScale)
    // On the card's sheet: it is far thicker than the plank, so no cap.
    readonly property real cardRadius: root.val("radius", 4)
    readonly property real radius: Math.min(root.px(root.val("radius", 4)), root.depth * 0.45)
    readonly property real radiusSmall: root.px(root.val("radiusSmall", 4))
    readonly property real chamfer: Math.min(root.px(root.baseChamfer), root.depth * 0.35)
    readonly property int shadowLevel: root.val("shadowLevel", 0)
    // How far a magnified icon grows past its resting size.
    readonly property real magnifyBy: 0.22
    readonly property real magnifyNear: 0.08

    // ── colour: role names only, resolved on the user's scheme ──────────
    readonly property color accent: Tokens.role(root.val("accentRole", "primary"), Tokens.sun)
    readonly property color surface: Tokens.role(root.val("surfaceRole", "surface"), Tokens.paper)
    readonly property color secondary: Tokens.role(root.val("secondaryRole", "secondary"), Tokens.inkDim)
    readonly property color text: Tokens.ink
    // what is drawn on a solid accent plate: the scheme's own pair for it
    readonly property color plateInk: {
        const key = String(root.val("accentRole", "primary"));
        return Tokens.role("on" + key.charAt(0).toUpperCase() + key.slice(1), root.surface);
    }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }

    // ── type ────────────────────────────────────────────────────────────
    readonly property var installed: Qt.fontFamilies()
    // First installed family of a list, "" when none is.
    function pickFamily(list) {
        for (let i = 0; i < list.length; i++)
            if (root.installed.indexOf(list[i]) >= 0)
                return list[i];
        return "";
    }
    readonly property string family: root.pickFamily([root.val("fontFamily", "")]) || Tokens.ui
    readonly property string cjkSerif: root.pickFamily(["Shippori Mincho", "Noto Serif CJK JP",
        "Noto Sans CJK JP", "Source Han Serif JP", "IPAexMincho"]) || Tokens.jp
    readonly property string cjkSans: root.pickFamily(["Noto Sans CJK JP", "Source Han Sans JP",
        "IPAexGothic", "Noto Serif CJK JP"]) || Tokens.jp
    readonly property string runeFamily: root.pickFamily(["Noto Sans Runic"])
    readonly property int fontWeight: root.val("fontWeight", 500)
    readonly property real letterSpacing: root.val("letterSpacing", 1)
    function label(s) { return root.val("uppercaseLabels", false) ? String(s).toUpperCase() : String(s); }

    // ── motion ──────────────────────────────────────────────────────────
    // Zero under reduced motion (Tokens.dur) and in Ryoku's game mode.
    function ms(base, cap) {
        return root.game ? 0 : Tokens.dur(Math.round(Math.min(cap, base * root.val("motionScale", 1))));
    }
    readonly property int appearMs: root.cut ? root.ms(280, 1200)
        : root.facet ? root.ms(420, 1200) : root.ms(520, 1200)
    readonly property int sweepMs: root.ms(520, 900)
    readonly property int slideMs: root.ms(170, 480)
    readonly property int hoverMs: root.ms(180, 520)
    readonly property int tagMs: root.ms(200, 500)
    readonly property int bloomMs: root.ms(520, 1200)
    readonly property int pillOutMs: root.cut ? root.ms(300, 800) : root.facet ? root.ms(280, 800)
        : root.ms(200, 480)
    readonly property int cardInMs: root.cut ? root.ms(480, 800) : root.facet ? root.ms(440, 800)
        : root.ms(320, 800)
    readonly property int cardOutMs: root.cut ? root.ms(300, 500) : root.facet ? root.ms(260, 500)
        : root.ms(150, 380)
    readonly property int appearCurve: root.cut ? Easing.OutExpo
        : root.facet ? Easing.InOutSine : Easing.OutCubic
}
