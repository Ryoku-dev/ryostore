pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../config"
import "../images"
import "../state"

// Upstream's Caelestia.Scheme `Colours` over Ryoku's palette, presets and matugen writer. The palettes are
// plain objects: QML cannot declare a property called `onSurface`, and upstream's names must stay as they are.
Singleton {
    id: root

    readonly property string scheme: presets.applied?.name ?? "dynamic"
    readonly property string flavour: presets.applied?.flavour ?? variant
    // Ryoku's wallpaper variant, so >scheme can mark it while no preset is applied.
    readonly property string variant: {
        try {
            return JSON.parse(matugen.text()).schemeType.replace(/^scheme-/, "");
        } catch (error) {
            return "tonal-spot";
        }
    }
    // Ryoku's "smart" mode picks light or dark from the wallpaper, and is what it starts on.
    readonly property bool smartMode: {
        try {
            return (JSON.parse(matugen.text()).mode ?? "smart") === "smart";
        } catch (error) {
            return true;
        }
    }
    property bool light
    readonly property int mode: light ? ColoursImpl.Light : ColoursImpl.Dark
    property var roles: ({})
    readonly property var palette: colours(roles)
    readonly property var tPalette: {
        const out = {};
        for (const [name, colour] of Object.entries(palette))
            out[name] = layer(colour, bases.includes(name) ? 0 : 1);
        return out;
    }
    readonly property alias wallLuminance: analyser.luminance

    // The roles upstream makes see-through at the base level; every other one is a layer over it.
    readonly property var bases: ["background", "surface", "surfaceDim", "surfaceBright", "inverseSurface"]
    readonly property var defaults: ({
        "primaryPaletteKeyColour": "#a8627b", "secondaryPaletteKeyColour": "#8e6f78", "tertiaryPaletteKeyColour": "#986e4c", "neutralPaletteKeyColour": "#807477",
        "neutralVariantPaletteKeyColour": "#837377", "errorPaletteKeyColour": "#de3730", "background": "#191114", "onBackground": "#efdfe2",
        "surface": "#191114", "surfaceDim": "#191114", "surfaceBright": "#403739", "surfaceContainerLowest": "#130c0e",
        "surfaceContainerLow": "#22191c", "surfaceContainer": "#261d20", "surfaceContainerHigh": "#31282a", "surfaceContainerHighest": "#3c3235",
        "onSurface": "#efdfe2", "surfaceVariant": "#514347", "onSurfaceVariant": "#d5c2c6", "inverseSurface": "#efdfe2",
        "inverseOnSurface": "#372e30", "outline": "#9e8c91", "outlineVariant": "#514347", "shadow": "#000000",
        "scrim": "#000000", "surfaceTint": "#ffb0ca", "primary": "#ffb0ca", "onPrimary": "#541d34",
        "primaryContainer": "#6f334a", "onPrimaryContainer": "#ffd9e3", "inversePrimary": "#8b4a62", "secondary": "#e2bdc7",
        "onSecondary": "#422932", "secondaryContainer": "#5a3f48", "onSecondaryContainer": "#ffd9e3", "tertiary": "#f0bc95",
        "onTertiary": "#48290c", "tertiaryContainer": "#b58763", "onTertiaryContainer": "#000000", "error": "#ffb4ab",
        "onError": "#690005", "errorContainer": "#93000a", "onErrorContainer": "#ffdad6", "success": "#B5CCBA",
        "onSuccess": "#213528", "successContainer": "#374B3E", "onSuccessContainer": "#D1E9D6", "primaryFixed": "#ffd9e3",
        "primaryFixedDim": "#ffb0ca", "onPrimaryFixed": "#39071f", "onPrimaryFixedVariant": "#6f334a", "secondaryFixed": "#ffd9e3",
        "secondaryFixedDim": "#e2bdc7", "onSecondaryFixed": "#2b151d", "onSecondaryFixedVariant": "#5a3f48", "tertiaryFixed": "#ffdcc3",
        "tertiaryFixedDim": "#f0bc95", "onTertiaryFixed": "#2f1500", "onTertiaryFixedVariant": "#623f21", "term0": "#353434",
        "term1": "#ff4c8a", "term2": "#ffbbb7", "term3": "#ffdedf", "term4": "#b3a2d5",
        "term5": "#e98fb0", "term6": "#ffba93", "term7": "#eed1d2", "term8": "#b39e9e",
        "term9": "#ff80a3", "term10": "#ffd3d0", "term11": "#fff1f0", "term12": "#dcbc93",
        "term13": "#f9a8c2", "term14": "#ffd1c0", "term15": "#ffffff"
    })

    // Upstream lists every scheme with its flavours and modes; `dynamic` is its name for the wallpaper variants,
    // which are Ryoku's matugen scheme types.
    readonly property var variants: ["vibrant", "tonal-spot", "expressive", "fidelity", "content", "fruit-salad", "rainbow", "neutral", "monochrome"]
    readonly property var schemes: {
        const found = new Map([["dynamic", variants.map(flavour => ({
                        flavour,
                        modes: [ColoursImpl.Light, ColoursImpl.Dark]
                    }))]]);
        for (const preset of presets.schemes) {
            if (!found.has(preset.name))
                found.set(preset.name, []);
            found.get(preset.name).push({
                flavour: preset.flavour,
                modes: [preset.light ? ColoursImpl.Light : ColoursImpl.Dark]
            });
        }
        return Array.from(found, ([name, flavours]) => ({
                    name,
                    flavours
                }));
    }

    function colours(values: var): var {
        const out = {};
        for (const [name, value] of Object.entries(defaults))
            out[name] = Qt.alpha(values[name] ? `#${values[name]}` : value, 1);
        return out;
    }

    // What SchemeOpener shows for one row of the list; a variant has no colours until it is applied.
    function preview(name: string, flavour: string): var {
        const preset = presets.schemes.find(s => s.name === name && s.flavour === flavour);
        return preset ? colours(preset.colours) : palette;
    }

    function setScheme(name: string, flavour: string): void {
        if (name === "dynamic") {
            Quickshell.execDetached(["ryoku-hub", "desktop", "matugen", "set", JSON.stringify({
                    schemeType: `scheme-${flavour}`
                })]);
            return;
        }
        const preset = presets.schemes.find(s => s.name === name && s.flavour === flavour);
        if (preset)
            Quickshell.execDetached(["ryoku-shell", "shells", "apply", "caelestia", preset.id]);
    }

    function setMode(mode: int): void {
        Quickshell.execDetached(["ryoku-hub", "desktop", "matugen", "set", JSON.stringify({
                mode: mode === ColoursImpl.Light ? "light" : "dark"
            })]);
    }

    function setSmartMode(on: bool): void {
        Quickshell.execDetached(["ryoku-hub", "desktop", "matugen", "set", JSON.stringify({
                mode: on ? "smart" : light ? "light" : "dark"
            })]);
    }

    // Upstream drops a previewed scheme here; Ryoku's presets preview nothing across the shell.
    function reset(): void {
    }

    function getLuminance(c: color): real {
        if (c.r == 0 && c.g == 0 && c.b == 0)
            return 0;
        return Math.sqrt(0.299 * (c.r ** 2) + 0.587 * (c.g ** 2) + 0.114 * (c.b ** 2));
    }

    function alterColour(c: color, a: real, layer: int): color {
        const luminance = getLuminance(c);
        if (luminance <= 0)
            return Qt.rgba(0, 0, 0, a);

        const offset = (!light || layer == 1 ? 1 : -layer / 2) * (light ? 0.2 : 0.3) * (1 - base()) * (1 + wallLuminance * (light ? (layer == 1 ? 3 : 1) : 2.5));
        const scale = (luminance + offset) / luminance;
        const r = Math.max(0, Math.min(1, c.r * scale));
        const g = Math.max(0, Math.min(1, c.g * scale));
        const b = Math.max(0, Math.min(1, c.b * scale));

        return Qt.rgba(r, g, b, a);
    }

    function base(): real {
        return Math.max(0, Math.min(1, Tokens.transparency.base - (light ? 0.1 : 0)));
    }

    function layer(c: color, layer: var): color {
        if (!Tokens.transparency.enabled)
            return c;

        return layer === 0 ? Qt.alpha(c, base()) : alterColour(c, Math.max(0, Math.min(1, Tokens.transparency.layers)), layer ?? 1);
    }

    function load(data: string): void {
        const loaded = JSON.parse(data);
        light = loaded.mode === "light";
        roles = loaded.colours;
    }

    FileView {
        id: matugen

        path: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/ryoku/matugen.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    SchemePresets {
        id: presets

        onAppliedChanged: root.load(wallpaperScheme.text())
    }

    ThemeScheme {
        id: wallpaperScheme

        onLoaded: root.load(text())
    }

    ImageAnalyser {
        id: analyser

        source: Wallpapers.current
    }
}
