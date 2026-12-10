pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell.Services.Notifications
import shell.services
import "../../components"
import "../../styles"

// User fork of the shipped NotificationCard (same API/behaviour), restyled and
// driven by the active yu-panda style (YuStyle.current): corner radius, border,
// hard/soft shadow, padding, gap, type (weight, letter-spacing, casing),
// countdown/indicator, outline shape (rect, chamfer polygon, ink edge) and
// entrance motion (cut, settle, bloom) all come from the style. Colours come from
// YuStyle.accent / YuStyle.surface / YuStyle.colorFor() and Theme. Shared by
// the popups and the history panel.
Rectangle {
    id: card

    required property var notif
    // The delegate outlives its model entry: every read goes through this.
    function n() { return card.notif || ({}) }
    signal actionInvoked()

    property bool compact: false
    property bool expanded: false
    property bool unifiedFrame: false

    property real us: 1

    // A still copy inside Yu Settings: it must never reach the notification
    // service, whose first use would start a second notification server.
    property bool preview: false
    // the time that still copy shows, in Yu Settings' language
    property string previewTime: "now"

    // Packed as a RyoStore design (notifications/yu-card): the shell's host owns
    // arrival and timers, so the card neither slides in nor pauses them, a
    // click on its body runs the default action, and a used action dismisses.
    property bool hosted: false
    property bool showImages: true
    function use(action) {
        if (action)
            action.invoke();
        if (card.hosted)
            Notifs.dismiss(card.notif);
        card.actionInvoked();
    }

    property bool ready: false
    Component.onCompleted: card.ready = true

    // Shape numbers only, used if the style object is missing (never colours).
    QtObject {
        id: fallbackStyle
        readonly property int radius: 16
        readonly property int radiusSmall: 12
        readonly property int borderWidth: 0
        readonly property int shadowLevel: 0
        readonly property int padding: 28
        readonly property int gap: 16
        readonly property real iconScale: 1.0
        readonly property string fontFamily: ""
        readonly property int fontWeight: 500
        readonly property real letterSpacing: 0.3
        readonly property bool uppercaseLabels: false
        readonly property real motionScale: 1.0
        readonly property string indicator: "ink"
        readonly property string shape: "rect"
        readonly property int chamferSize: 0
        readonly property string chamferCorners: "all"
        readonly property real edgeRoughness: 0
        readonly property string motionKind: "cut"
        readonly property real glow: 0
        readonly property string decor: ""
        readonly property string secondaryRole: "secondary"
        readonly property string decorGlyphs: ""
    }
    readonly property var st: YuStyle.current || fallbackStyle
    // Read a style property, with a default when the style object lacks it
    // (an older style file without the shape/motion rows).
    function sv(name, def) { const v = card.st[name]; return v === undefined || v === null ? def : v; }

    readonly property string shapeKind: String(card.sv("shape", "rect"))
    readonly property bool isChamfer: card.shapeKind === "chamfer"
    readonly property bool isInk: card.shapeKind === "ink"
    // Chamfer and ink draw their own fill and outline as a Shape.
    readonly property bool drawn: (card.isChamfer || card.isInk) && !card.unifiedFrame
    readonly property real chamferPx: card.isChamfer ? Math.max(0, Number(card.sv("chamferSize", 0))) * card.us : 0
    readonly property bool diagonalCuts: card.sv("chamferCorners", "all") === "diagonal"
    readonly property real roughness: Math.max(0, Math.min(1, Number(card.sv("edgeRoughness", 0))))
    readonly property real glowK: Math.max(0, Math.min(1, Number(card.sv("glow", 0))))
    readonly property string motionKind: String(card.sv("motionKind", "cut"))
    readonly property real motionK: Math.max(0, Number(card.sv("motionScale", 1)))

    // Style to card scale: the contract numbers are sized for docks, so the
    // card takes half of padding and gap.
    readonly property real cornerRadius: card.st.radius * card.us
    readonly property real smallRadius: card.st.radiusSmall * card.us
    readonly property real pad: card.st.padding * 0.5 * card.us
    readonly property real gap: card.st.gap * 0.5 * card.us
    readonly property real avatarSize: 42 * card.st.iconScale * card.us
    readonly property real borderW: card.st.borderWidth * card.us
    readonly property string family: card.st.fontFamily.length > 0 ? card.st.fontFamily : Theme.fontPrimary
    readonly property bool critical: card.n().urgency === NotificationUrgency.Critical
    readonly property color accent: card.critical ? Theme.error
        : (YuStyle.current ? YuStyle.accent : Theme.primary)
    readonly property color surfaceColor: YuStyle.current ? YuStyle.surface : Theme.surface
    readonly property color lineColor: card.critical ? Theme.error : YuStyle.colorFor("outline")

    // Motion: Motion.* already carries the shell speed; the style scales it.
    function ms(d) { return Math.round(d * card.st.motionScale); }
    // Labels and tags follow the style's casing.
    function lab(s) { return card.st.uppercaseLabels ? String(s).toUpperCase() : String(s); }

    readonly property var visibleActions: {
        const all = card.n().actions || [];
        const out = [];
        for (let i = 0; i < all.length; i++)
            if (all[i] && all[i].identifier !== "default" && (all[i].text || "").length > 0)
                out.push(all[i]);
        return out;
    }

    readonly property var defaultAction: {
        const all = card.n().actions || [];
        for (let i = 0; i < all.length; i++)
            if (all[i] && all[i].identifier === "default")
                return all[i];
        return null;
    }

    // Avatar sources: the notification image (a photo, album art) wins; the app
    // icon resolves by name/path, then desktop entry, then lower-cased app name.
    readonly property string imageSource: {
        const img = card.showImages ? String(card.n().image || "") : "";
        if (img.length === 0)
            return "";
        return (img.charAt(0) === "/") ? "file://" + img : img;
    }
    readonly property string iconSource: {
        const n = card.n();
        const tries = [n.appIcon || "", n.desktopEntry || "", (n.appName || "").toLowerCase()];
        for (let i = 0; i < tries.length; i++) {
            if (tries[i].length === 0)
                continue;
            const p = Icons.path(tries[i], true);
            if (p.length > 0)
                return p;
        }
        return "";
    }

    readonly property int compactLines: 2
    readonly property bool showFull: !card.compact || card.expanded
    readonly property bool bodyOverflows: bodyMeasure.lineCount > card.compactLines
    readonly property bool expandable: card.compact && (card.visibleActions.length > 0 || card.bodyOverflows)

    HoverHandler {
        id: cardHover
        onHoveredChanged: {
            if (card.preview || card.hosted || !card.countingDown || !card.notif) return;
            if (hovered)
                Notifs.pausePopup(card.notif);
            else
                Notifs.resumePopup(card.notif);
        }
    }

    Component.onDestruction: {
        if (!card.preview && !card.hosted && cardHover.hovered && card.notif)
            Notifs.resumePopup(card.notif);
    }

    property int lifespanMs: 0
    readonly property bool countingDown: card.lifespanMs > 0 && !card.unifiedFrame
    property real remaining: 1
    NumberAnimation on remaining {
        id: timerAnim
        running: card.countingDown
        paused: !card.hosted && cardHover.hovered
        loops: card.preview ? Animation.Infinite : 1
        from: 1
        to: 0
        duration: Math.max(1, card.lifespanMs)
        easing.type: Easing.Linear
    }

    radius: (card.unifiedFrame || card.drawn) ? 0 : card.cornerRadius
    border.width: (card.unifiedFrame || card.drawn) ? 0 : card.borderW
    border.color: card.lineColor
    color: (card.unifiedFrame || card.drawn) ? "transparent" : card.surfaceColor
    implicitHeight: Math.max(body.implicitHeight, card.avatarSize) + card.pad * 2
    Behavior on implicitHeight { enabled: card.ready; NumberAnimation { duration: card.ms(Motion.rowReveal); easing.type: Motion.rowRevealCurve } }

    // Shadow: level 2 is a hard offset block, level 1 a faint short offset.
    // Drawn behind the card, outside its bounds.
    Rectangle {
        z: -1
        visible: !card.unifiedFrame && !card.drawn && card.st.shadowLevel > 0
        x: card.st.shadowLevel >= 2 ? 4 * card.us : 0
        y: card.st.shadowLevel >= 2 ? 4 * card.us : 2 * card.us
        width: card.width
        height: card.height
        radius: card.radius
        color: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, card.st.shadowLevel >= 2 ? 0.45 : 0.15)
    }

    // ---- Outline geometry (chamfer polygon, ink edge) ----------------------

    // Chamfered polygon as an SVG path, inset by half the stroke so a 1px
    // outline on the same path stays inside the card bounds. "diagonal" cuts
    // top right and bottom left; "all" cuts four corners.
    function chamferPath(w, h, inset) {
        const c = card.chamferPx;
        const x0 = inset, y0 = inset, x1 = w - inset, y1 = h - inset;
        const tl = !card.diagonalCuts, br = !card.diagonalCuts;
        const f = v => v.toFixed(2);
        let d = "";
        d += tl ? "M " + f(x0) + " " + f(y0 + c) + " L " + f(x0 + c) + " " + f(y0)
                : "M " + f(x0) + " " + f(y0);
        d += " L " + f(x1 - c) + " " + f(y0) + " L " + f(x1) + " " + f(y0 + c);
        d += br ? " L " + f(x1) + " " + f(y1 - c) + " L " + f(x1 - c) + " " + f(y1)
                : " L " + f(x1) + " " + f(y1);
        d += " L " + f(x0 + c) + " " + f(y1) + " L " + f(x0) + " " + f(y1 - c) + " Z";
        return d;
    }

    // Deterministic 1D value noise, 0..1. No Math.random: the same seed and
    // position always give the same value, so a repaint never changes the edge.
    function hash01(i, seed) {
        const s = Math.sin(i * 127.1 + seed * 311.7) * 43758.5453;
        return s - Math.floor(s);
    }
    function vnoise(u, seed) {
        const a = u / 17, i = Math.floor(a), t0 = a - i, t = t0 * t0 * (3 - 2 * t0);
        const n1 = card.hash01(i, seed) * (1 - t) + card.hash01(i + 1, seed) * t;
        const b = u / 5.3, j = Math.floor(b), g0 = b - j, g = g0 * g0 * (3 - 2 * g0);
        const n2 = card.hash01(j, seed + 9) * (1 - g) + card.hash01(j + 1, seed + 9) * g;
        return n1 * 0.7 + n2 * 0.3;
    }

    // Per-card seed from the notification, stable for its whole life.
    readonly property int inkSeed: {
        const n = card.n();
        const key = String(n.id !== undefined ? n.id : "") + "|" + (n.appName || "") + "|" + (n.summary || "");
        let hsh = 7;
        for (let i = 0; i < key.length; i++)
            hsh = (hsh * 31 + key.charCodeAt(i)) % 9973;
        return hsh;
    }

    // Brush-like closed outline: a rounded-rect perimeter sampled every few px,
    // each sample pushed inward by `amp` * noise (so it never leaves the bounds).
    function inkPath(w, h, r0, amp, seed) {
        const step = 6;
        const r = Math.max(0, Math.min(r0, w / 2, h / 2));
        const pts = [];
        const seg = (x0, y0, x1, y1, nx, ny) => {
            const n = Math.max(1, Math.round(Math.hypot(x1 - x0, y1 - y0) / step));
            for (let k = 0; k < n; k++) {
                const t = k / n;
                pts.push([x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, nx, ny]);
            }
        };
        const arc = (cx, cy, a0, a1) => {
            const n = Math.max(2, Math.round(r * Math.abs(a1 - a0) / step));
            for (let k = 0; k < n; k++) {
                const a = a0 + (a1 - a0) * k / n;
                pts.push([cx + r * Math.cos(a), cy + r * Math.sin(a), -Math.cos(a), -Math.sin(a)]);
            }
        };
        seg(r, 0, w - r, 0, 0, 1);
        arc(w - r, r, -Math.PI / 2, 0);
        seg(w, r, w, h - r, -1, 0);
        arc(w - r, h - r, 0, Math.PI / 2);
        seg(w - r, h, r, h, 0, -1);
        arc(r, h - r, Math.PI / 2, Math.PI);
        seg(0, h - r, 0, r, 1, 0);
        arc(r, r, Math.PI, Math.PI * 1.5);
        let d = "";
        for (let i = 0; i < pts.length; i++) {
            const q = pts[i];
            const nz = card.vnoise(i * step, seed);
            const o = amp * nz * nz * 1.6; // squared: mostly calm, a few deep bites
            d += (i === 0 ? "M " : " L ") + (q[0] + q[2] * o).toFixed(1) + " " + (q[1] + q[3] * o).toFixed(1);
        }
        return d + " Z";
    }

    // Closed blob (the ink drop of the countdown), radius perturbed by noise.
    function blobPath(cx, cy, rad, seed) {
        let d = "";
        const n = 22;
        for (let i = 0; i < n; i++) {
            const a = i / n * Math.PI * 2;
            const rr = rad * (0.8 + 0.5 * card.vnoise(i * 9, seed));
            d += (i === 0 ? "M " : " L ") + (cx + rr * Math.cos(a)).toFixed(1) + " " + (cy + rr * Math.sin(a)).toFixed(1);
        }
        return d + " Z";
    }

    // Tapered, uneven brush trail from x0 to x0+len along y (the drained wash).
    function trailPath(x0, len, y, thick, seed) {
        if (len < 2) return "M 0 0";
        const n = Math.max(3, Math.round(len / 6));
        let top = "", bot = "";
        for (let i = 0; i <= n; i++) {
            const t = i / n;
            const taper = Math.pow(Math.sin(Math.PI * Math.min(1, t * 0.9 + 0.05)), 0.6);
            const th = thick * (0.35 + 0.65 * card.vnoise(i * 11, seed)) * taper * 0.5;
            const x = (x0 + len * t).toFixed(1);
            top += (i === 0 ? "M " : " L ") + x + " " + (y - th).toFixed(1);
            bot = " L " + x + " " + (y + th).toFixed(1) + bot;
        }
        return top + bot + " Z";
    }

    // Edge amplitude for the ink outline. inkPath bites up to 1.6 x amp, so cap
    // amp to keep the deepest bite well short of the text (pad px from the edge).
    function inkAmp(base) { return Math.min(base * card.us * card.roughness, card.pad * 0.4); }

    // Closed irregular blob (an ink wash patch), radii perturbed by noise.
    function washPath(cx, cy, rx, ry, seed) {
        let d = "";
        const n = 36;
        for (let i = 0; i < n; i++) {
            const a = i / n * Math.PI * 2;
            const k = 0.72 + 0.34 * card.vnoise(i * 7, seed);
            d += (i === 0 ? "M " : " L ") + (cx + rx * k * Math.cos(a)).toFixed(1) + " " + (cy + ry * k * Math.sin(a)).toFixed(1);
        }
        return d + " Z";
    }

    // Sumi spatter: n tiny irregular dots scattered deterministically from the
    // per-card seed, kept inside the card (margin m from the edge).
    function specklePath(w, h, n, seed, m) {
        let d = "";
        for (let i = 0; i < n; i++) {
            const x = m + card.hash01(i * 3 + 1, seed) * Math.max(1, w - 2 * m);
            const y = m + card.hash01(i * 3 + 2, seed) * Math.max(1, h - 2 * m);
            const r = (0.6 + 1.9 * Math.pow(card.hash01(i * 3 + 3, seed), 2.2)) * card.us;
            for (let k = 0; k < 7; k++) {
                const a = k / 7 * Math.PI * 2;
                const rr = r * (0.8 + 0.4 * card.hash01(i * 11 + k, seed + 5));
                d += (k === 0 ? "M " : " L ") + (x + rr * Math.cos(a)).toFixed(1) + " " + (y + rr * Math.sin(a)).toFixed(1);
            }
            d += " Z ";
        }
        return d;
    }

    readonly property real shapeInset: Math.max(1, card.borderW) / 2
    readonly property color tintedSurface: Qt.tint(card.surfaceColor, Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.07))

    // Chamfer: fill, 1px outline on the same path, and a restrained static glow
    // (accent at low alpha, three widening strokes behind the fill, no pulse).
    Shape {
        id: chamferShape
        visible: card.drawn && card.isChamfer
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.06 * card.glowK / 0.35)
            strokeWidth: 20 * card.us
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: card.isChamfer ? card.chamferPath(card.width, card.height, card.shapeInset) : "" }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.10 * card.glowK / 0.35)
            strokeWidth: 11 * card.us
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: card.isChamfer ? card.chamferPath(card.width, card.height, card.shapeInset) : "" }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.18 * card.glowK / 0.35)
            strokeWidth: 5 * card.us
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: card.isChamfer ? card.chamferPath(card.width, card.height, card.shapeInset) : "" }
        }
        // Body + outline.
        ShapePath {
            fillGradient: LinearGradient {
                x1: 0; y1: 0; x2: card.width; y2: card.height
                GradientStop { position: 0.0; color: card.tintedSurface }
                GradientStop { position: 0.55; color: card.surfaceColor }
            }
            strokeColor: card.lineColor
            strokeWidth: card.borderW > 0 ? card.borderW : -1
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: card.isChamfer ? card.chamferPath(card.width, card.height, card.shapeInset) : "" }
        }
    }

    // Ink: a wash halo under the body, the body with a brush-rough edge, and a
    // thin accent bleed line. Seeded per card, so repaints are stable.
    Shape {
        id: inkShape
        visible: card.drawn && card.isInk
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.16)
            strokeColor: "transparent"
            PathSvg { path: card.isInk ? card.inkPath(card.width, card.height, card.cornerRadius * 0.6, card.inkAmp(20), card.inkSeed + 3) : "" }
        }
        ShapePath {
            fillColor: card.surfaceColor
            strokeColor: Qt.rgba(card.lineColor.r, card.lineColor.g, card.lineColor.b, 0.55)
            strokeWidth: card.borderW > 0 ? card.borderW : -1
            PathSvg { path: card.isInk ? card.inkPath(card.width, card.height, card.cornerRadius * 0.6, card.inkAmp(14), card.inkSeed) : "" }
        }
    }

    // ---- Decoration (style `decor`): static, under the text, none when unifiedFrame
    // Tokens in the style's `decor` string: hanko, halftone, marks, ink,
    // brackets, ruler, runes.
    readonly property string decorTokens: {
        const d = card.sv("decor", "");
        return " " + (Array.isArray(d) ? d.join(" ") : String(d).replace(/,/g, " ")) + " ";
    }
    function hasDecor(t) { return !card.unifiedFrame && card.decorTokens.indexOf(" " + t + " ") >= 0; }
    readonly property color secondary: YuStyle.colorFor(String(card.sv("secondaryRole", "secondary")))
    readonly property string decorGlyphs: String(card.sv("decorGlyphs", ""))
    // CJK-capable families, first installed wins (Qt falls through the list).
    readonly property var cjkFamilies: ["Shippori Mincho", "Noto Serif CJK JP", "Noto Sans CJK JP", "IPAexMincho", "Source Han Serif JP", "Source Han Sans JP", "Meiryo"]
    readonly property var cjkSansFamilies: ["Noto Sans CJK JP", "Source Han Sans JP", "IPAexGothic", "Meiryo", "Noto Serif CJK JP"]

    // First installed family of a list, else "" (the system fallback then picks a CJK face).
    function pickFamily(list) {
        const have = Qt.fontFamilies();
        for (let i = 0; i < list.length; i++)
            if (have.indexOf(list[i]) >= 0) return list[i];
        return "";
    }
    readonly property string cjkSerif: card.pickFamily(card.cjkFamilies)
    readonly property string cjkSans: card.pickFamily(card.cjkSansFamilies)

    // Ink wash: two irregular patches of the secondary colour on the paper.
    Shape {
        visible: card.hasDecor("ink")
        anchors.fill: parent
        anchors.margins: card.borderW
        clip: true
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Qt.rgba(card.secondary.r, card.secondary.g, card.secondary.b, 0.15)
            strokeColor: "transparent"
            PathSvg { path: card.hasDecor("ink") ? card.washPath(card.width * 0.75, card.height * 0.58, card.width * 0.22, card.height * 0.34, card.inkSeed + 11) : "" }
        }
        ShapePath {
            fillColor: Qt.rgba(card.secondary.r, card.secondary.g, card.secondary.b, 0.11)
            strokeColor: "transparent"
            PathSvg { path: card.hasDecor("ink") ? card.washPath(card.width * 0.30, card.height * 0.35, card.width * 0.20, card.height * 0.28, card.inkSeed + 23) : "" }
        }
    }

    // Sumi spatter behind the text: accent and secondary specks, low alpha.
    Shape {
        visible: card.hasDecor("ink")
        anchors.fill: parent
        anchors.margins: card.borderW
        clip: true
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.30)
            strokeColor: "transparent"
            PathSvg { path: card.hasDecor("ink") ? card.specklePath(card.width, card.height, 9, card.inkSeed + 31, 8 * card.us) : "" }
        }
        ShapePath {
            fillColor: Qt.rgba(card.secondary.r, card.secondary.g, card.secondary.b, 0.38)
            strokeColor: "transparent"
            PathSvg { path: card.hasDecor("ink") ? card.specklePath(card.width, card.height, 14, card.inkSeed + 47, 8 * card.us) : "" }
        }
    }

    // Faint ghost glyphs (Shizuka: ghost kanji, 7% ink in the concept).
    Item {
        visible: card.hasDecor("ink") && card.decorGlyphs.length > 0
        anchors.fill: parent
        Text {
            text: card.decorGlyphs.charAt(0)
            anchors.right: parent.right
            anchors.rightMargin: card.pad * 0.5
            anchors.verticalCenter: parent.verticalCenter
            font.family: card.cjkSerif
            font.pixelSize: Math.min(card.height * 0.95, card.width * 0.4)
            color: Qt.rgba(card.secondary.r, card.secondary.g, card.secondary.b, 0.10)
        }
        Text {
            visible: card.decorGlyphs.length > 1
            text: card.decorGlyphs.charAt(1)
            anchors.left: parent.left
            anchors.leftMargin: card.pad * 0.6
            anchors.bottom: parent.bottom
            anchors.bottomMargin: card.pad * 0.2
            rotation: -6
            font.family: card.cjkSerif
            font.pixelSize: card.height * 0.38
            color: Qt.rgba(card.secondary.r, card.secondary.g, card.secondary.b, 0.10)
        }
    }

    // Dot matrix: equal dots on a regular grid, top right corner. Painted once.
    Canvas {
        id: halftone
        visible: card.hasDecor("halftone")
        width: 64 * card.us
        height: 40 * card.us
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: card.pad * 0.5
        anchors.topMargin: card.pad * 0.5
        renderStrategy: Canvas.Cooperative
        readonly property color ink: card.secondary
        onInkChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const step = 8 * card.us, cols = Math.floor(width / step), rows = Math.floor(height / step);
            ctx.fillStyle = Qt.rgba(ink.r, ink.g, ink.b, 0.28);
            for (let r = 0; r < rows; r++)
                for (let c = 0; c < cols; c++) {
                    ctx.beginPath();
                    ctx.arc(c * step + step / 2, r * step + step / 2, 1.2 * card.us, 0, Math.PI * 2);
                    ctx.fill();
                }
        }
    }

    // Targeting brackets: two L marks on the square corners (the ones the
    // diagonal chamfer leaves uncut: top left and bottom right).
    Repeater {
        model: card.hasDecor("brackets") ? 2 : 0
        delegate: Item {
            required property int index
            readonly property real arm: 14 * card.us
            readonly property real line: 1.5 * card.us
            readonly property real inset: 4 * card.us
            readonly property color ink: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.60)
            width: arm
            height: arm
            x: index === 0 ? inset : card.width - arm - inset
            y: index === 0 ? inset : card.height - arm - inset
            Rectangle { y: parent.index === 0 ? 0 : parent.height - height; width: parent.arm; height: parent.line; color: parent.ink }
            Rectangle { x: parent.index === 0 ? 0 : parent.width - width; width: parent.line; height: parent.arm; color: parent.ink }
        }
    }

    // Tick ruler: 14 ticks hanging from the top edge, every 4th one longer.
    Repeater {
        model: card.hasDecor("ruler") ? 14 : 0
        delegate: Rectangle {
            required property int index
            x: card.width - card.chamferPx - 12 * card.us - (13 - index) * 5 * card.us
            y: card.borderW
            width: Math.max(1, card.us)
            height: (index % 4 === 0 ? 6 : 3) * card.us
            color: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.45)
        }
    }

    // Rune tag: real Elder Futhark runes beside the bottom left chamfer.
    Text {
        visible: card.hasDecor("runes") && card.decorGlyphs.length > 0
        text: card.decorGlyphs
        x: card.chamferPx + 8 * card.us
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 4 * card.us
        font.family: card.pickFamily(["Noto Sans Runic"])
        font.pixelSize: 8 * card.us
        font.letterSpacing: 2 * card.us
        color: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.40)
    }

    // Registration marks: tiny crosses in the four corners.
    Repeater {
        model: card.hasDecor("marks") ? 4 : 0
        delegate: Item {
            required property int index
            readonly property real arm: 3 * card.us
            width: arm * 2 + 1
            height: width
            x: (index % 2 === 0) ? 5 * card.us : card.width - width - 5 * card.us
            y: (index < 2) ? 5 * card.us : card.height - height - 5 * card.us
            Rectangle { anchors.centerIn: parent; width: parent.width; height: 1; color: Qt.rgba(card.secondary.r, card.secondary.g, card.secondary.b, 0.30) }
            Rectangle { anchors.centerIn: parent; width: 1; height: parent.height; color: Qt.rgba(card.secondary.r, card.secondary.g, card.secondary.b, 0.30) }
        }
    }

    // Hanko: red seal, square, 2x2 of two alternating glyphs, rotated -3 degrees.
    Rectangle {
        id: hanko
        visible: card.hasDecor("hanko") && card.decorGlyphs.length > 0
        readonly property real side: 28 * card.us
        width: side
        height: side
        radius: 2 * card.us
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 4 * card.us
        anchors.bottomMargin: 4 * card.us
        rotation: -3
        color: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.10)
        border.width: Math.max(1, 2 * card.us)
        border.color: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.32)
        Grid {
            anchors.centerIn: parent
            columns: 2
            Repeater {
                model: 4
                delegate: Text {
                    required property int index
                    width: hanko.side * 0.4
                    height: width
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: card.decorGlyphs.charAt(((index % 2) + Math.floor(index / 2)) % 2 % Math.max(1, card.decorGlyphs.length))
                    font.family: card.cjkSans
                    font.weight: Font.Bold
                    font.pixelSize: hanko.side * 0.34
                    color: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.36)
                }
            }
        }
    }

    // ---- Entrance (motionKind) ---------------------------------------------
    // The popup list gives the card no enter transition; the card plays its own
    // from `reveal` 0 to 1. Only popups (compact) do this, never the history
    // panel, and never under reduced motion or motionScale 0.
    //   cut:    straight horizontal mask wipe + short slide, no fade, no bounce
    //   facet:  45-degree wipe in place, then one light bar crosses the card
    //   settle: blur to sharp + opacity + 14px settle, 520..1200 ms
    //   bloom:  scale/opacity bloom (available, no style uses it yet)
    property real reveal: 1
    readonly property bool isCut: card.motionKind === "cut"
    readonly property bool isFacet: card.motionKind === "facet"
    readonly property real wipeSlant: card.isFacet ? card.height : 0
    readonly property real wipeE: card.reveal * (card.width + card.wipeSlant) + 1
    property real sweep: 1
    readonly property bool reduced: Motion.reduce
    readonly property bool wantsReveal: card.compact && !card.unifiedFrame && !card.hosted && !card.reduced
        && card.motionK > 0
    readonly property bool revealing: card.reveal < 1
    // Slide direction follows the corner the popup list anchors to.
    readonly property real slideDir: card.transformOrigin === Item.TopLeft ? -1 : card.transformOrigin === Item.Top ? 0 : 1
    readonly property real revealMs: card.motionKind === "settle" ? Math.min(1200, Math.max(1, Math.round(Motion.dur(520) * card.motionK)))
        : card.motionKind === "bloom" ? Math.round(Motion.dur(380) * card.motionK)
        : card.isFacet ? Math.round(Motion.dur(420) * card.motionK)
        : Math.round(Motion.dur(380) * card.motionK)

    NumberAnimation {
        id: revealAnim
        target: card
        property: "reveal"
        from: 0
        to: 1
        duration: Math.max(1, card.revealMs)
        easing.type: card.isCut ? Easing.OutExpo : card.isFacet ? Easing.InOutSine : Easing.OutCubic
    }
    Timer {
        // Start after first layout so the wipe geometry has a size.
        id: revealStart
        interval: 1
        onTriggered: {
            revealAnim.start();
            if (card.isFacet) sweepAnim.start();
        }
    }
    SequentialAnimation {
        id: sweepAnim
        PauseAnimation { duration: Math.round(card.revealMs * 0.6) }
        NumberAnimation { target: card; property: "sweep"; from: 0; to: 1; duration: Math.max(1, Math.round(Motion.dur(520) * card.motionK)); easing.type: Easing.InOutCubic }
    }
    function playReveal() {
        if (!card.wantsReveal) {
            card.reveal = 1;
            // the light still crosses a hosted card once: it moves nothing
            if (card.hosted && card.isFacet && !card.reduced && card.motionK > 0) {
                card.sweep = 0;
                sweepAnim.start();
            }
            return;
        }
        card.reveal = 0;
        if (card.isFacet) card.sweep = 0;
        revealStart.start();
    }
    onReadyChanged: if (card.ready) card.playReveal()

    transform: [
        Translate {
            x: card.isCut ? card.slideDir * (1 - card.reveal) * 28 * card.us : 0
            y: card.motionKind === "settle" ? -(1 - card.reveal) * 14 * card.us : 0
        },
        Scale {
            origin.x: card.width / 2
            origin.y: card.height / 2
            xScale: card.motionKind === "bloom" ? 0.88 + 0.12 * card.reveal : 1
            yScale: card.motionKind === "bloom" ? 0.88 + 0.12 * card.reveal : 1
        }
    ]

    // Wipe mask: an edge sweeps across from the side the card enters, straight
    // for "cut", at 45 degrees for "facet". Only the alpha of the mask matters.
    Item {
        id: wipeMask
        anchors.fill: parent
        visible: false
        layer.enabled: card.revealing && (card.isCut || card.isFacet)
        Shape {
            anchors.fill: parent
            ShapePath {
                fillColor: "white"
                strokeColor: "transparent"
                startX: (card.slideDir >= 0) ? card.width : 0
                startY: 0
                PathLine { x: (card.slideDir >= 0) ? card.width - card.wipeE : card.wipeE; y: 0 }
                PathLine { x: (card.slideDir >= 0) ? card.width - card.wipeE + card.wipeSlant : card.wipeE - card.wipeSlant; y: card.height }
                PathLine { x: (card.slideDir >= 0) ? card.width : 0; y: card.height }
                PathLine { x: (card.slideDir >= 0) ? card.width : 0; y: 0 }
            }
        }
    }

    // Facet light bar: a 45-degree band that crosses once, kept inside the
    // chamfered corners.
    Shape {
        id: sweepBar
        z: 10
        anchors.fill: parent
        visible: card.isFacet && !card.unifiedFrame && card.sweep > 0 && card.sweep < 1
        preferredRendererType: Shape.CurveRenderer
        readonly property real band: 22 * card.us
        readonly property real head: card.sweep * (card.width + card.height + band)
        function clampTop(x) { return Math.max(0, Math.min(card.width - card.chamferPx, x)); }
        function clampBottom(x) { return Math.max(card.chamferPx, Math.min(card.width, x)); }
        ShapePath {
            fillColor: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.22)
            strokeColor: "transparent"
            startX: sweepBar.clampTop(sweepBar.head - sweepBar.band); startY: 0
            PathLine { x: sweepBar.clampTop(sweepBar.head); y: 0 }
            PathLine { x: sweepBar.clampBottom(sweepBar.head - card.height); y: card.height }
            PathLine { x: sweepBar.clampBottom(sweepBar.head - card.height - sweepBar.band); y: card.height }
            PathLine { x: sweepBar.clampTop(sweepBar.head - sweepBar.band); y: 0 }
        }
    }

    layer.enabled: card.revealing && !card.unifiedFrame
    layer.effect: MultiEffect {
        maskEnabled: card.isCut || card.isFacet
        maskSource: wipeMask
        blurEnabled: card.motionKind === "settle"
        blurMax: 40
        blur: 1 - card.reveal
        autoPaddingEnabled: false
        opacity: (card.isCut || card.isFacet) ? 1 : Math.min(1, card.reveal * 1.4)
    }

    // under everything else, so the buttons keep their own clicks
    MouseArea {
        objectName: "cardBody"
        anchors.fill: parent
        enabled: card.hosted && card.defaultAction !== null
        visible: enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: card.use(card.defaultAction)
    }

    Text {
        id: bodyMeasure
        visible: false
        width: body.width
        text: card.n().body || ""
        font.family: card.family
        font.pixelSize: Theme.fontSm * card.us
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
    }

    component HeaderButton: Rectangle {
        id: hb
        property string glyph: ""
        property color activeColor: Theme.onSurface
        property real iconRotation: 0
        signal clicked()

        width: (Theme.iconSm + Theme.paddingSm * 2) * card.us
        height: width
        radius: Math.min(width / 2, card.smallRadius)
        color: hbHov.hovered
            ? Qt.rgba(Theme.onSurface.r, Theme.onSurface.g, Theme.onSurface.b, 0.10)
            : "transparent"
        Behavior on color { ColorAnimation { duration: card.ms(Motion.rowFade) } }

        MaterialIcon {
            anchors.centerIn: parent
            text: hb.glyph
            font.pixelSize: Theme.iconSm * card.us
            color: hbHov.hovered ? hb.activeColor : Theme.onSurfaceVariant
            rotation: hb.iconRotation
            Behavior on rotation { NumberAnimation { duration: card.ms(Motion.chevronRotate); easing.type: Motion.easeType; easing.bezierCurve: Motion.easeCurve } }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: hb.clicked()
            HoverHandler { id: hbHov }
        }
    }

    // Avatar: image, else app icon on a tonal tile, else a bell glyph.
    Item {
        id: avatar
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: card.pad
        width: card.avatarSize
        height: card.avatarSize

        Rectangle {
            id: avatarMask
            anchors.fill: parent
            radius: Math.min(card.avatarSize / 2, card.smallRadius)
            visible: false
            layer.enabled: true
        }

        // a picture that does not load leaves the app's icon, not a hole
        readonly property bool pictured: picture.status === Image.Ready

        Rectangle {
            anchors.fill: parent
            radius: avatarMask.radius
            visible: !avatar.pictured
            color: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.18)
        }

        Image {
            id: picture
            anchors.fill: parent
            visible: card.imageSource !== ""
            source: card.imageSource
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: width * 2
            sourceSize.height: height * 2
            layer.enabled: visible
            layer.smooth: true
            layer.effect: MultiEffect { maskEnabled: true; maskSource: avatarMask }
        }

        Image {
            id: appIconImg
            anchors.centerIn: parent
            width: parent.width * 0.62
            height: width
            visible: !avatar.pictured && card.iconSource !== "" && status === Image.Ready
            source: avatar.pictured ? "" : card.iconSource
            sourceSize.width: width * 2
            sourceSize.height: height * 2
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            smooth: true
        }

        MaterialIcon {
            anchors.centerIn: parent
            visible: !avatar.pictured && !appIconImg.visible
            text: card.critical ? "priority_high" : "notifications"
            fill: 1
            font.pixelSize: parent.width * 0.5
            color: card.accent
        }

        // App badge over a notification image.
        Rectangle {
            visible: avatar.pictured && card.iconSource !== ""
            width: parent.width * 0.44
            height: width
            radius: Math.min(width / 2, card.smallRadius)
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: -width * 0.2
            anchors.bottomMargin: -width * 0.2
            color: Theme.surfaceContainerHigh
            border.width: Math.max(1, card.us)
            border.color: card.surfaceColor

            Image {
                anchors.centerIn: parent
                width: parent.width * 0.7
                height: width
                source: parent.visible ? card.iconSource : ""
                sourceSize.width: width * 2
                sourceSize.height: height * 2
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }
        }
    }

    Column {
        id: body
        anchors.left: avatar.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: card.pad
        anchors.rightMargin: card.pad
        anchors.topMargin: card.pad - Theme.paddingSm * card.us / 2
        spacing: card.gap * 0.75

        Item {
            width: parent.width
            height: Math.max(appName.implicitHeight, timeLabel.implicitHeight, btnRow.height)

            Text {
                id: appName
                anchors.left: parent.left
                anchors.right: timeLabel.left
                anchors.rightMargin: Theme.paddingSm * card.us
                anchors.verticalCenter: parent.verticalCenter
                text: card.lab(card.n().appName || "")
                color: card.accent
                font.family: card.family
                font.pixelSize: Theme.fontSm * card.us
                font.weight: Math.min(900, card.st.fontWeight + 100)
                font.letterSpacing: card.st.letterSpacing * card.us
                elide: Text.ElideRight
            }

            Text {
                id: timeLabel
                anchors.right: btnRow.left
                anchors.rightMargin: Theme.paddingSm * card.us
                anchors.verticalCenter: parent.verticalCenter
                text: card.preview ? card.previewTime : Notifs.timeLabel(card.notif)
                color: Theme.onSurfaceVariant
                opacity: 0.8
                font.family: card.family
                font.pixelSize: Theme.fontSm * card.us
                font.weight: card.st.fontWeight
            }

            Row {
                id: btnRow
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                HeaderButton {
                    glyph: "open_in_new"
                    visible: card.defaultAction !== null
                    onClicked: card.use(card.defaultAction)
                }

                HeaderButton {
                    glyph: "expand_more"
                    visible: card.expandable
                    iconRotation: card.expanded ? 180 : 0
                    onClicked: card.expanded = !card.expanded
                }

                HeaderButton {
                    glyph: "close"
                    activeColor: Theme.error
                    onClicked: if (!card.preview) Notifs.dismiss(card.notif)
                }
            }
        }

        Text {
            width: parent.width
            text: card.n().summary || ""
            color: Theme.onSurface
            font.family: card.family
            font.pixelSize: Theme.fontMd * card.us
            font.weight: Math.min(900, card.st.fontWeight + 200)
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        }

        Text {
            width: parent.width
            visible: (card.n().body || "").length > 0
            text: card.n().body || ""
            color: Theme.onSurfaceVariant
            font.family: card.family
            font.pixelSize: Theme.fontSm * card.us
            font.weight: card.st.fontWeight
            lineHeight: 1.1
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            maximumLineCount: card.showFull ? 9999 : card.compactLines
            elide: card.showFull ? Text.ElideNone : Text.ElideRight
        }

        Row {
            id: actionRow
            width: parent.width
            topPadding: Theme.paddingSm * card.us / 2
            spacing: card.gap * 0.5
            visible: card.visibleActions.length > 0 && card.showFull
            opacity: card.showFull ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: card.ms(Motion.rowFade); easing.type: Motion.easeType; easing.bezierCurve: Motion.easeCurve } }

            Repeater {
                model: card.visibleActions

                delegate: Rectangle {
                    id: actionBtn
                    required property var modelData
                    required property int index

                    readonly property int count: card.visibleActions.length
                    width: (actionRow.width - actionRow.spacing * (count - 1)) / Math.max(1, count)
                    height: actionLabel.implicitHeight + Theme.paddingSm * 2 * card.us
                    radius: Math.min(height / 2, card.smallRadius)
                    border.width: card.borderW
                    border.color: actionHov.hovered ? card.accent : card.lineColor
                    color: actionHov.hovered ? card.accent
                        : index === 0 ? Theme.secondaryContainer
                        : Qt.rgba(Theme.onSurface.r, Theme.onSurface.g, Theme.onSurface.b, 0.08)

                    Behavior on color { ColorAnimation { duration: card.ms(Motion.rowFade); easing.type: Motion.easeType; easing.bezierCurve: Motion.easeCurve } }

                    Text {
                        id: actionLabel
                        anchors.centerIn: parent
                        width: parent.width - Theme.paddingMd * 2 * card.us
                        horizontalAlignment: Text.AlignHCenter
                        text: card.lab(actionBtn.modelData.text)
                        color: actionHov.hovered ? (card.critical ? Theme.onError : Theme.onPrimary)
                            : actionBtn.index === 0 ? Theme.onSecondaryContainer : Theme.onSurface
                        font.family: card.family
                        font.pixelSize: Theme.fontSm * card.us
                        font.weight: Math.min(900, card.st.fontWeight + 100)
                        font.letterSpacing: card.st.letterSpacing * card.us
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.use(actionBtn.modelData)
                        HoverHandler { id: actionHov }
                    }
                }
            }
        }
    }

    // Countdown, by the style's indicator. "bar": a straight rule on the bottom
    // edge that drains left to right, 3px when the style casts a shadow, else
    // 2px. Any other value: the accent traces the rounded
    // border and recedes clockwise from the top.
    readonly property bool inkIndicator: card.st.indicator === "ink"
    readonly property bool barIndicator: !card.inkIndicator && (card.st.indicator === "bar" || card.isChamfer)
    readonly property real indicatorW: (card.st.shadowLevel > 0 ? 3 : 2) * card.us
    // On a chamfered card the bar stays between the bottom corner cuts.
    readonly property real barLeft: card.isChamfer ? card.chamferPx : 0
    readonly property real barRight: card.isChamfer && !card.diagonalCuts ? card.width - card.chamferPx : card.width

    Rectangle {
        id: timerBar
        visible: card.countingDown && card.barIndicator
        x: card.barLeft
        anchors.bottom: parent.bottom
        height: card.indicatorW
        width: (card.barRight - card.barLeft) * Math.max(0, Math.min(1, card.remaining))
        color: card.accent
    }

    // Ink-bloom countdown: a drop at the foot of the card that shrinks as time
    // runs out, trailing an uneven brush wash that drains with it.
    Shape {
        id: inkBloom
        anchors.fill: parent
        visible: card.countingDown && card.inkIndicator
        preferredRendererType: Shape.CurveRenderer
        readonly property real y0: card.height - card.pad * 0.55
        readonly property real x0: card.pad + 4 * card.us
        readonly property real rem: Math.max(0, Math.min(1, card.remaining))
        ShapePath {
            fillColor: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.30)
            strokeColor: "transparent"
            PathSvg { path: inkBloom.visible ? card.trailPath(inkBloom.x0, (card.width - inkBloom.x0 - card.pad) * inkBloom.rem, inkBloom.y0, 5 * card.us, card.inkSeed + 5) : "" }
        }
        ShapePath {
            fillColor: Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.85)
            strokeColor: "transparent"
            PathSvg { path: inkBloom.visible ? card.blobPath(inkBloom.x0, inkBloom.y0, (1.5 + 4.5 * Math.sqrt(inkBloom.rem)) * card.us, card.inkSeed + 1) : "" }
        }
    }

    Canvas {
        id: timerFrame
        anchors.fill: parent
        visible: card.countingDown && !card.barIndicator && !card.inkIndicator
        renderStrategy: Canvas.Cooperative
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            if (!card.countingDown || card.barIndicator || card.inkIndicator)
                return;
            const sw = card.indicatorW;
            const o = sw / 2;
            const w = width - sw;
            const h = height - sw;
            const rad = Math.max(0, Math.min(card.radius - o, w / 2, h / 2));
            const perim = 2 * (w - 2 * rad) + 2 * (h - 2 * rad) + 2 * Math.PI * rad;
            const drawn = Math.max(0, Math.min(perim, card.remaining * perim));
            ctx.beginPath();
            ctx.moveTo(o + w / 2, o);
            ctx.lineTo(o + w - rad, o);
            ctx.arcTo(o + w, o, o + w, o + rad, rad);
            ctx.lineTo(o + w, o + h - rad);
            ctx.arcTo(o + w, o + h, o + w - rad, o + h, rad);
            ctx.lineTo(o + rad, o + h);
            ctx.arcTo(o, o + h, o, o + h - rad, rad);
            ctx.lineTo(o, o + rad);
            ctx.arcTo(o, o, o + rad, o, rad);
            ctx.lineTo(o + w / 2, o);
            ctx.lineWidth = sw;
            ctx.strokeStyle = Qt.rgba(card.accent.r, card.accent.g, card.accent.b, 0.9);
            ctx.lineCap = "butt";
            ctx.setLineDash([drawn, perim + 1]);
            ctx.stroke();
        }
        Connections {
            target: card
            function onRemainingChanged() { timerFrame.requestPaint(); }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: requestPaint()
    }
}
