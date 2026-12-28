pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import inir.modules.common.functions
import inir.services
import "Palettes.js" as Palettes

// Every colour, measure and stroke of ANSi, all of it driven by `ansi.look`. Two things hold it together: a grid of
// character cells everything sits on (`cw` by `ch`), and the sixteen colours the shell already makes for the terminals,
// so the desktop and the terminals on it are one place.
Singleton {
    id: root

    readonly property bool worn: Plugins.active === "ansi"
    readonly property var look: Config.options?.ansi?.look ?? ({})
    function opt(key: string, fallback: var): var {
        const value = root.look?.[key]
        return value === undefined || value === null || value === "" ? fallback : value
    }
    function clamp(value: real, low: real, high: real): real { return Math.max(low, Math.min(high, value)) }
    function oneOf(value: var, list: var): string { return list.includes(String(value)) ? String(value) : list[0] }

    // ── Type and the grid ───────────────────────────────────────────────
    // The face asked for, or the same one under the name a font pack gives it ("JetBrainsMono Nerd Font Mono").
    readonly property string fontFamily: {
        const asked = String(root.opt("font", "JetBrains Mono"))
        const all = Qt.fontFamilies()
        if (all.includes(asked)) return asked
        const bare = name => String(name).toLowerCase().replace(/[^a-z0-9]/g, "")
        const near = all.filter(name => bare(name).startsWith(bare(asked)) && !/propo/i.test(name))
        return near.find(name => /mono$/i.test(name) && !/NL/.test(name)) ?? near[0] ?? "monospace"
    }
    readonly property int fontSize: Math.round(root.clamp(Number(root.opt("fontSize", 13)), 9, 24))
    readonly property FontMetrics metrics: FontMetrics { font.family: root.fontFamily; font.pixelSize: root.fontSize; font.hintingPreference: Font.PreferFullHinting }
    readonly property TextMetrics ruler: TextMetrics { font: root.metrics.font; renderType: TextMetrics.NativeRendering; text: "00000000000000000000" }
    readonly property real advance: root.ruler.advanceWidth / 20 || root.fontSize * 0.6
    // A whole number of pixels per cell: the letters are spaced out by what is missing, so a column is a column.
    readonly property int cw: Math.max(5, Math.round(root.advance))
    // Rounded down to what Qt can measure (a sixty-fourth), or a line that just fits would be cut short.
    readonly property real tracking: Math.floor((root.cw - root.advance) * 64 + 0.01) / 64
    readonly property int ch: Math.max(root.fontSize + 2, Math.round(root.metrics.height * root.clamp(Number(root.opt("leading", 1.1)), 0.9, 1.8)))
    readonly property int lead: Math.max(0, Math.floor((root.ch - root.metrics.height) / 2))
    function cols(width: real): int { return Math.max(0, Math.floor((width + 0.5) / root.cw)) }
    function rows(height: real): int { return Math.max(0, Math.floor((height + 0.5) / root.ch)) }
    // The nearest whole number of cells inside a size.
    function snapW(width: real): int { return root.cols(width) * root.cw }
    function snapH(height: real): int { return root.rows(height) * root.ch }
    readonly property string letterCase: root.oneOf(root.opt("letterCase", "lower"), ["lower", "upper", "asis"])
    // Labels and titles in the chosen case; what people wrote themselves is never touched.
    function say(text: var): string {
        const s = String(text ?? "")
        return root.letterCase === "lower" ? s.toLowerCase() : root.letterCase === "upper" ? s.toUpperCase() : s
    }
    function pad(text: var, width: int): string { return String(text ?? "").padEnd(width).slice(0, width) }
    function padLeft(text: var, width: int): string { return String(text ?? "").padStart(width) }

    // ── Colour ──────────────────────────────────────────────────────────
    readonly property bool dark: Appearance.m3colors?.darkmode ?? true
    // The generator's sixteen, beside the palette they were made with (terminal.json is what the apps read, and may hold
    // this family's own).
    property var terminal: ({})
    FileView {
        path: root.worn ? Directories.generatedMaterialThemePath : ""
        watchChanges: true
        printErrors: false
        onFileChanged: settle.restart()
        onLoaded: {
            try {
                const read = JSON.parse(text())
                if (read && read.term0) root.terminal = read
            } catch (e) {}
        }
        id: paletteFile
    }
    Timer { id: settle; interval: 60; onTriggered: paletteFile.reload() }

    readonly property var palettes: Palettes.names
    readonly property string palette: root.oneOf(root.opt("palette", "terminal"), root.palettes)
    readonly property bool phosphor: Palettes.lights[root.palette] !== undefined
    // A colour written by hand ("#88c0d0"), or the one in its place.
    function hand(key: string, otherwise: color): color { return root.hex(root.opt(key, ""), otherwise) }
    function term(n: int, fallback: color): color {
        const value = root.terminal["term" + n]
        return value ? Qt.color(value) : fallback
    }
    readonly property bool terminalFits: {
        if (!root.terminal.term0) return false
        return (ColorUtils.relativeLuminance(Qt.color(root.terminal.term0)) < 0.18) === root.dark
    }
    // A palette's ground, its ink and its six hues (red, green, yellow, blue, magenta, cyan), as this wallpaper makes it.
    function made(name: string): var { return root.madeFor(name, root.dark) }
    function madeFor(name: string, dark: bool): var {
        const lit = Palettes.lights[name]
        if (lit) {
            const ink = Qt.color(lit)
            const shades = dark ? [0.62, 0.7, 0.78, 0.6, 0.66, 0.74] : [0.3, 0.26, 0.24, 0.34, 0.3, 0.28]
            return {
                ground: Qt.hsla(ink.hslHue, dark ? 0.35 : 0.4, dark ? 0.045 : 0.94, 1),
                ink: dark ? ink : Qt.hsla(ink.hslHue, 0.7, 0.2, 1),
                hues: shades.map(shade => Qt.hsla(ink.hslHue, ink.hslSaturation, shade, 1)), phosphor: true
            }
        }
        const pen = Palettes.written[name]?.[dark ? "night" : "day"]?.map(c => Qt.color(c))
        if (pen) return { ground: pen[0], ink: pen[1], phosphor: false, written: true, hues: pen.slice(2).map(c => root.readable(c, pen[0], pen[1])) }
        const m3 = Appearance.m3colors
        if (name === "own") {
            // Two colours of the person's. In the other scheme they trade places.
            const a = root.hand("ground", "#10131A")
            const b = root.hand("ink", "#E6E1D6")
            const aDarker = ColorUtils.relativeLuminance(a) <= ColorUtils.relativeLuminance(b)
            const ground = aDarker === dark ? a : b
            const ink = aDarker === dark ? b : a
            return { ground: ground, ink: ink, phosphor: false, written: true, hues: Array.from({ length: 6 }, (_, i) => root.readable(root.term(i + 1, ink), ground, ink)) }
        }
        const ground = root.terminalFits ? root.term(0, m3.m3background) : m3.m3background
        const ink = root.terminalFits ? root.term(15, m3.m3onBackground) : m3.m3onBackground
        const own = [m3.m3error, "#7BD88F", "#E5C07B", m3.m3primary, m3.m3tertiary, m3.m3secondary]
        return { ground: ground, ink: ink, phosphor: false,
            hues: own.map((c, i) => name === "mono" ? ink : root.readable(root.terminalFits ? root.term(i + 1, c) : c, ground, ink)) }
    }
    function accentOf(name: string, from: var): color {
        if (from.phosphor || name === "ink") return from.ink
        if (name === "own") return root.readable(root.ownAccent, from.ground, from.ink)
        if (from.own?.[name]) return from.own[name]
        const at = root.hueNames.indexOf(name)
        const primary = Appearance.colors.colPrimary
        return root.readable(at < 0 ? primary : from.written ? from.hues[at] : root.terminalFits ? root.term(at + 1, primary) : primary, from.ground, from.ink)
    }
    // The palette with the colours the person wrote over it (`look.tones`), and what each of them would be otherwise. In the
    // other scheme a ground or an ink of theirs turns its lightness round.
    readonly property var tones: root.look?.tones ?? ({})
    readonly property bool edited: ["ground", "ink"].concat(root.hueNames).some(name => String(root.tones?.[name] ?? "").length > 0)
    readonly property var hueNames: ["red", "green", "yellow", "blue", "magenta", "cyan"]
    function editedFor(name: string, dark: bool): var {
        const from = root.madeFor(name, dark)
        const turned = (key, otherwise, low) => {
            const c = root.hex(root.tones?.[key], otherwise)
            return Qt.colorEqual(c, otherwise) || (ColorUtils.relativeLuminance(c) < 0.18) === low ? c : Qt.hsla(Math.max(0, c.hslHue), c.hslSaturation, 1 - c.hslLightness, 1)
        }
        const ground = turned("ground", from.ground, dark)
        const ink = root.readable(turned("ink", from.ink, !dark), ground, dark ? "#ffffff" : "#000000")
        const own = {}
        const hues = from.hues.map((hue, i) => {
            const asked = String(root.tones?.[root.hueNames[i]] ?? "")
            const out = root.readable(root.hex(asked, hue), ground, ink)
            if (asked.length > 0) own[root.hueNames[i]] = out
            return out
        })
        return Object.assign({}, from, { ground: ground, ink: ink, hues: hues, own: own })
    }
    readonly property var wearing: root.edited ? root.editedFor(root.palette, root.dark) : root.made(root.palette)
    function hex(value: var, otherwise: color): color { const s = String(value ?? "").trim(); return /^#?[0-9a-f]{6}$/i.test(s) ? "#" + s.replace("#", "") : otherwise }
    // A colour as an option writes it: one of the look's by its name, "#rrggbb", or nothing, which is `otherwise`.
    function tint(value: var, otherwise: color): color {
        const s = String(value ?? "").trim()
        const at = root.hueNames.indexOf(s)
        return at >= 0 ? root.hues[at] : s === "accent" ? root.accent : s === "ink" ? root.fg : s === "soft" ? root.soft : s === "dim" ? root.dim : s === "ground" ? root.bg : root.hex(s, otherwise)
    }
    function role(name: string, otherwise: color): color { return root.tint(root.tones?.[name], otherwise) }
    // What a surface wears: the look, with whatever it was given of its own (`dress`). Words keep reading on its ground.
    readonly property var plain: ({ frame: root.frame, line: root.line, title: root.titleTone, accent: root.focusLine, ground: root.ground, solid: root.bg, own: false })
    // The line of what is in use, and how thick a line is drawn: as the letters are, or so many pixels.
    readonly property color focusLine: String(root.tones?.focus ?? "").length > 0 ? root.role("focus", root.accent) : root.accent
    readonly property int stroke: root.clamp(Math.round(Number(root.opt("stroke", 0))) || Math.max(1, Math.round(root.fontSize / 13)), 1, 6)
    readonly property var surfaces: ({ "ansi-bar": "bar", "ansi-dock": "dock", "ansi-menu": "menus", "ansi-stage": "panes", "ansi-switcher": "switcher", "ansi-notices": "notices",
        "ansi-osd": "osd", "ansi-power": "power" })
    function dress(part: string): var {
        const own = part.length > 0 ? Config.options?.ansi?.dress?.[part] : null
        if (!own || !(own.frame || own.line || own.title || own.accent || own.ground || Number(own.opacity ?? -1) >= 0)) return root.plain
        let solid = root.tint(own.ground, root.bg)
        for (let i = 0; i < 12 && (ColorUtils.contrastRatio(root.fg, solid) < 7 || ColorUtils.contrastRatio(root.dim, solid) < 4.5) && !Qt.colorEqual(solid, root.bg); i++) solid = ColorUtils.mix(solid, root.bg, 0.8)
        const thin = Number(own.opacity ?? -1)
        return { own: true, frame: root.frames.includes(String(own.frame)) ? String(own.frame) : root.frame, line: root.tint(own.line, root.line),
            title: own.title ? root.readable(root.tint(own.title, root.titleTone), solid, root.fg) : root.titleTone, accent: own.accent ? root.readable(root.tint(own.accent, root.accent), solid, root.fg) : root.focusLine,
            solid: solid, ground: Qt.alpha(solid, thin >= 0 ? root.clamp(thin, root.floor, 1) : root.opacity) }
    }
    // The colour, moved towards the ink until it reads 4.5:1 on the ground.
    function readable(c: color, ground: color, ink: color): color {
        let out = c
        for (let i = 0; i < 8 && ColorUtils.contrastRatio(out, ground) < 4.5; i++) out = ColorUtils.mix(out, ink, 0.82)
        return out
    }
    readonly property color rawGround: root.wearing.ground
    readonly property color rawInk: root.wearing.ink
    readonly property color rawAccent: root.accentOf(root.accentName, root.wearing)
    component Travel: Behavior {
        enabled: root.worn && root.motion > 0
        ColorAnimation { duration: 320; easing.type: Easing.OutCubic }
    }
    property color bg: root.rawGround
    property color fg: root.rawInk
    property color red: root.wearing.hues[0]
    property color green: root.wearing.hues[1]
    property color yellow: root.wearing.hues[2]
    property color blue: root.wearing.hues[3]
    property color magenta: root.wearing.hues[4]
    property color cyan: root.wearing.hues[5]
    Travel on bg {}
    Travel on fg {}
    Travel on red {}
    Travel on green {}
    Travel on yellow {}
    Travel on blue {}
    Travel on magenta {}
    Travel on cyan {}
    readonly property var hues: [root.red, root.green, root.yellow, root.blue, root.magenta, root.cyan]
    readonly property var sixteen: [root.bg, root.red, root.green, root.yellow, root.blue, root.magenta, root.cyan, root.soft,
        root.dim, Qt.lighter(root.red, 1.15), Qt.lighter(root.green, 1.15), Qt.lighter(root.yellow, 1.15), Qt.lighter(root.blue, 1.15), Qt.lighter(root.magenta, 1.15), Qt.lighter(root.cyan, 1.15), root.fg]

    readonly property var accents: ["wallpaper", "red", "green", "yellow", "blue", "magenta", "cyan", "ink", "own"]
    // One written by hand; what does not read as a colour is the wallpaper's.
    readonly property color ownAccent: root.hand("accentOwn", Appearance.colors.colPrimary)
    readonly property string accentName: root.oneOf(root.opt("accent", "wallpaper"), root.accents)
    property color accent: root.rawAccent
    Travel on accent {}
    // A letter or a digit of any script: the engine's patterns do not know \p{L}.
    function isWord(c: string): bool { const at = c.charCodeAt(0); return /[0-9]/.test(c) || c.toLowerCase() !== c.toUpperCase() || at >= 0x590 && at < 0xd800 && !(at >= 0x2000 && at < 0x3040) }
    function inkOn(c: color): color { return ColorUtils.contrastRatio(root.rawGround, c) >= ColorUtils.contrastRatio(root.rawInk, c) ? root.rawGround : root.rawInk }
    readonly property color inkOnAccent: root.inkOn(root.accent)
    // What a picture of one ink is written in: the accent, or the palette's own ink where it brings one.
    function penOf(from: var, accent: color): color { return from.written ? from.ink : accent }
    readonly property color pen: root.wearing.written ? root.fg : root.accent

    // Words of less weight, and lines. `dim` still reads 4.5:1 on the ground once the wallpaper shows through it.
    readonly property real quiet: {
        let share = root.dark ? 0.58 : 0.62
        while (share < 0.9 && ColorUtils.contrastRatio(ColorUtils.mix(root.rawInk, root.rawGround, share), root.rawGround) < 5.6) share += 0.03
        return share
    }
    readonly property color quietInk: String(root.tones?.quiet ?? "").length > 0 ? root.hueOr("quiet", root.fg) : root.fg
    readonly property color soft: root.readable(ColorUtils.mix(root.quietInk, root.bg, Math.max(0.78, root.quiet + 0.1)), root.bg, root.fg)
    readonly property color dim: root.readable(ColorUtils.mix(root.quietInk, root.bg, root.quiet), root.bg, root.fg)
    readonly property color line: root.hueOr("line", ColorUtils.mix(root.fg, root.bg, root.dark ? 0.3 : 0.34))
    // A role that `soft` and `dim` are made from cannot be one of them.
    function hueOr(name: string, otherwise: color): color { const asked = String(root.tones?.[name] ?? ""); return ["soft", "dim"].includes(asked) ? otherwise : root.tint(asked, otherwise) }
    readonly property color titleTone: String(root.tones?.title ?? "").length > 0 ? root.readable(root.role("title", root.soft), root.bg, root.fg) : root.soft
    readonly property color gaugeTone: root.role("gauge", root.accent)
    readonly property color graphTone: root.role("graph", root.accent)
    readonly property color figureTone: root.readable(root.role("figures", root.accent), root.bg, root.fg)
    readonly property color calm: root.role("calm", root.green)
    readonly property color warm: root.role("warm", root.yellow)
    readonly property color hot: root.role("hot", root.red)
    readonly property color track: ColorUtils.mix(root.fg, root.bg, root.dark ? 0.24 : 0.26)
    readonly property color hover: Qt.alpha(root.fg, 0.08)
    readonly property color cursorRow: Qt.alpha(root.role("row", root.accent), root.dark ? 0.2 : 0.18)
    readonly property bool heat: Boolean(root.opt("heat", true))
    // How worrying a level is, as a colour: calm, warm, hot.
    function heatOf(value: real): color { return !root.heat ? root.gaugeTone : value > 0.85 ? root.hot : value > 0.6 ? root.warm : root.calm }

    // The ground of a surface over the desktop, never thinner than its words need over the wallpaper.
    readonly property bool blur: Boolean(root.opt("blur", true)) && Appearance.effectsEnabled && !Appearance._gameModeDisablesEffects
    readonly property bool nativeBlur: root.blur && Appearance.compositorBlurActive
    readonly property var worst: {
        void Lume.revision
        const reach = root.nativeBlur ? 2 : 3
        let dark = 1
        let bright = 0
        let read = false
        for (const screen of Quickshell.screens) {
            const sample = root.worn ? Lume.read(screen.name, 0, 0, screen.width, screen.height) : null
            if (!sample) continue
            read = true
            dark = Math.min(dark, Math.max(0, sample.level - sample.spread * reach))
            bright = Math.max(bright, Math.min(1, sample.level + sample.spread * reach))
        }
        return read ? { dark: dark, bright: bright } : null
    }
    readonly property real opacity: root.clamp(Number(root.opt("opacity", 0.9)), root.floor, 1)
    readonly property real floor: {
        if (!root.worst) return 0.7
        return root.dark ? Lume.veil(root.worst.bright, 0, 0, root.rawGround, root.dim, 4.5, 0, 0.96)
            : Lume.frost(root.worst.dark, 0, 0, root.rawGround, root.dim, 4.5, 0, 0.96)
    }
    readonly property color ground: Qt.alpha(root.bg, root.opacity)
    readonly property color deskGround: Qt.alpha(root.dress("widgets").solid, root.clamp(Number(Config.options?.ansi?.widgets?.opacity ?? 0.9), root.floor, 1))

    // ── Strokes ─────────────────────────────────────────────────────────
    readonly property var frames: ["round", "light", "heavy", "double", "dashed", "ascii", "block", "none"]
    readonly property string frame: root.oneOf(root.opt("frame", "round"), root.frames)
    function frameIndex(name: string): int { return ({ none: 0, light: 1, round: 1, heavy: 2, double: 3, dashed: 4, ascii: 5, block: 6 })[name] ?? 1 }
    function frameRadius(name: string): int { return name === "round" ? Math.round(root.cw * 0.9) : 0 }
    readonly property var titles: ["line", "tab", "bracket", "inverse", "plain"]
    readonly property string title: root.oneOf(root.opt("title", "line"), root.titles)
    readonly property string titleAlign: root.oneOf(root.opt("titleAlign", "left"), ["left", "center", "right"])
    // How the dock draws an app's icon, and the tray after it: a cell in pixels, and the colours of one.
    function iconPixel(grain: string): int { return ({ fine: 2, medium: 3, coarse: 4 })[grain] ?? 2 }
    function iconColours(name: string): string { return name !== "look" ? name : root.phosphor || root.palette === "mono" ? "ink" : root.pictureColours }
    readonly property int gap: Math.round(root.clamp(Number(root.opt("gap", 0)), 0, 3))
    readonly property var gauges: ["blocks", "line", "dots", "bricks", "shades", "ascii"]
    readonly property string gauge: root.oneOf(root.opt("gauge", "blocks"), root.gauges)
    readonly property var graphs: ["braille", "blocks", "line", "bars"]
    readonly property string graph: root.oneOf(root.opt("graph", "braille"), root.graphs)
    readonly property var digitStyles: ["block", "outline", "dots", "shade", "thin"]
    readonly property string digits: root.oneOf(root.opt("digits", "block"), root.digitStyles)
    readonly property var clocks: ["digits", "binary", "bars"]
    readonly property string clock: root.oneOf(root.opt("clock", "digits"), root.clocks)
    readonly property var pictureStyles: ["halves", "braille", "letters", "shades", "picture"]
    readonly property string pictures: root.oneOf(root.opt("pictures", "halves"), root.pictureStyles)
    readonly property string pictureColours: root.oneOf(root.opt("pictureColours", "own"), ["own", "sixteen", "ink"])
    // The desktop's own picture: as the look writes its pictures, or in a way of its own.
    readonly property string wallpaper: {
        const asked = root.oneOf(root.opt("wallpaper", "look"), ["look"].concat(root.pictureStyles))
        return asked === "look" ? root.pictures : asked
    }
    readonly property real wallpaperGrain: root.clamp(Number(root.opt("wallpaperGrain", 0.75)), 0.25, 2)
    readonly property string wallpaperMotion: root.oneOf(root.opt("motion", "none"), ["none", "rain", "swell", "stars", "sound"])
    readonly property real wallpaperStrength: root.clamp(Number(root.opt("motionStrength", 0.8)), 0.1, 1)
    // What the sound draws on it: every key of `ansi.sound`, made safe.
    readonly property var sound: {
        const own = Config.options?.ansi?.sound, deep = (value, list) => root.oneOf(value, list)
        const number = (value, otherwise, low, high) => root.clamp(Number(value ?? otherwise), low, high)
        return { form: deep(own?.form, ["columns", "wave", "ring", "ripples", "tear", "mosaic"]), fill: deep(own?.fill, ["light", "solid", "shades", "dots", "letters", "line"]),
            edge: deep(own?.edge, ["bottom", "top", "left", "right", "both", "middle"]), tint: deep(own?.tint, ["picture", "accent", "ink", "heat", "hues", "own"]), low: String(own?.low ?? ""), high: String(own?.high ?? ""),
            bass: deep(own?.bass, ["middle", "first", "last", "ends"]), reach: number(own?.reach, 0.62, 0.1, 1), wide: Math.round(number(own?.wide, 1, 1, 12)), space: Math.round(number(own?.space, 0, 0, 8)),
            peaks: Boolean(own?.peaks ?? false), fall: number(own?.fall, 0.3, 0, 1), gain: number(own?.gain, 1, 0.25, 4), beat: number(own?.beat, 0, 0, 1), rate: Math.round(number(own?.rate, 15, 10, 60)),
            breathes: Boolean(own?.breathes ?? false) }
    }
    readonly property bool wallpaperLens: Boolean(root.opt("lens", false))
    readonly property var scenes: ["rain", "fire", "stars", "plasma", "ring", "globe", "lava", "sea"]
    readonly property real scanlines: Appearance.effectsEnabled ? root.clamp(Number(root.opt("scanlines", 0)), 0, 1) : 0
    readonly property string cursor: root.oneOf(root.opt("cursor", "block"), ["block", "bar", "underline"])
    readonly property bool blink: Boolean(root.opt("blink", true)) && root.motion > 0

    // ── Motion ──────────────────────────────────────────────────────────
    readonly property string opening: Appearance.animationsEnabled ? root.oneOf(root.opt("opening", "draw"), ["draw", "dissolve", "fade", "none"]) : "none"
    readonly property real motion: root.opening === "none" ? 0 : root.clamp(Number(root.opt("speed", 1)), 0.25, 3)
    function ms(value: real): int { return Math.round(value * root.motion) }
}
