pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import inir.services
import inir.host

// iRiS's palette, solved once for the shell and the apps it themes. inir-accel's washi turns what the person
// chose and the seeds of the wallpaper and the colour theme into every role of every scheme (paper, ink, accent,
// highlight, status, identity, widget data, app roles), each held to its contrast on every ground. This asks it
// again when a choice or a seed changes and keeps the last answer on disk, so a start shows it at once.
Singleton {
    id: root

    // The solver's version (inir-accel's washi VERSION): a newer solver answers the same request again.
    readonly property int version: 36
    readonly property string cachePath: `${Directories.stateUserPath}/generated/iris-washi.json`
    readonly property var appearance: Config.options?.iris?.appearance ?? ({})
    readonly property bool followsTheme: String(ThemeService.currentTheme ?? "auto") !== "auto" && Boolean(root.appearance?.followTheme ?? true)
    readonly property string wallpaperPath: String(Wallpapers.effectiveWallpaperPath ?? "")
    readonly property bool worn: Plugins.active === "iris"
    onWornChanged: if (root.worn) root.settle.restart()

    // The wallpaper's colours, each an equal share of its pixels: the solve reads its colour families from them
    // (washi.rs colour_families), so a small vivid area outweighs a wide dull one and a grey wallpaper gives a grey.
    ColorQuantizer {
        id: quantizer
        source: root.worn && !Appearance.glyphFixedPalette && root.wallpaperPath.length > 0 ? Wallpapers.stillUrlFor(root.wallpaperPath) : ""
        depth: 6
        rescaleSize: 64
    }
    readonly property var colours: (Appearance.glyphPaletteColours.length > 0 ? Appearance.glyphPaletteColours
        : Array.from(quantizer.colors ?? []).filter(c => c && c.valid !== false)).map(c => root.hex(c))

    function hex(c: color): string {
        const part = v => ("0" + Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16)).slice(-2)
        return "#" + part(c.r) + part(c.g) + part(c.b)
    }
    // Primitives only: a config write that changes none of these asks nothing.
    readonly property string requestJson: JSON.stringify({
        language: IrisDesign.palette.length > 0 ? IrisDesign.palette : String(root.appearance?.language ?? "iris"),
        variant: String(root.appearance?.variant ?? "tonalSpot"),
        material: IrisDesign.surfaceChoice && IrisDesign.chosenSurface !== "design" ? IrisDesign.chosenSurface
            : root.followsTheme ? "theme" : String(root.appearance?.theme?.surface ?? "wallpaper"),
        pureBlackApps: Boolean(root.appearance?.pureBlackApps ?? false) ? true : undefined,
        glass: !IrisDesign.refusesGlass && ["wallpaper", "compositor"].includes(String(root.appearance?.glass?.mode ?? "off")),
        inkStyle: String(root.appearance?.inkStyle ?? "washi"),
        darkStyle: String(root.appearance?.darkStyle ?? "style"),
        accent: IrisDesign.colourChoice("accent", String(root.appearance?.accent ?? "blue"), root.followsTheme),
        accentHue: Number(root.appearance?.theme?.accentHue ?? 212),
        highlight: IrisDesign.colourChoice("highlight", String(root.appearance?.highlight ?? "orange"), root.followsTheme),
        highlightHue: Number(root.appearance?.theme?.highlightHue ?? 32),
        // Intensity: how vivid every colour is, the accent, the highlight and the widgets alike.
        vibrance: Math.max(0, Math.min(100, Number(root.appearance?.intensity ?? 60))) / 100,
        tune: ["dark", "ink", "light"].reduce((out, name) => {
            const t = root.appearance?.tune?.[name]
            out[name] = { tone: Number(t?.tone ?? 0), colour: Number(t?.colour ?? 100),
                widgets: Math.max(40, Math.min(160, Math.round(Number(t?.widgetColour ?? (name === "light" ? 60 : 70))))),
                warmth: t?.warmth === undefined ? null : Number(t.warmth) }
            return out
        }, ({})),
        seeds: {
            wallpaper: root.hex(Appearance.glyphPaletteColours.length > 0 ? Appearance.wallpaperAccent : Appearance.wallpaperDominantColor),
            primary: root.appsWearPalette ? String(root.wallpaperSeeds?.primary ?? "") : root.hex(Appearance.colors.colPrimary),
            secondary: root.appsWearPalette ? String(root.wallpaperSeeds?.secondary ?? "") : root.hex(Appearance.colors.colSecondary),
            tertiary: root.appsWearPalette ? String(root.wallpaperSeeds?.tertiary ?? "") : root.hex(Appearance.colors.colTertiary),
            background: root.appsWearPalette ? String(root.wallpaperSeeds?.background ?? root.hex(Appearance.m3colors.m3background))
                : root.hex(Appearance.m3colors.m3background),
            // Last: the solver writes the request back in this order, and a match skips the next solve.
            colours: root.colours.length > 0 ? root.colours : undefined
        }
    })
    // While the apps wear this palette, the Material colours are its own output: the wallpaper's seeds come from the
    // generator's record of them (iris-seeds.json), or "theme" would read back the accent it handed over.
    // Never under Ryoku: the apps' colours stay Ryoku's, so the Material colours are always the wallpaper's or the theme's.
    readonly property bool appsWearPalette: false
    readonly property var wallpaperSeeds: {
        try { return JSON.parse(root.seedsFile.text()) } catch (e) { return null }
    }
    readonly property FileView seedsFile: FileView {
        path: `${Directories.stateUserPath}/generated/iris-seeds.json`
        watchChanges: true
        printErrors: false
        onFileChanged: this.reload()
    }

    function parse(text: string): var {
        try {
            const out = JSON.parse(text)
            return out?.schemes?.dark && out?.schemes?.ink && out?.schemes?.light ? out : null
        } catch (e) { return null }
    }
    // The last answer, or a fresh install's palette until the first one lands.
    property var data: root.parse(root.cache.text()) ?? root.parse(root.fallback.text())
    function solvedPalette(scheme: string): var {
        return root.data?.schemes?.[scheme] ?? root.data?.schemes?.dark ?? ({})
    }
    function palette(scheme: string): var {
        const solved = root.solvedPalette(scheme)
        const fixed = IrisDesign.roles(scheme)
        const worn = fixed ? root.wear(solved, fixed) : solved
        if (!IrisDesign.surfaceChoice) return worn
        const designSurface = IrisDesign.ownToken(`colour.roles.${scheme}.surface`) ?? solved.surface
        // Keep all previews honest even while the original fixed surface is worn.
        return Object.assign({}, worn, { materials: Object.assign({}, solved.materials, { design: designSurface }) })
    }
    // A Design's fixed meaning colours over the solve: its paper is every material's, its accent and highlight every
    // choice's, so no row of the person's reaches past them.
    function wear(solved: var, fixed: var): var {
        const out = Object.assign({}, solved, fixed)
        const every = (table, colour) => Object.keys(table ?? {}).reduce((all, key) => { all[key] = colour; return all }, ({}))
        if (fixed.surface) { out.materials = every(solved.materials, fixed.surface); out.papers = every(solved.papers, fixed.surface) }
        if (fixed.accent) out.accents = every(solved.accents, fixed.accent)
        if (fixed.highlight) out.highlights = every(solved.highlights, fixed.highlight)
        if (fixed.text && !fixed.fillInk) out.fillInk = fixed.text
        return out
    }

    // Another accent, wallpaper or theme is a turn of the shell; a strength under someone's finger follows it.
    function wearData(out: var): void {
        const kind = answer => { try { const r = JSON.parse(answer?.request ?? "{}"); delete r.vibrance; delete r.tune; delete r.accentHue; delete r.highlightHue; return JSON.stringify(r) } catch (e) { return "" } }
        if (kind(out) === kind(root.data)) root.data = out
        else Recolour.turn("iris.washi", () => root.data = out)
    }
    property bool again: false
    property bool warned: false
    // A wallpaper's colours land a moment after its path: the solve waits for them, 1.5 s at most (a video with no
    // still yet, an image that fails), then solves without them.
    property bool coloursLate: false
    onWallpaperPathChanged: root.coloursLate = false
    readonly property Timer coloursWait: Timer { interval: 1500; onTriggered: { root.coloursLate = true; root.run() } }
    function run(): void {
        if (!root.worn) return
        if (root.colours.length === 0 && root.wallpaperPath.length > 0 && !root.coloursLate) { root.coloursWait.restart(); return }
        // An answer without families came from an older solver: a newer one answers again.
        if (root.data?.request === root.requestJson && root.data?.version === root.version
            && (root.colours.length === 0 || Array.isArray(root.data?.families))) return
        if (solver.running) { root.again = true; return }
        solver.command = [Host.shellPath("scripts/lib/accel-run"), "washi", "--request", root.requestJson, "--out", root.cachePath]
        solver.running = true
    }
    // A slider's steps settle into one solve.
    readonly property Timer settle: Timer { interval: 60; onTriggered: root.run() }
    onRequestJsonChanged: root.settle.restart()
    Component.onCompleted: root.settle.restart()

    readonly property FileView cache: FileView { path: root.cachePath; blockLoading: true; printErrors: false }
    readonly property FileView fallback: FileView { path: Host.shellPath("defaults/iris-washi.json"); blockLoading: true }
    readonly property Process solver: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                const out = root.parse(this.text)
                if (out) root.wearData(out)
            }
        }
        stderr: StdioCollector {
            onStreamFinished: if (this.text.trim().length > 0 && !root.warned) {
                root.warned = true
                console.warn("[IrisWashi]", this.text.trim())
            }
        }
        onExited: if (root.again) { root.again = false; root.settle.restart() }
    }
}
