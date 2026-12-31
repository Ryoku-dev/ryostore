import QtQuick
import shell.services as Ryoku

// Strata 2.7 design engine: defaults to Ryoku Live (wallpaper / Matugen + Light/Dark),
// with six curated built-in palettes and full style adaptation (Glass, Lithic, Material, Adwaita, Fluent).
QtObject {
    id: st
    required property var config

    readonly property var paletteTable: ({
        glacier: {
            name: "Glacier",
            surface: "#101620", container: "#182130", containerHigh: "#222f44",
            primary: "#8ab4f8", tertiary: "#81d4c4", fg: "#eef4fc", fgMuted: "#97a9c2", error: "#f28b82"
        },
        obsidian: {
            name: "Obsidian",
            surface: "#0e1014", container: "#171b22", containerHigh: "#222731",
            primary: "#d6dee9", tertiary: "#9aa8bc", fg: "#f2f5f9", fgMuted: "#949eab", error: "#f08a8a"
        },
        botanical: {
            name: "Botanical",
            surface: "#0f1714", container: "#16231e", containerHigh: "#20322b",
            primary: "#7dd3a8", tertiary: "#a7f3d0", fg: "#edf7f2", fgMuted: "#93b0a3", error: "#f29188"
        },
        amber: {
            name: "Amber",
            surface: "#171310", container: "#221c17", containerHigh: "#302720",
            primary: "#f0a96b", tertiary: "#e5c78f", fg: "#f8f1ea", fgMuted: "#b6a391", error: "#f2857b"
        },
        sakura: {
            name: "Sakura",
            surface: "#17121a", container: "#221b27", containerHigh: "#302537",
            primary: "#e89cb8", tertiary: "#b9a7f5", fg: "#f7eff4", fgMuted: "#b09dad", error: "#f28c98"
        },
        alabaster: {
            name: "Alabaster",
            surface: "#f3f5f8", container: "#e7ebf1", containerHigh: "#dbe1ea",
            primary: "#2563eb", tertiary: "#0f766e", fg: "#131822", fgMuted: "#556275", error: "#dc2626"
        }
    })

    readonly property string paletteId: (config && config.colorPalette) ? config.colorPalette : "live"
    readonly property bool isLivePalette: paletteId === "live" || !paletteTable[paletteId]
    readonly property var pal: isLivePalette ? null : paletteTable[paletteId]

    readonly property string detectedRyokuDesign: {
        const raw = String((Ryoku.Theme && Ryoku.Theme["design"]) || "").toLowerCase();
        if (["lithic", "material", "adwaita", "fluent"].indexOf(raw) >= 0) return raw;
        return "glass";
    }

    readonly property string styleName: (!config || config.surfaceStyle === "auto")
        ? detectedRyokuDesign
        : config.surfaceStyle

    readonly property real userOpacity: config ? config.glassOpacity : 0.78

    // Active palette tokens: Ryoku Live binds dynamically to Ryoku.Theme
    readonly property color surface:       isLivePalette ? Ryoku.Theme.surface                 : Qt.color(pal.surface)
    readonly property color container:     isLivePalette ? Ryoku.Theme.surfaceContainerHigh    : Qt.color(pal.container)
    readonly property color containerHigh: isLivePalette ? Ryoku.Theme.surfaceContainerHighest : Qt.color(pal.containerHigh)
    readonly property color primary:       isLivePalette ? Ryoku.Theme.primary                 : Qt.color(pal.primary)
    readonly property color tertiary:      isLivePalette ? Ryoku.Theme.tertiary                : Qt.color(pal.tertiary)
    readonly property color fg:            isLivePalette ? Ryoku.Theme.onSurface               : Qt.color(pal.fg)
    readonly property color fgMuted:       isLivePalette ? Ryoku.Theme.onSurfaceVariant        : Qt.color(pal.fgMuted)
    readonly property color error:         isLivePalette ? Ryoku.Theme.error                   : Qt.color(pal.error)

    function luma(c) {
        if (!c) return 0;
        return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
    }

    readonly property bool isLight: luma(surface) > 0.50
    readonly property color accentFg: luma(primary) > 0.45 ? Qt.color("#101418") : Qt.color("#f6f8fb")

    function wash(alpha) {
        return Qt.alpha(fg, isLight ? alpha * 1.15 : alpha);
    }

    function accentWash(alpha) {
        return Qt.alpha(primary, isLight ? alpha * 1.25 : alpha);
    }

    readonly property color frameBorder: styleName === "lithic" ? wash(0.20)
                                       : (styleName === "adwaita" ? wash(0.14)
                                       : (styleName === "material" ? wash(0.06)
                                       : (styleName === "fluent" ? wash(0.12) : wash(0.10))))

    readonly property color cardFill: styleName === "material" ? Qt.alpha(container, 0.88)
                                    : (styleName === "adwaita" ? Qt.alpha(container, 0.82)
                                    : (styleName === "lithic" ? Qt.alpha(container, 0.72)
                                    : (styleName === "fluent" ? wash(0.06) : wash(0.055))))

    readonly property color cardBorder: styleName === "lithic" ? wash(0.16)
                                      : (styleName === "adwaita" ? wash(0.10)
                                      : (styleName === "fluent" ? wash(0.09)
                                      : (styleName === "material" ? Qt.rgba(0, 0, 0, 0.0) : wash(0.06))))

    readonly property int cardBorderWidth: styleName === "material" ? 0 : 1
    readonly property color hoverFill: wash(0.09)

    readonly property int frameRadius: styleName === "lithic" ? 5
                                     : (styleName === "material" ? 24
                                     : (styleName === "adwaita" ? 14
                                     : (styleName === "fluent" ? 10 : 20)))

    readonly property int cardRadius: styleName === "lithic" ? 4
                                    : (styleName === "material" ? 18
                                    : (styleName === "adwaita" ? 10
                                    : (styleName === "fluent" ? 8 : 14)))

    readonly property int pillRadius: styleName === "lithic" ? 4
                                    : (styleName === "fluent" ? 7
                                    : (styleName === "adwaita" ? 9 : 14))

    readonly property real railAlpha: styleName === "lithic" ? 0.94
                                    : (styleName === "adwaita" ? 0.94
                                    : (styleName === "material" ? 0.90
                                    : (styleName === "fluent" ? Math.max(0.76, userOpacity) : Math.min(0.84, userOpacity))))

    readonly property real trayAlpha: styleName === "glass" ? Math.min(0.90, userOpacity + 0.08)
                                    : (styleName === "fluent" ? 0.88 : 0.95)

    readonly property bool showSpecular: styleName === "glass" || styleName === "lithic" || styleName === "fluent"
    readonly property bool rulerSliders: styleName === "lithic"
    readonly property bool fluentBar: styleName === "fluent"
    readonly property bool reduceMotion: Boolean((Ryoku.Theme && Ryoku.Theme["reduceMotion"]) || false)

    readonly property string fontDisplay: "Barlow Condensed"
    readonly property string fontSans: ""
    readonly property string fontMono: "JetBrainsMono Nerd Font"
}
