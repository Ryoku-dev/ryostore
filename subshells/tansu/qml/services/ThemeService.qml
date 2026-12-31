pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter for upstream's ThemeService: Tansu wears Ryoku's palette and
// Ryoku's light / dark choice, and never writes a theme of its own (no unit
// themes, no matugen, no GTK / Qt / KDE / Discord theming). Every colour role
// upstream's palettes carry is worked out here from Ryoku's Theme, so Theme,
// ThemeSet, LockPalette, PadPalette and ScrapbookTheme stay as upstream wrote
// them. Picking Monochrome applies the tansu-monochrome preset through Ryoku;
// picking Ryoku, or a mode change, opens Ryoku Hub on its Style page, the one
// place the whole system's own look is chosen.
//
// The roles (see upstream for what each colours):
//   border      a dark tinted neutral: outlines, shadows, dark text
//   A, B        the two accents (Ryoku primary, tertiary)
//   deep        the darkest neutral: dialogs, scrims, the dark surfaces
//   hoverTint   a pale accent wash
//   divider     a very light neutral: separators, light ink on dark
//   boardBg, boardDot   the wallpaper board's tray and its dot grid
//   rimHi, bezel, wallLight, wallMid, wallDark, hardware, lens, glint
//               the phone mock-up's plastics
// The roles keep the same lightness whatever the mode, like upstream's: the
// files that draw them already make the dark looks from them.
Singleton {
    id: root

    readonly property bool dark: Ryoku.Theme.dark
    readonly property bool darker: false
    readonly property string mode: root.dark ? "dark" : "light"

    // The darkest and lightest neutrals Ryoku has in either mode.
    readonly property color darkest: root.dark ? Ryoku.Theme.surface : Ryoku.Theme.inverseSurface
    readonly property color lightest: root.dark ? Ryoku.Theme.onSurface : Ryoku.Theme.surface
    readonly property color accentA: Ryoku.Theme.primary
    readonly property color accentB: Ryoku.Theme.tertiary

    // `a` moved `t` of the way towards `b`, as "#rrggbb".
    function mix(a, b, t) {
        const x = Qt.color(String(a))
        const y = Qt.color(String(b))
        return Qt.rgba(x.r + (y.r - x.r) * t, x.g + (y.g - x.g) * t, x.b + (y.b - x.b) * t, 1).toString()
    }

    readonly property var palette: ({
        border: root.mix(root.mix(root.darkest, root.lightest, 0.28), root.accentA, 0.14),
        A: String(root.accentA),
        B: String(root.accentB),
        deep: root.mix(root.darkest, root.accentA, 0.06),
        rimHi: root.mix(root.mix(root.darkest, root.lightest, 0.58), root.accentA, 0.12),
        bezel: root.mix(root.mix(root.darkest, root.lightest, 0.18), root.accentA, 0.08),
        wallLight: root.mix(root.mix(root.darkest, root.lightest, 0.72), root.accentA, 0.14),
        wallMid: root.mix(root.mix(root.darkest, root.lightest, 0.38), root.accentA, 0.30),
        wallDark: root.mix(root.mix(root.darkest, root.lightest, 0.22), root.accentA, 0.16),
        hardware: Qt.darker(Qt.color(root.mix(root.darkest, root.accentA, 0.04)), 1.25).toString(),
        divider: root.mix(root.lightest, root.accentA, 0.06),
        lens: root.mix(root.accentA, root.darkest, 0.35),
        glint: root.mix(root.accentA, root.lightest, 0.45),
        hoverTint: root.mix(root.lightest, root.accentA, 0.14),
        boardBg: root.mix(root.lightest, root.accentA, 0.04),
        boardDot: root.mix(root.lightest, root.accentA, 0.20),
        mono: root.current === "mono"
    })

    // Ryoku's own colours, and upstream's Monochrome (extraGroups): picking it applies
    // the tansu-monochrome preset, which recolours the whole desktop in its greys
    // (Hub keeps "Restore my previous look"). The swatch is upstream's mono palette.
    // (Project SEKAI's unit themes are not part of Tansu.)
    readonly property var baseGroups: [{ id: "ryoku", name: "Ryoku", c: root.palette }]
    readonly property var extraGroups: [
        { id: "mono", name: "Monochrome", c: { mono: true, border: "#444444", A: "#f4f4f4", B: "#bdbdbd", deep: "#1a1a1a", rimHi: "#9a9a9a", bezel: "#333333", wallLight: "#bcbcbc", wallMid: "#757575", wallDark: "#4a4a4a", hardware: "#121212", divider: "#ececec", lens: "#6a6a6a", glint: "#d0d0d0", hoverTint: "#e9e9e9", boardBg: "#f4f4f4", boardDot: "#d4d4d4", lockMint: "#e6e6e6", lockPink: "#9e9e9e" } }
    ]
    readonly property var groups: root.baseGroups.concat(root.extraGroups)
    // Monochrome is current while it is the preset Ryoku applied last (the shells
    // index's lookApplied, kept until the user's look is restored).
    readonly property string current: {
        const applied = Ryoku.Shells.index ? Ryoku.Shells.index.lookApplied : null
        return applied && applied.item === "tansu" && applied.preset === "tansu-monochrome" ? "mono" : "ryoku"
    }
    readonly property string currentName: root.current === "mono" ? "Monochrome" : "Ryoku"
    readonly property bool themeLoaded: true
    readonly property bool touched: true
    readonly property var customColors: null
    // Upstream's named palettes of the Palette tool: Ryoku's colours are chosen in Hub, so there are none.
    readonly property var customList: []
    readonly property string nextCustomName: ""
    function customIdFor(colors) { return "" }
    function isCustom(id) { return false }
    function customName(id) { return "" }
    // So the Palette tool and card offer no "Apply to theme" and list no saved themes.
    readonly property bool canApply: false
    function renameCustom(id, name) { return false }
    function deleteCustom(id) { return false }
    readonly property var matugenPalette: null
    readonly property bool matugenInstalled: false
    readonly property var lockPalette: root.palette

    // The bar's dark-mode key waits for these on a first run upstream; Ryoku has
    // already chosen, so nothing is pending.
    readonly property bool firstDarkPending: false
    function firstDarkDone() {}

    // Ryoku's Hub writes the system colour scheme; nothing runs here.
    readonly property bool systemSync: false
    readonly property bool systemBusy: false
    readonly property var systemHints: []

    function has(id) {
        return root.groups.some(g => g.id === id)
    }

    function openStyle() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
    }

    // ===== themes =====
    function themeFor(name) {
        return root.current
    }

    function hasScreenTheme(name) {
        return false
    }

    function paletteFor(name) {
        return root.palette
    }

    // A theme picked in Tansu (Settings, Edit Desktop): Monochrome is applied to the
    // whole desktop as its store preset; Ryoku's own colours are picked in Hub.
    function pickTheme(name, id) {
        if (id === "mono")
            Quickshell.execDetached(["ryoku-shell", "shells", "apply", "tansu", "tansu-monochrome"])
        else
            root.openStyle()
    }

    // Programmatic changes (a desktop preset, the Palette tool's undo) name a
    // theme Tansu does not have, or Ryoku's own: nothing to change.
    function setTheme(id) {
    }

    function togglePicker() {
        root.openStyle()
    }

    function openPicker() {
        root.openStyle()
    }

    function closePicker() {
    }

    // The Palette tool's Apply: colours are chosen in Hub.
    function applyPalette(colors) {
        root.openStyle()
        return false
    }

    // ===== light / dark =====
    // The bar calls this to follow the system colour scheme, which Ryoku already
    // follows itself; `dark` is Ryoku's, so there is nothing to store.
    function setDark(on) {
    }

    function setModeAndSystem(m) {
        if (m !== root.mode)
            root.openStyle()
    }

    function cycleModeAndSystem() {
        root.openStyle()
    }

    // ===== system colours (GTK / Qt / KDE) =====
    function checkSystem() {
    }

    function setSystemSync(on) {
        root.openStyle()
    }

    function runSystem(force) {
        root.openStyle()
    }
}
