pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "Palette.js" as Palette

// Design tokens. Every size, color and duration in the shell comes from here,
// so the whole look can be tuned in one place (and from the settings window).
Singleton {
    id: root

    // ── The wallpaper's colours. With the accent "from wallpaper" every role
    // below leans towards the wallpaper's own palette (WallAccent.roles, the
    // Material roles Ryoku or matugen give), by paletteFollow: 0 keeps the
    // game's ink, 100 takes the wallpaper's. Surfaces, text, icons, labels,
    // rims and lines follow, not only the accent.
    readonly property real follow: root.colours === "wallpaper" ? Math.max(0, Math.min(1, (Settings.o.paletteFollow ?? 70) / 100)) : 0
    // The Ryoku edition's ink (Editions.qml): bone on black, as on ryoku.dev.
    // A program that shows one edition whatever is chosen names it (lock/Ryoku.qml).
    property string only: ""
    readonly property string edition: root.only !== "" ? root.only : Settings.o.edition
    readonly property bool ryoku: root.edition === "ryoku"
    // ── Where the colours come from (Settings → Appearance → Colour):
    // "theme" the edition's own with one accent, "mine" the three picked for
    // this edition, "wallpaper" the wallpaper's. Older settings said it with
    // the accent.
    readonly property string colourMode: Settings.o.colorMode !== "theme" ? Settings.o.colorMode : Settings.o.accent === "wallpaper" ? "wallpaper" : "theme"
    readonly property string colours: root.colourMode === "wallpaper" && !WallAccent.ready && !WallAccent.picks?.main ? "theme" : root.colourMode
    // What an edition is painted in when nothing is changed.
    readonly property var usual: ({
            sparkfrost: {
                main: Qt.darker("#9be7eb", 1),
                metal: Qt.darker("#d7c396", 1),
                plate: Qt.darker("#182028", 1)
            },
            ryoku: {
                main: Qt.darker("#e2342a", 1),
                metal: Qt.darker("#bdb09d", 1),
                plate: Qt.darker("#12110f", 1)
            }
        })
    function hex(text, other) {
        return /^#[0-9a-fA-F]{6}$/.test(String(text ?? "")) ? Qt.darker(text, 1) : other;
    }
    // A list scrolls with the wheel, the pad or a finger. Dragged with the
    // mouse as well, it took every click with a small slip of the hand for
    // itself. (Qt 6.9; before it, as it was.)
    function still(list) {
        if (list.acceptedButtons !== undefined)
            list.acceptedButtons = Qt.NoButton;
    }
    // The main colours of an edition in a mode. `raw` and `shift` are for the
    // effects with hues of their own (shaders/shift.glsl): they are given the
    // accent they were painted for, and turned as a whole.
    function dress(edition, mode) {
        const rk = edition === "ryoku", u = root.usual[rk ? "ryoku" : "sparkfrost"], o = Settings.o;
        let main = u.main, metal = u.metal, plate = u.plate;
        if (mode === "mine") {
            main = root.hex(rk ? o.myRyoku : o.myIce, main);
            metal = root.hex(rk ? o.myRyokuMetal : o.myIceMetal, metal);
            plate = root.hex(rk ? o.myRyokuPlate : o.myIcePlate, plate);
        } else if (mode === "wallpaper") {
            // By itself, but for what was taken from the picture by hand.
            const r = WallAccent.roles, by = WallAccent.picks ?? {};
            main = root.hex(by.main, WallAccent.ready ? Palette.vivid(Qt.darker(WallAccent.color, 1), u.main) : main);
            metal = root.hex(by.metal, root.hex(r?.tertiary, metal));
            plate = root.hex(by.plate, root.hex(r?.surfaceContainer, plate));
        }
        const same = Qt.colorEqual(main, u.main);
        if (!same)
            main = Palette.legible(main, Qt.darker("#12151a", 1), 4);
        return {
            main: main,
            metal: metal,
            plate: plate,
            raw: u.main,
            shift: same ? Qt.vector4d(1, 0, 0, 0) : Palette.turn(u.main, main, rk ? 1 : 0)
        };
    }
    readonly property var worn: root.dress(root.edition, root.colours)
    readonly property color rawAccent: root.colours === "theme" ? root.accentLit : root.worn.raw
    readonly property vector4d shift: root.worn.shift

    // ── Light or dark (Settings → Appearance). By day the editions trade ink
    // for ground: SparkFrost is snow under a clear morning, Ryoku ink on paper.
    // The lock screen stays a night sky, by day too.
    property bool night: false
    readonly property bool light: !root.night && (Settings.o.lightMode === "light" || Settings.o.lightMode === "custom" && Settings.o.lookDay || Settings.o.lightMode === "auto" && WallAccent.bright)
    readonly property var day: root.ryoku ? ({
            surfaceContainerLowest: "#E2D9CA",
            surface: "#F3ECE0",
            surfaceContainerLow: "#ECE4D6",
            surfaceContainer: "#F5EFE4",
            surfaceContainerHigh: "#FBF7EF",
            surfaceContainerHighest: "#DCD1C0",
            secondaryContainer: "#FFFBF3",
            onSurface: "#1B1714",
            onSurfaceVariant: "#463E36",
            outline: "#6C6257",
            outlineVariant: "#C3B6A3",
            tertiary: "#765A34",
            tertiaryFixed: "#86632C",
            secondary: "#5A5046",
            onPrimaryContainer: "#120E0B"
        }) : ({
            surfaceContainerLowest: "#DCE6EC",
            surface: "#EFF4F7",
            surfaceContainerLow: "#E8EFF3",
            surfaceContainer: "#F2F7F9",
            surfaceContainerHigh: "#FBFDFE",
            surfaceContainerHighest: "#D5E1E8",
            secondaryContainer: "#FFFFFF",
            onSurface: "#13202A",
            onSurfaceVariant: "#3A4D5B",
            outline: "#5B6E7D",
            outlineVariant: "#B4C4CF",
            tertiary: "#80621B",
            tertiaryFixed: "#8F6C10",
            secondary: "#535C48",
            onPrimaryContainer: "#0A1720"
        })
    // A role's light colour, in the hue the dark one was turned to.
    function byDay(night, own, role) {
        const c = Qt.darker(root.day[role], 1), a = Qt.darker(own, 1).a;
        if (Qt.colorEqual(night, own) || night.hslHue < 0)
            return Qt.rgba(c.r, c.g, c.b, a);
        return Qt.hsla(night.hslHue, Math.max(c.hslSaturation, Math.min(0.5, night.hslSaturation * 0.7)), c.hslLightness, a);
    }
    function tone(ice, role, bone) {
        const out = root.plain(ice, role, bone), mode = root.night ? "" : Settings.o.lightMode;
        if (mode === "custom")
            return root.tuned(Qt.darker(out, 1), role);
        return mode === "auto" && root.colours === "theme" && root.partOf(role) === "plate" ? root.steeped(Qt.darker(out, 1)) : out;
    }
    function plain(ice, role, bone) {
        const c = root.dark(ice, role, bone);
        return root.light ? root.byDay(Qt.darker(c, 1), Qt.darker(root.ryoku && bone !== undefined ? bone : ice, 1), role) : c;
    }
    // The same step for the painted scenes, whose ground is their own.
    readonly property vector4d wash: {
        const was = Qt.darker(root.plain("#101820", "surfaceContainerLow", "#0a0a09"), 1), is = Qt.darker(root.card, 1);
        return Qt.vector4d(is.r - was.r, is.g - was.g, is.b - was.b, 0);
    }
    // "auto" with the edition's own colours: the ground alone takes a breath
    // of the wallpaper's hue.
    function steeped(c) {
        const w = WallAccent.ready ? Qt.darker(WallAccent.color, 1) : null;
        if (!w || w.hslHue < 0)
            return c;
        return Qt.tint(c, Qt.hsla(w.hslHue, Math.min(0.6, w.hslSaturation), c.hslLightness, 0.35));
    }
    // "custom": lighter or darker, warmer or colder, softer or stronger, by
    // the three sliders. Text is then pushed until it can be read on whatever
    // came out, so no choice of theirs can hide it.
    function tuned(c, role) {
        const part = root.partOf(role);
        if (part === "plate")
            return Palette.ground(c, root.light, Settings.o.lookBright / 100, Settings.o.lookWarm / 100);
        const out = Palette.strength(c, root.light, Settings.o.lookContrast / 100 * (role === "outlineVariant" ? 0.4 : 1));
        if (role === "outlineVariant" || c.a < 1)
            return out;
        // The plate nearest to the text in light: what holds there holds on
        // all of them.
        const on = Qt.darker(root.lift, 1);
        const least = role === "onSurface" || role === "onPrimaryContainer" ? 7 : role === "outline" ? 4 : 5;
        return root.light ? Palette.inked(out, on, least) : Palette.legible(out, on, least);
    }
    function dark(ice, role, bone) {
        const base = root.ryoku && bone !== undefined ? bone : ice;
        if (root.colours === "mine" || root.colours === "wallpaper" && WallAccent.picks?.[root.partOf(role)])
            return root.mine(Qt.darker(base, 1), role);
        const hex = String(WallAccent.roles?.[role] ?? "");
        if (root.follow <= 0 || !/^#[0-9a-fA-F]{6}$/.test(hex))
            return base;
        const b = Qt.darker(base, 1.0), t = root.follow;
        let w = Qt.darker(hex, 1.0);
        // A desktop set to light gives light roles: only their hue is ours.
        if (WallAccent.day)
            w = Qt.hsla(Math.max(0, w.hslHue), w.hslHue < 0 ? 0 : w.hslSaturation, b.hslLightness, 1);
        return Qt.rgba(b.r + (w.r - b.r) * t, b.g + (w.g - b.g) * t, b.b + (w.b - b.b) * t, b.a);
    }

    // A fixed colour of the shell's, as cool or as golden, in the colours worn.
    function asMain(c) {
        return Palette.lean(Qt.darker(c, 1), root.worn.main, root.worn.raw);
    }
    function asMetal(c) {
        return Palette.lean(Qt.darker(c, 1), root.worn.metal, root.usual[root.ryoku ? "ryoku" : "sparkfrost"].metal);
    }
    // Which of the three colours a role goes with; text keeps its own.
    function partOf(role) {
        if (role === "onSurface")
            return "";
        if (/^surface|Container$/.test(role) && !/^on/.test(role))
            return "plate";
        // Quiet text and lines: the ice's are cool, Ryoku's are bone.
        return /^(onSurfaceVariant|outline|outlineVariant)$/.test(role) && !root.ryoku ? "main" : "metal";
    }
    // The same roles from three picked colours.
    function mine(base, role) {
        const u = root.usual[root.ryoku ? "ryoku" : "sparkfrost"], w = root.worn, part = root.partOf(role);
        return part === "" ? base : part === "plate" ? Palette.plate(base, w.plate, u.plate) : Palette.lean(base, w[part], u[part]);
    }

    // ── Ink ramp, measured from Wuthering Waves 3.x menus: cold teal-black
    // plates, ivory text, one muted gold for labels and a paler gold for what
    // is selected. Saturated colour is kept for state and the accent only.
    readonly property color deepest: root.tone("#061114", "surfaceContainerLowest", "#000000")
    readonly property color page: root.tone("#0b151b", "surface", "#050505")
    readonly property color card: root.tone("#101820", "surfaceContainerLow", "#0a0a09")
    readonly property color raised: root.tone("#182028", "surfaceContainer", "#12110f")
    readonly property color strip: root.tone("#182030", "surfaceContainerHigh", "#171513")
    readonly property color lift: root.tone("#202838", "surfaceContainerHighest", "#23201d")
    readonly property color text1: root.tone("#F8F4E7", "onSurface", "#E6DED4")
    readonly property color text2: Settings.o.highContrast ? Qt.tint(root.quiet2, root.light ? Qt.rgba(0, 0, 0, 0.5) : Qt.rgba(1, 1, 1, 0.55)) : root.quiet2
    readonly property color quiet2: root.tone("#B7C6D5", "onSurfaceVariant", "#CDC4BA")
    readonly property color text3: Settings.o.highContrast ? Qt.tint(root.quiet3, root.light ? Qt.rgba(0, 0, 0, 0.45) : Qt.rgba(1, 1, 1, 0.5)) : root.quiet3
    readonly property color quiet3: root.tone("#7E8C99", "outline", "#928A81")
    readonly property color gold: root.tone("#D7C396", "tertiary", "#BDB09D")
    readonly property color select: root.tone("#FFF8CE", "onPrimaryContainer", "#FFF6EA")
    readonly property color khaki: root.tone("#C2C6B2", "secondary", "#CDC4BA")
    readonly property color hoverEdge: root.tone("#9A8C70", "outline", "#8A8178")
    readonly property color warmGold: root.tone("#F7EBA6", "tertiaryFixed", "#E8D9BD")
    readonly property color badge: "#E83848"
    readonly property color hairline: Settings.o.highContrast ? root.hairlineStrong : root.tone("#384653", "outlineVariant", "#38342F")
    readonly property color hairlineStrong: root.tone("#5D6F75", "outline", "#6E675F")
    readonly property color highlight: root.light ? Qt.rgba(1, 1, 1, 0.7) : Qt.rgba(1, 1, 1, 0.06)
    readonly property color hover: root.light ? Qt.rgba(0.05, 0.08, 0.1, 0.06) : Qt.rgba(0.97, 0.96, 0.91, 0.06)
    readonly property color pressed: root.light ? Qt.rgba(0.05, 0.08, 0.1, 0.11) : Qt.rgba(0.97, 0.96, 0.91, 0.10)
    readonly property color well: root.tone(Qt.rgba(0.024, 0.067, 0.078, 0.55), "surfaceContainerLowest")

    // The interface's size (Scaled.qml).
    // Past one and a half only where the lowest screen has the room for it, or
    // the settings themselves would no longer fit.
    readonly property real lowest: Array.from(Quickshell.screens ?? []).reduce((h, s) => Math.min(h, s.height > 0 ? s.height : h), 100000)
    readonly property real zoomMost: root.lowest === 100000 || root.lowest < 1225 ? 1.5 : root.lowest < 1400 ? 1.75 : 2
    readonly property real zoom: Math.max(0.7, Math.min(root.zoomMost, (Settings.o.uiScale || 100) / 100))

    // Status colors carry state only, always next to an icon and a word.
    readonly property color warning: root.light ? "#9A6200" : "#fbb315"
    readonly property color critical: root.light ? "#C01F30" : "#E83848"
    readonly property color good: root.light ? "#1D7A4C" : "#4cc38a"

    // ── Accent: one cool color, used rarely (selection, the wave, one key figure).
    readonly property var accents: ({
            "ice": "#9BE7EB",
            "aurora": "#6fcfa8",
            "amethyst": "#a99beb",
            "ember": "#e8955a",
            "sun": "#e2342a"
        })
    readonly property color accent: {
        const own = Qt.darker(root.accentLit, 1), tuned = Settings.o.lightMode === "custom" && !root.night;
        if (root.light)
            return Palette.inked(own, Qt.darker(tuned ? root.lift : root.raised, 1), 3.4);
        return tuned ? Palette.legible(own, Qt.darker(root.lift, 1), 3.4) : root.accentLit;
    }
    // As it is on dark: for the effects made of light.
    readonly property color accentLit: {
        const key = root.edition === Settings.o.edition ? Settings.o.accent : "";
        if (root.colours !== "theme")
            return root.worn.main;
        if (key === "custom" && /^#[0-9a-fA-F]{6}$/.test(String(Settings.o.accentCustom ?? "")))
            return Settings.o.accentCustom;
        return root.accents[key] ?? root.accents[root.ryoku ? "sun" : "ice"];
    }
    readonly property color accentTrack: Qt.rgba(accent.r, accent.g, accent.b, 0.18)
    readonly property color textOnAccent: root.light ? "#FBF9F4" : "#0b0d14"

    // ── Glass and frost. Transparency 0 is solid, 100 is clear glass.
    readonly property real glassAlpha: Math.max(root.light ? 0.78 : 0.1, 0.96 - Settings.o.transparency / 100 * 0.86)
    readonly property color glassInk: root.tone(Qt.rgba(0.067, 0.078, 0.110, 1), "surfaceContainerLow", Qt.rgba(0.03, 0.028, 0.025, 1))
    readonly property color glass: Qt.rgba(glassInk.r, glassInk.g, glassInk.b, glassAlpha)
    readonly property color glassWindow: Qt.rgba(glassInk.r, glassInk.g, glassInk.b, Math.min(0.97, glassAlpha + 0.1))
    readonly property real grain: Settings.o.frost / 100 * 0.55
    // Ice plates: a lighter, cooler top fading into the glass, and a bright rim.
    readonly property color glassTopInk: root.tone(Qt.rgba(0.34, 0.41, 0.50, 1), "secondaryContainer", Qt.rgba(0.20, 0.188, 0.172, 1))
    readonly property color glassTop: Qt.rgba(glassTopInk.r, glassTopInk.g, glassTopInk.b, Math.min(0.92, glassAlpha * 0.95))
    readonly property color rim: root.tone(Qt.rgba(0.90, 0.96, 1.0, 0.42), "onSurfaceVariant", Qt.rgba(0.80, 0.77, 0.73, 0.42))
    readonly property color frostLine: root.tone(Qt.rgba(0.90, 0.96, 1.0, 0.16), "onSurfaceVariant", Qt.rgba(0.80, 0.77, 0.73, 0.18))
    // Panels carry text, so they stay dark enough to read over a white
    // window whatever the transparency setting (WuWa's plates are 82-85%).
    readonly property real panelAlpha: Settings.o.solidPanels ? 0.995 : 0.96 - Settings.o.transparency / 100 * 0.14
    readonly property color panelInk: root.tone(Qt.rgba(0.063, 0.094, 0.125, 1), "surfaceContainer", Qt.rgba(0.02, 0.019, 0.017, 1))
    readonly property color panel: Qt.rgba(panelInk.r, panelInk.g, panelInk.b, panelAlpha)
    // The lighter top of a panel's plate.
    readonly property color panelTopInk: root.tone(Qt.rgba(0.11, 0.15, 0.19, 1), "surfaceContainerHigh", Qt.rgba(0.075, 0.070, 0.064, 1))
    readonly property color panelTop: Qt.rgba(panelTopInk.r, panelTopInk.g, panelTopInk.b, panelAlpha)

    // ── Type. A humanist sans at medium weight, as in the game's menus; the
    // Whether a font here can draw Japanese signs; without one the small kanji
    // beside the titles would be empty boxes, so they are left out.
    readonly property bool cjk: Qt.fontFamilies().some(f => /CJK|Noto S(ans|erif) JP|Source Han|IPA|Takao|VL ?Gothic|Sawarabi|M ?PLUS|WenQuanYi|Droid Sans Fallback|Unifont|Yu Gothic|Meiryo|BIZ UD|Zen (Kaku|Maru|Old)/i.test(f))
    // CJK cut when the interface is in Japanese.
    readonly property string sans: Settings.o.font !== "" ? Settings.o.font : (root.ryoku && root.hasGeologica && I18n.lang !== "ja" ? "Geologica" : (I18n.lang === "ja" ? "Noto Sans CJK JP" : "Noto Sans"))
    // Ryoku's own face, where it is installed.
    readonly property bool hasGeologica: root.ryoku && Qt.fontFamilies().includes("Geologica")
    // These have figures of one width; a font picked in Settings may not.
    readonly property bool evenFigures: Settings.o.font === ""
    // Without Noto's fixed-width cut, another one that is here; the system's
    // own pick can be a font of icons, without a "/".
    readonly property string mono: {
        const here = Qt.fontFamilies();
        return ["Noto Sans Mono", "DejaVu Sans Mono", "Liberation Mono", "Adwaita Mono", "JetBrains Mono", "Hack", "Fira Code", "Cascadia Mono", "Source Code Pro", "Ubuntu Mono", "Noto Mono"].find(f => here.includes(f)) ?? root.sans;
    }
    readonly property int fsSmall: 12
    readonly property int fsMeta: 13
    readonly property int fsBody: 14
    readonly property int fsTitle: 15
    readonly property int fsPage: 28
    readonly property int fsHero: 56

    // ── Spacing (4 px grid) and radii (nested: inner = outer − padding).
    readonly property int s1: 4
    readonly property int s2: 8
    readonly property int s3: 12
    readonly property int s4: 16
    readonly property int s5: 20
    readonly property int s6: 24
    readonly property int s8: 32
    readonly property int rCtrl: 6
    readonly property int rBtn: 8
    readonly property int rRow: 10
    readonly property int rCard: 12
    readonly property int rPanel: 14
    readonly property int rWindow: 16

    // ── Bar geometry. Older settings files said "islands" or "strip".
    readonly property string barStyle: ({
            islands: "line",
            strip: "band",
            line: "line",
            band: "band",
            shards: "shards",
            engraved: "engraved"
        })[Settings.o.barStyle] ?? "line"
    // How long the launcher takes to go; its window waits for it.
    readonly property int launcherLeaving: Math.round((Settings.o.launcherStyle !== "simple" && Settings.o.launcherOpening !== "fade" ? 330 : 180) * Theme.k * 100 / Math.max(25, Settings.o.launcherOpenSpeed))
    readonly property int barHeight: barStyle === "band" || barStyle === "engraved" ? 50 : (barStyle === "shards" ? 52 : 54)
    readonly property int barMargin: 0
    readonly property int panelGap: 8

    // ── Motion, on the game's own tokens: 50/100/200/300/500/1000 ms, mostly
    // OutCubic, all scaled by the speed setting; 0 with animations off. The
    // tokens never go below 1 ms. No Animator types anywhere in the shell:
    // Qt's render-thread animators crash when their window hides or closes
    // under them (QQuickAnimatorProxyJob, Qt 6.12). `tools/lint.sh` checks.
    readonly property real k: Settings.o.motion ? 100 / Math.max(25, Settings.o.animSpeed) : 0
    // Whether endless effects run (the stardust, the turning rings, glints,
    // GIFs, the bar's wave): not with animations off, nor in game mode. Game
    // mode leaves k alone, so panels still open as usual and no animation
    // changes its length when a game starts or ends.
    // Endless motion is allowed: not in game mode, and not at rest (see
    // AmbientClock: away from the PC with nothing playing, or no bar visible).
    readonly property bool live: k > 0 && !ShellState.safe && !ShellState.quiet && !AmbientClock.resting
    readonly property int t50: Math.max(1, Math.round(50 * k))
    readonly property int t100: Math.max(1, Math.round(100 * k))
    readonly property int t200: Math.max(1, Math.round(200 * k))
    readonly property int t300: Math.max(1, Math.round(300 * k))
    readonly property int t500: Math.max(1, Math.round(500 * k))
    readonly property int t1000: Math.max(1, Math.round(1000 * k))
    readonly property int fast: t200
    // Going away: nobody waits for it.
    readonly property int quick: Math.max(1, Math.round(140 * k))
    readonly property int menu: t300
    readonly property int enter: t300
    readonly property int stagger: Math.round(40 * k)
    // When the row `order` steps down a panel starts to come in: the first
    // ones a step apart, the later ones ever closer, none after 240 ms.
    function entrance(order) {
        return Math.round((40 + 200 * (1 - Math.exp(-order * 26 / 200))) * k);
    }
    // Quick off the mark and soft to land (OutQuint), as a bezier.
    readonly property list<real> curve: [0.22, 1, 0.36, 1, 1, 1]

    // What the sign-in screen is made with (greeter/pack.py), as JSON.
    // By day the lock screen keeps its night colours, so then only the words.
    function look() {
        const o = Settings.o, dark = !root.light && o.lightMode !== "custom", colours = {
            raw: String(Qt.darker(root.rawAccent, 1))
        };
        for (const key of ["accent", "deepest", "gold", "select", "khaki", "text1", "text2", "text3"])
            colours[key] = String(Qt.darker(root[key], 1));
        return JSON.stringify({
            edition: dark ? root.edition : "",
            lang: I18n.lang,
            zoom: root.zoom,
            font: o.font,
            name: o.profileName,
            avatar: o.avatar,
            frame: o.avatarFrame,
            shift: [root.shift.x, root.shift.y, root.shift.z, root.shift.w],
            colours: colours
        });
    }
    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    // Severity for a reading against its limit: 0 normal, 1 warm, 2 critical.
    function severity(value, limit) {
        if (!(limit > 0))
            return 0;
        const r = value / limit;
        return r >= 0.95 ? 2 : (r >= 0.85 ? 1 : 0);
    }
    function severityColor(level) {
        return level === 2 ? root.critical : (level === 1 ? root.warning : root.accent);
    }
}
