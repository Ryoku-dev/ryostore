pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import inir.services
import shell.services as Ryoku

// iRiS's palette: every role of every scheme (paper, ink, accent, highlight, status, identity, widget data, app roles).
// Upstream asks inir-accel's washi solver (a process) for it. Under Ryoku the palette is Ryoku's: the scheme Ryoku's
// theme is in takes its roles from Ryoku.Theme (matugen), computed here with no process; the other schemes, and the
// roles Ryoku has no word for (identity hues, the material swatches, the app roles), keep the solver's shipped
// palette (defaults/iris-washi.json, iNiR's fresh-install answer).
Singleton {
    id: root

    // The shipped palette's solver version (inir-accel's washi VERSION).
    readonly property int version: 32
    readonly property var appearance: Config.options?.iris?.appearance ?? ({})
    readonly property bool followsTheme: String(ThemeService.currentTheme ?? "auto") !== "auto" && Boolean(root.appearance?.followTheme ?? true)

    function hex(c: color): string {
        const part = v => ("0" + Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16)).slice(-2)
        return "#" + part(c.r) + part(c.g) + part(c.b)
    }
    function mixed(a: color, b: color, t: real): string {
        return root.hex(Qt.rgba(a.r * (1 - t) + b.r * t, a.g * (1 - t) + b.g * t, a.b * (1 - t) + b.b * t, 1))
    }

    // The scheme Ryoku's theme is in, and its roles as the solver would name them.
    readonly property string ryokuScheme: Ryoku.Theme.dark ? "dark" : "light"
    readonly property var ryokuRoles: {
        const t = Ryoku.Theme
        const surface = root.hex(t.surface)
        const high = root.hex(t.surfaceContainerLow)
        const highest = root.mixed(t.surface, t.onSurface, 0.08)
        const every = (table, colour) => Object.keys(table ?? {}).reduce((all, key) => { all[key] = colour; return all }, ({}))
        const shipped = root.base?.schemes?.[root.ryokuScheme] ?? ({})
        return {
            dark: t.dark,
            surface: surface,
            surfaceHigh: high,
            surfaceHighest: highest,
            text: root.hex(t.onSurface),
            textSecondary: root.hex(t.onSurfaceVariant),
            textTertiary: root.mixed(t.onSurfaceVariant, t.surface, 0.3),
            fillInk: root.hex(t.onSurface),
            accent: root.hex(t.primary),
            onAccent: root.hex(t.onPrimary),
            accentContainer: root.hex(t.primaryContainer),
            onAccentContainer: root.hex(t.onPrimaryContainer),
            accentFill: root.hex(t.primary),
            onAccentFill: root.hex(t.onPrimary),
            highlight: root.hex(t.secondary),
            onHighlight: root.hex(t.onSecondary),
            highlightFill: root.hex(t.secondary),
            onHighlightFill: root.hex(t.onSecondary),
            widgets: Object.keys(shipped.widgets ?? {}).reduce((all, key) => {
                all[key] = [root.hex(t.primary), root.hex(t.secondary), root.hex(t.tertiary)]
                return all
            }, ({})),
            materials: every(shipped.materials, surface),
            accents: Object.assign({}, shipped.accents ?? {}, { theme: root.hex(t.primary), wallpaper: root.hex(t.primary) }),
            highlights: Object.assign({}, shipped.highlights ?? {}, { theme: root.hex(t.secondary), wallpaper: root.hex(t.secondary) })
        }
    }

    function parse(text: string): var {
        try {
            const out = JSON.parse(text)
            return out?.schemes?.dark && out?.schemes?.ink && out?.schemes?.light ? out : null
        } catch (e) { return null }
    }
    readonly property var base: root.parse(root.fallback.text())
    // The shipped answer with Ryoku's scheme worn over it.
    readonly property var data: {
        const shipped = root.base ?? ({ schemes: ({ dark: ({}), ink: ({}), light: ({}) }) })
        const schemes = Object.assign({}, shipped.schemes)
        schemes[root.ryokuScheme] = Object.assign({}, schemes[root.ryokuScheme] ?? {}, root.ryokuRoles)
        return Object.assign({}, shipped, { schemes: schemes })
    }
    function palette(scheme: string): var {
        const solved = root.data?.schemes?.[scheme] ?? root.data?.schemes?.dark ?? ({})
        const fixed = IrisDesign.roles(scheme)
        return fixed ? root.wear(solved, fixed) : solved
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

    readonly property FileView fallback: FileView { path: Directories.payloadPath("defaults/iris-washi.json"); blockLoading: true; printErrors: false }
}
