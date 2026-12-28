pragma Singleton
import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

// The palette of iRiS's Album face, made from a picture the way an album's page is made of its cover: the wallpaper, the
// cover of what plays, or the person's accent. The picture gives the hue, the strength and the lightness: a pale one a
// paper page with dark ink, a dark one its own night, unless the person holds the shell to one scheme. Every colour is a
// step of one ladder, each ink solved for its contrast on that ground, and `spark` is the same hue at full voice.
// `roles` is what the whole shell wears through the palette (IrisWashi). It lands inside a turn of the whole
// shell (Recolour), which carries the old colours into the new. Nothing here reads a role of IrisStyle: it would loop.
Singleton {
    id: root

    readonly property bool worn: Plugins.active === "iris"
    readonly property bool live: root.worn && IrisDesign.album
    // Album's widgets and surfaces wear the page under any Design: a widget counts itself while it is drawn.
    property int readers: 0
    readonly property bool reads: root.worn && (IrisDesign.albumSomewhere || root.readers > 0)
    readonly property var options: Config.options?.iris?.album ?? ({})

    // ── Whose colour ──
    readonly property string choice: String(root.options?.colour ?? "wallpaper")
    readonly property string cover: root.reads ? String(MediaArtwork.displaySource ?? "") : ""
    readonly property bool singable: root.cover.length > 0 && MprisController.activePlayer !== null
    readonly property string source: root.choice === "accent" ? "accent"
        : root.choice === "song" && root.singable ? "song"
        : "wallpaper"
    readonly property string wallpaper: Wallpapers.stillUrlFor(String(Wallpapers.internalPreviewPath || Wallpapers.effectiveWallpaperPath || ""))
    function plainFile(url: string): string { return url.replace(/^(file:.*)\?.*$/, "$1") }
    // The picture that melts into the page.
    readonly property string art: root.source === "song" ? root.plainFile(root.cover) : root.wallpaper
    readonly property var sources: ["wallpaper"].concat(root.singable ? ["song"] : [], ["accent"])
    function pick(source: string): void { Config.setNestedValue("iris.album.colour", source) }
    // How much of the picture's colour the page takes, 0..1.
    readonly property real strength: Math.max(0, Math.min(100, Number(root.options?.strength ?? 60))) / 100

    // How the picture sits on a page: melting into it, whole under a veil, or left out; how soon it melts and its film grain, 0..1.
    readonly property string picture: ["whole", "none"].includes(String(root.options?.picture ?? "melt")) ? String(root.options.picture) : "melt"
    readonly property real melt: Math.max(0, Math.min(100, Number(root.options?.melt ?? 50))) / 100
    readonly property real film: Math.max(0, Math.min(100, Number(root.options?.grain ?? 0))) / 100

    // The person's glass (Style › Glass): a page has no ground of its own then, its picture melts into the pane.
    readonly property bool glassy: root.worn && IrisStyle.glassy

    // ── Its light ──
    readonly property string schemeAsked: String(Config.options?.iris?.appearance?.scheme ?? "auto")
    // Worn by some surfaces of another Design, the page is as light or as dark as the shell round it.
    readonly property string held: !root.live ? (IrisStyle.light ? "light" : "dark") : root.schemeAsked === "dark" ? "dark" : ["light", "ink"].includes(root.schemeAsked) ? "light" : ""
    // The mode a picture gives the shell, for the apps and the shared panels; empty when a scheme or the system decides.
    readonly property string mode: !root.live || root.held !== "" || root.source === "accent" ? "" : root.light ? "light" : "dark"
    // The person's accent, before any face: read from the solve itself.
    readonly property color accentSeed: Qt.color(IrisWashi.solvedPalette(root.held === "light" ? "light" : "dark")?.accentFill ?? "#5e9eff")

    // ── How far each desktop stands off the page ──
    // 0: melted into it, as a cover. 1: a sleeve with its frame, while an option page shows what it changes on it.
    property var lifts: ({})
    function liftOf(output: string): real { return root.lifts[output] ?? 0 }
    function setLift(output: string, value: real): void {
        if (!output || root.liftOf(output) === value) return
        const next = Object.assign({}, root.lifts)
        if (value > 0) next[output] = value
        else delete next[output]
        root.lifts = next
    }

    ColorQuantizer {
        id: swatches
        source: root.reads && root.source !== "accent" ? root.art : ""
        depth: 3
        rescaleSize: 64
    }
    ColorQuantizer {
        id: songSwatches
        source: root.reads && root.singable && root.source !== "song" ? root.plainFile(root.cover) : ""
        depth: 3
        rescaleSize: 64
    }
    // [lightness, a, b, second hue, leading hue, its voice] of the page a picture asks for. Its colours come as halves of halves, each of as many
    // pixels: the side of the light most of them are on is the page's, and what they share there is its colour.
    function pageOf(colours: var, held: string): var {
        const all = Array.from(colours ?? []).map(c => IrisStyle.oklchOf(c))
        if (all.length === 0) return null
        const pale = all.filter(c => c[0] >= 0.6)
        const lightSide = pale.length * 2 >= all.length
        const light = held === "" ? lightSide : held === "light"
        const side = lightSide ? pale : all.filter(c => c[0] < 0.6)
        const mean = side.reduce((sum, c) => sum + c[0], 0) / side.length
        // The hue most of the colour gathers round; two far apart never average into grey.
        const gather = from => {
            let best = [0, 0, 0]
            for (const one of from) {
                let a = 0, b = 0, weight = 0
                for (const other of from) {
                    const turn = Math.abs(((other[2] - one[2] + 540) % 360) - 180)
                    const near = Math.exp(-(turn * turn) / 1800) // iris-literal: a hue's neighbourhood, some thirty degrees
                    a += near * other[1] * Math.cos(other[2] * Math.PI / 180)
                    b += near * other[1] * Math.sin(other[2] * Math.PI / 180)
                    weight += near
                }
                if (Math.hypot(a, b) > Math.hypot(best[0], best[1])) best = [a, b, weight]
            }
            return best
        }
        const best = gather(side)
        const hue = Math.atan2(best[1], best[0]) * 180 / Math.PI
        const other = gather(all.filter(c => c[1] > 0.035 && Math.abs(((c[2] - hue + 540) % 360) - 180) > 40)) // iris-literal: far enough round to be another colour
        const second = Math.hypot(other[0], other[1]) > 0.03 ? Math.atan2(other[1], other[0]) * 180 / Math.PI : hue
        const chroma = Math.hypot(best[0], best[1]) / Math.max(1, best[2])
        // A near-grey page (cream, slate) with one strong colour in it: that colour speaks, the page's own hue is second.
        const led = second !== hue && chroma < 0.035 // iris-literal: under it a hue is a cast, not a colour
        const loud = led ? 1 : Math.min(1, chroma / 0.022) // iris-literal: a hue at full voice, none where the picture has none
        // iris-literal: a paper carries its hue as a wash, never as white with a cast; a night is black that leans to it, and its colour lives in the glow
        const most = (light ? 0.075 : 0.03) * (0.2 + 1.35 * root.strength)
        // An orange or an amber is only itself while it is bright: this dark it is brown, this pale it is cardboard. Its page
        // keeps the cast and leaves the colour to the picture, the glow and the marks.
        const earthy = Math.exp(-Math.pow((((hue - 62) % 360 + 540) % 360 - 180) / 40, 2)) // iris-literal: the stretch of the wheel that has no dark of its own
        const kept = Math.min(most, chroma) * (1 - (light ? 0.5 : 0.62) * earthy) / Math.max(1e-6, Math.hypot(best[0], best[1]))
        // iris-literal: a paper page as light as the picture lets it, so its colour has room, and a night one near black: what stands on it is lit
        const l = light ? (lightSide ? Math.max(0.85 + 0.05 * earthy, Math.min(0.945, mean + 0.03 * earthy)) : 0.9 + 0.03 * earthy) : lightSide ? 0.165 : Math.max(0.135, Math.min(0.165, 0.09 + mean * 0.2))
        return [l, best[0] * kept, best[1] * kept, led ? hue : second, led ? second : hue, loud]
    }
    readonly property real plainLight: root.held === "light" || root.held === "" && !Appearance.m3colors.darkmode ? 0.9 : 0.15 // iris-literal: the accent's page, paper or night
    readonly property var page: {
        if (root.source !== "accent") return root.pageOf(swatches.colors, root.held)
        const c = IrisStyle.oklchOf(root.accentSeed)
        const chroma = Math.min(root.plainLight > 0.5 ? 0.066 : 0.03, c[1] * 0.6) * (0.2 + 1.35 * root.strength) // iris-literal: the accent's hue, muted to a page
        return [root.plainLight, chroma * Math.cos(c[2] * Math.PI / 180), chroma * Math.sin(c[2] * Math.PI / 180), c[2], c[2], Math.min(1, c[1] / 0.04)] // iris-literal: a grey accent has no voice
    }
    // Held while a picture is read, so the page never blinks grey between two.
    property var held4: [0.15, 0, 0, 0, 0, 0]
    property string settled: ""
    readonly property bool light: root.held4[0] >= 0.6
    onPageChanged: root.settle()
    onReadsChanged: root.settle()
    function settle(): void {
        if (!root.reads || !root.page) return
        const next = root.page
        const cause = [root.source, root.art, root.held].join("|")
        const wear = () => { root.held4 = next; root.settled = cause }
        // The strength under someone's finger follows it; another picture is a turn of the shell.
        if (cause === root.settled || root.settled === "" && !root.live) wear()
        else Recolour.turn("iris.tone", wear)
    }

    // ── The ladder ──
    // Every colour of a page: its ground, a well in it, a plate on it, a key on it and under the hand, what floats over it,
    // the one solid key with its ink, the three inks, a line, and the page's hue at full voice (and its second's).
    function ladder(l: real, a: real, b: real, day: real, second: real, lead: real, loudness: real): var {
        const turn = Math.atan2(b, a) * 180 / Math.PI
        const chroma = Math.hypot(a, b)
        const mix = (night, paper) => night + (paper - night) * day
        const tint = (light, share) => IrisStyle.oklch(Math.max(0, Math.min(1, light)), chroma * share, turn)
        // An ink's lightness for a contrast on a step of the page (luminance is close to the cube of OKLab's lightness).
        const inkOn = (step, contrast) => {
            const y = Math.pow(step, 3) + 0.05
            return mix(Math.cbrt(Math.min(1, contrast * y - 0.05)), Math.cbrt(Math.max(0, y / contrast - 0.05)))
        }
        // iris-literal: the ladder's steps. By day a plate is a breath lighter than its paper; at night height is light, and
        // each step has to read across a room: a plate, a key on it, the key under the hand.
        const cardL = l + mix(0.082, 0.038), keyL = l + mix(0.146, -0.052)
        const ink = tint(mix(0.985, 0.2), mix(0.18, 0.7))
        const voice = mix(0.19, 0.135) * loudness // iris-literal: a hue at full voice; the gamut takes what it can
        const loud = (light, hue) => IrisStyle.oklch(light, voice, hue)
        const mark = Math.max(inkOn(keyL, 4.6), mix(0.735, 0)) // iris-literal: a mark reads as text on a key, and keeps its colour
        const paperMark = Math.min(inkOn(keyL, 4.6), 0.5)
        const markL = day > 0.5 ? paperMark : mark
        // A fill in the page's hue: deep under white words, but a yellow or an amber is only itself while it is bright.
        const sunny = Math.exp(-Math.pow((((lead - 88) % 360 + 540) % 360 - 180) / 34, 2)) // iris-literal: the yellows' stretch of the wheel
        const fillL = mix(0.565, 0.52) + (0.83 - mix(0.565, 0.52)) * sunny
        return {
            light: day > 0.5,
            ground: tint(l, 1), deep: tint(Math.max(0, l - mix(0.06, 0.045)), mix(1, 1.1)),
            card: tint(cardL, mix(1.15, 0.7)), key: tint(keyL, mix(1.25, 1.1)), hover: tint(l + mix(0.2, -0.095), mix(1.3, 1.15)),
            glass: tint(l + mix(0.13, 0.065), mix(1.1, 0.55)),
            // An app's window is a sheet the shell's black stands off.
            window: tint(l + mix(0.05, 0), mix(1.05, 1)),
            solid: tint(mix(0.985, 0.165), mix(0.2, 0.6)), solidInk: tint(mix(0.16, 0.965), mix(0.9, 0.35)),
            ink: ink, ink2: tint(inkOn(mix(cardL, l), 7), 0.7), ink3: tint(inkOn(mix(cardL, l), 4.7), 0.75),
            line: Qt.alpha(ink, mix(0.13, 0.14)),
            spark: loud(markL, lead), spark2: loud(markL, second),
            voice: loud(fillL, lead), voiceInk: tint(fillL > 0.575 ? 0.16 : 0.985, 0.5), // iris-literal: where white stops reading on a fill
            wash: IrisStyle.oklch(l + mix(0.17, -0.075), day > 0.5 ? chroma * 1.5 : voice * 0.42, day > 0.5 ? turn : lead), washInk: loud(day > 0.5 ? 0.36 : 0.88, lead),
            // The page's air: its hues as light behind the words, brightest where nothing has to be read.
            glow: IrisStyle.oklch(mix(0.47, 0.82), mix(0.17, 0.09) * loudness, lead), glow2: IrisStyle.oklch(mix(0.4, 0.86), mix(0.15, 0.08) * loudness, second),
            danger: IrisStyle.oklch(inkOn(keyL, 4.7), mix(0.2, 0.15), 25), warning: IrisStyle.oklch(inkOn(keyL, 4.7) + mix(0.08, 0), mix(0.17, 0.13), 75),
            success: IrisStyle.oklch(inkOn(keyL, 4.7) + mix(0.06, 0), mix(0.19, 0.13), 150),
            shadow: Qt.alpha(tint(mix(0.04, 0.2), 1), mix(0.6, 0.2))
        }
    }
    readonly property var wanted: root.ladder(root.held4[0], root.held4[1], root.held4[2], root.light ? 1 : 0, root.held4[3], root.held4[4], root.held4[5])
    // On screen: on its way from the page before, in a turn of the shell (Recolour).
    property var before: null
    readonly property var now: Recolour.shade(root.before, root.wanted, Recolour.way)
    Connections {
        target: Recolour
        enabled: root.worn
        function onTurning(): void { root.before = root.now; root.songBefore = root.song }
    }
    // The palette one picture gives, for a surface that wears its own (the player wears its cover's).
    // As light or as dark as the shell, so whatever else stands on it keeps its ink.
    function sheetOf(colours: var): var {
        const p = root.pageOf(colours, root.light ? "light" : "dark")
        return p ? root.ladderOf(p) : root.now
    }
    function ladderOf(p: var): var { return root.ladder(p[0], p[1], p[2], p[0] >= 0.6 ? 1 : 0, p[3], p[4], p[5]) }
    readonly property var songRead: root.singable && root.source !== "song" && songSwatches.colors.length > 0 ? root.pageOf(songSwatches.colors, root.light ? "light" : "dark") : null
    property var songHeld: null
    onSongReadChanged: if (root.songRead) { const next = root.songRead; Recolour.turn("iris.song", () => root.songHeld = next) }
    readonly property var songWanted: root.singable && root.source !== "song" && root.songHeld ? root.ladderOf(root.songHeld) : root.wanted
    property var songBefore: null
    readonly property var song: Recolour.shade(root.songBefore, root.songWanted, Recolour.way)

    readonly property color ground: root.now.ground
    readonly property color deep: root.now.deep
    readonly property color card: root.now.card
    readonly property color key: root.glassy ? Qt.alpha(root.ink, 0.1) : root.now.key // iris-literal: a step of the ladder, as light on glass
    // A pane that floats in a window (a sidebar): half a card's step off the ground at night, white paper by day.
    readonly property color pane: root.light ? root.card : Qt.tint(root.ground, Qt.alpha(root.card, 0.6)) // iris-literal: the half step
    // The chosen one of a few, side by side on a track of keys: a plate raised off it.
    readonly property color thumb: root.light ? "white" : Qt.tint(root.key, Qt.alpha(root.ink, 0.2)) // iris-literal: a segment's step off its track
    readonly property color hover: root.glassy ? Qt.alpha(root.ink, 0.16) : root.now.hover // iris-literal: a step of the ladder, as light on glass
    // A plate over the page's own light: at night a fixed one reads as a stain on it, so it lets the light through.
    readonly property color veil: root.light ? root.card : Qt.alpha(root.ink, 0.085) // iris-literal: a card's step, as light
    readonly property color veilHover: root.light ? root.key : Qt.alpha(root.ink, 0.13) // iris-literal: a key's step, as light
    readonly property color glass: root.now.glass
    readonly property color solid: root.now.solid
    readonly property color solidInk: root.now.solidInk
    readonly property color ink: root.now.ink
    readonly property color ink2: root.now.ink2
    readonly property color ink3: root.now.ink3
    readonly property color line: root.now.line
    readonly property color spark: root.now.spark
    readonly property color spark2: root.now.spark2
    readonly property color danger: root.now.danger
    readonly property color shadow: root.now.shadow
    readonly property color glow: root.now.glow
    readonly property color glow2: root.now.glow2
    // The page's hue at full voice, for a fill and not for words.
    readonly property color voice: root.now.voice
    readonly property color voiceInk: root.now.voiceInk

    // ── What the shell wears ──
    // The page's other light, same hue: what stands on a picture whichever way the shell is (light words over art).
    readonly property var turned: root.ladder(root.light ? 0.15 : 0.9, root.held4[1], root.held4[2], root.light ? 0 : 1, root.held4[3], root.held4[4], root.held4[5]) // iris-literal: a night page and a paper one
    // What each kind of thing is known by, at the strength a phone's own colours have on its black and on its white.
    // iris-literal: Apple's system colours for each appearance, yellow and teal darkened by day to read as words
    readonly property var identities: ({
        dark: { blue: "#3d9bff", sky: "#64d2ff", teal: "#40c8e0", green: "#30d158", yellow: "#ffd60a", orange: "#ff9f0a", red: "#ff5a50",
            pink: "#ff5c80", indigo: "#8583ff", purple: "#cf7cff", lavender: "#b9a8ff", gray: "#98989f" },
        light: { blue: "#0064d2", sky: "#0070a8", teal: "#007386", green: "#1d7d36", yellow: "#8a6100", orange: "#b25000", red: "#d0271d",
            pink: "#cc1f4f", indigo: "#4a48c4", purple: "#8a3ab9", lavender: "#6a55c8", gray: "#66666b" }
    })
    readonly property var rolesDark: root.light ? root.rolesOf(root.turned, root.wanted) : root.rolesOf(root.wanted, root.turned)
    readonly property var rolesLight: root.light ? root.rolesOf(root.wanted, root.turned) : root.rolesOf(root.turned, root.wanted)
    // What the apps wear: the same ladder under the names a theme writer reads. A window is the page, its cards and menus
    // the plates on it, its fields and dialogs the keys. The other page gives what stands inverted.
    function appsOf(page: var, other: var): var {
        const over = (c, share) => Qt.tint(page.window, Qt.alpha(c, share))
        const night = !page.light // iris-literal: by day the darkest step stops at a key, where the marks still read
        const roles = {
            background: page.window, surface: page.window, surfaceDim: page.deep, surfaceBright: night ? page.hover : page.card, surfaceVariant: page.key,
            surfaceContainerLowest: night ? page.ground : page.card, surfaceContainerLow: page.card, surfaceContainer: page.glass,
            surfaceContainerHigh: night ? page.key : Qt.tint(page.window, Qt.alpha(page.key, 0.6)), surfaceContainerHighest: night ? page.hover : page.key,
            onBackground: page.ink, onSurface: page.ink, onSurfaceVariant: page.ink2, outline: page.ink3, outlineVariant: over(page.ink, 0.16),
            primary: page.spark, onPrimary: page.solidInk, primaryContainer: page.wash, onPrimaryContainer: page.washInk, surfaceTint: page.spark,
            secondary: page.ink2, onSecondary: page.solidInk, secondaryContainer: page.key, onSecondaryContainer: page.ink,
            tertiary: page.spark2, onTertiary: page.solidInk, tertiaryContainer: over(page.spark2, 0.2), onTertiaryContainer: page.ink,
            error: page.danger, onError: page.solidInk, errorContainer: over(page.danger, 0.2), onErrorContainer: page.ink,
            errorFill: page.danger, onErrorFill: page.solidInk,
            success: page.success, onSuccess: page.solidInk, successContainer: over(page.success, 0.2), onSuccessContainer: page.ink,
            inverseSurface: page.solid, inverseOnSurface: page.solidInk, inversePrimary: other.spark,
            shadow: "#000000", scrim: "#000000" // iris-literal: what is behind a sheet is unlit
        }
        const part = v => ("0" + Math.round(v * 255).toString(16)).slice(-2)
        for (const name in roles) { const c = Qt.color(roles[name]); roles[name] = "#" + part(c.r) + part(c.g) + part(c.b) }
        return roles
    }
    function rolesOf(page: var, other: var): var {
        return ({
            surface: page.ground, surfaceHigh: page.card, surfaceHighest: page.key,
            text: page.ink, textSecondary: page.ink2, textTertiary: page.ink3, fillInk: page.ink,
            accent: page.spark, onAccent: page.solidInk, accentFill: page.voice, onAccentFill: page.voiceInk,
            accentContainer: page.wash, onAccentContainer: page.washInk,
            highlight: page.spark2, onHighlight: page.solidInk, highlightFill: page.spark2, onHighlightFill: page.solidInk,
            success: page.success, warning: page.warning, danger: page.danger, window: page.window, apps: root.appsOf(page, other),
            identity: root.identities[page.light ? "light" : "dark"]
        })
    }
    // The controls inside a page of options are Prism's: they wear the same ladder (PrismTheme.tones).
    readonly property var sheet: root.live || root.worn && IrisDesign.wears("settings") ? root.now : null
}
