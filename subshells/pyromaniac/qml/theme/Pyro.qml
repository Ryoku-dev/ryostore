/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick

// The only source of Pyromaniac colour, type and motion. See AGENTS.md.
QtObject {
    id: pyro

    // ── base 15-colour Pyromaniac palette ──────────────────────────────
    readonly property color baseInk: "#0B0807"
    readonly property color baseChar0: "#120E0D"
    readonly property color baseChar1: "#1C1614"
    readonly property color baseChar2: "#2A211D"
    readonly property color baseChar3: "#3B2E27"
    readonly property color baseSmoke: "#5E554D"
    readonly property color baseAsh: "#9A8F82"
    readonly property color baseBone: "#E9E0CC"
    readonly property color baseBone2: "#D6C8AC"

    readonly property color baseCoal: "#3A0704"
    readonly property color baseBlood: "#8E1607"
    readonly property color baseEmber: "#E8410F"
    readonly property color baseFlame: "#FF9A1F"
    readonly property color baseCore: "#FFE066"
    readonly property color baseHot: "#FFF7D6"

    // ── wallpaper (matugen) palette override state ─────────────────────
    // paletteMode: "pyro" (original) | "accent" (fire ramp only) | "full" (all 15)
    property string paletteMode: "pyro"
    property var wallpaperColors: null

    function _lum(c) {
        return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b;
    }

    function _mix(a, b, t) {
        var u = Math.max(0, Math.min(1, t));
        return Qt.rgba(a.r + (b.r - a.r) * u, a.g + (b.g - a.g) * u, a.b + (b.b - a.b) * u, 1.0);
    }

    function _c(key, fallback) {
        if (!wallpaperColors || wallpaperColors[key] === undefined || wallpaperColors[key] === null)
            return fallback;
        var v = wallpaperColors[key];
        return typeof v === "string" ? Qt.color(v) : v;
    }

    function _rgbToHsl(c) {
        var r = c.r, g = c.g, b = c.b;
        var max = Math.max(r, g, b), min = Math.min(r, g, b);
        var h = 0, s = 0, l = (max + min) * 0.5;
        if (max !== min) {
            var d = max - min;
            s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
            if (max === r) h = ((g - b) / d + (g < b ? 6 : 0)) / 6;
            else if (max === g) h = ((b - r) / d + 2) / 6;
            else h = ((r - g) / d + 4) / 6;
        }
        return { h: h, s: s, l: l };
    }

    readonly property bool _hasWp: wallpaperColors !== null && wallpaperColors !== undefined
    readonly property bool _useAccent: _hasWp && (paletteMode === "accent" || paletteMode === "full")
    readonly property bool _useFull: _hasWp && paletteMode === "full"

    // Derive a guaranteed high-contrast 6-band PS2 fire ramp from matugen primary
    readonly property var _wpFire: {
        if (!_useAccent) return [baseCoal, baseBlood, baseEmber, baseFlame, baseCore, baseHot];
        var p = _c("primary", baseEmber);
        var hsl = _rgbToHsl(p);
        // Monochrome/greyscale wallpapers (white, grey, silver) have ~0 saturation and
        // arbitrary hue 0 (red). Keep them pure neutral instead of forcing saturated red.
        if (hsl.s < 0.08) {
            return [
                Qt.hsla(0, 0, 0.15, 1.0), // coal
                Qt.hsla(0, 0, 0.28, 1.0), // blood
                Qt.hsla(0, 0, 0.42, 1.0), // ember
                Qt.hsla(0, 0, 0.62, 1.0), // flame
                Qt.hsla(0, 0, 0.80, 1.0), // core
                Qt.hsla(0, 0, 0.95, 1.0)  // hot
            ];
        }
        var h = hsl.h;
        var s = hsl.s < 0.28 ? Math.min(0.48, hsl.s * 1.25) : Math.max(0.48, Math.min(0.95, hsl.s));
        // Cool blue/violet hues have lower perceived luminance than amber, so
        // lift mid-to-bright bands slightly to keep crisp PS2 contrast on charcoal
        var coolBoost = (h >= 0.48 && h <= 0.85) ? 0.06 : 0.0;
        var h2 = (h + 0.055) % 1.0;
        var h3 = (h + 0.115) % 1.0;
        return [
            Qt.hsla(h,  s * 0.85, 0.14 + coolBoost * 0.4, 1.0),    // coal
            Qt.hsla(h,  s * 0.90, 0.28 + coolBoost * 0.6, 1.0),    // blood
            Qt.hsla(h,  Math.min(0.95, s * 0.98), 0.43 + coolBoost, 1.0), // ember
            Qt.hsla(h2, Math.min(0.95, s * 0.92), 0.60 + coolBoost, 1.0), // flame
            Qt.hsla(h3, Math.min(0.90, s * 0.85), 0.77 + coolBoost * 0.6, 1.0), // core
            Qt.hsla(h3, s * 0.52, 0.92, 1.0)                       // hot
        ];
    }

    // Derive 9 neutral desk/slab tokens from matugen surfaces (supports dark & light schemes)
    readonly property var _wpNeutral: {
        if (!_useFull) {
            return {
                ink: baseInk, char0: baseChar0, char1: baseChar1, char2: baseChar2, char3: baseChar3,
                smoke: baseSmoke, ash: baseAsh, bone2: baseBone2, bone: baseBone
            };
        }
        var surf = _c("surface", baseChar0);
        var isLight = _lum(surf) > 0.55;
        var p = _c("primary", baseEmber);
        var phsl = _rgbToHsl(p);
        var ph = phsl.h;
        var pt = phsl.s < 0.08 ? 0.0 : Math.min(1.0, phsl.s / 0.25);
        if (isLight) {
            // Keep Pyromaniac's crisp dark-chassis / bright-slab contrast even on light matugen schemes
            var onS = _c("onSurface", baseInk);
            var bright = _c("surfaceContainerLowest", surf);
            return {
                ink:   _mix(onS, "#000000", 0.35),
                char0: Qt.hsla(ph, 0.14 * pt, 0.08, 1.0),
                char1: Qt.hsla(ph, 0.13 * pt, 0.12, 1.0),
                char2: Qt.hsla(ph, 0.12 * pt, 0.17, 1.0),
                char3: Qt.hsla(ph, 0.11 * pt, 0.23, 1.0),
                smoke: Qt.hsla(ph, 0.08 * pt, 0.38, 1.0),
                ash:   Qt.hsla(ph, 0.08 * pt, 0.58, 1.0),
                bone2: _mix(bright, onS, 0.12),
                bone:  bright
            };
        }
        var lowest = _c("surfaceContainerLowest", surf);
        var low = _c("surfaceContainerLow", _c("surfaceContainer", surf));
        var high = _c("surfaceContainerHigh", low);
        var highest = _c("surfaceContainerHighest", high);
        return {
            ink:   _mix(lowest, "#000000", 0.45),
            char0: _mix(lowest, low, 0.55),
            char1: low,
            char2: high,
            char3: highest,
            smoke: _c("outlineVariant", baseSmoke),
            ash:   _c("outline", baseAsh),
            bone2: _c("onSurfaceVariant", baseBone2),
            bone:  _c("onSurface", baseBone)
        };
    }

    // ── active reactive 15-colour palette (single source of truth) ─────
    readonly property color ink:   _wpNeutral.ink
    readonly property color char0: _wpNeutral.char0
    readonly property color char1: _wpNeutral.char1
    readonly property color char2: _wpNeutral.char2
    readonly property color char3: _wpNeutral.char3
    readonly property color smoke: _wpNeutral.smoke
    readonly property color ash:   _wpNeutral.ash
    readonly property color bone:  _wpNeutral.bone
    readonly property color bone2: _wpNeutral.bone2

    readonly property color coal:  _wpFire[0]
    readonly property color blood: _wpFire[1]
    readonly property color ember: _wpFire[2]
    readonly property color flame: _wpFire[3]
    readonly property color core:  _wpFire[4]
    readonly property color hot:   _wpFire[5]

    // fire ramp handed to shaders as vec4 uniforms
    readonly property var fireRamp: [coal, blood, ember, flame, core, hot]

    // ── geometry ───────────────────────────────────────────────────────
    readonly property int stroke: 3
    readonly property int chamfer: 8
    readonly property int chamferSmall: 4
    readonly property int shadow: 5
    readonly property int shadowLift: 7
    readonly property int firePixel: 3
    readonly property int stagePixel: 3
    readonly property int barHeight: 44

    // spacing, 4 pt
    readonly property int s1: 4
    readonly property int s2: 8
    readonly property int s3: 12
    readonly property int s4: 16
    readonly property int s5: 24
    readonly property int s6: 32
    readonly property int s7: 48

    // ── type ───────────────────────────────────────────────────────────
    readonly property FontLoader _archivo: FontLoader { source: Qt.resolvedUrl("../assets/fonts/Archivo-wdth-wght.ttf") }
    readonly property FontLoader _departure: FontLoader { source: Qt.resolvedUrl("../assets/fonts/DepartureMono-Regular.otf") }
    readonly property string display: _archivo.status === FontLoader.Ready ? _archivo.name : "Archivo"
    readonly property string mono: _departure.status === FontLoader.Ready ? _departure.name : "monospace"

    readonly property var axesDisplay: ({ "wdth": 125, "wght": 900 })
    readonly property var axesLabel: ({ "wdth": 112, "wght": 700 })
    readonly property var axesBody: ({ "wdth": 100, "wght": 560 })

    // ── motion ─────────────────────────────────────────────────────────
    property bool reducedMotion: false
    readonly property int snap: reducedMotion ? 90 : 140
    readonly property int slam: reducedMotion ? 120 : 220
    readonly property int drop: reducedMotion ? 160 : 640
    readonly property int ignite: reducedMotion ? 160 : 900
    readonly property int dissolve: reducedMotion ? 100 : 260
    readonly property real overshoot: 1.6
    readonly property int pixelFps: 15
    readonly property int pixelFrameMs: Math.round(1000 / pixelFps)

    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }
}
