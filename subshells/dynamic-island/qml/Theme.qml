pragma Singleton
import QtQuick
import Quickshell
import shell.services as Shell

Singleton {
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a); }
    function lum(c) { return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b; }
    function ccTint(role) { return Config.s.ccAccent ? accent : role; }
    function mix(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t); }
    readonly property string font: {
        if (Config.s.font && Config.s.font !== "auto") return Config.s.font;
        if (!Shell.Theme.useSubshellDesign) return Shell.Theme.fontPrimary;
        const families = Qt.fontFamilies();
        const preferred = ["SF Pro Display", "SF Pro Text", "SF Pro", "Inter Display", "Inter", "Inter Variable"];
        for (const family of preferred)
            if (families.indexOf(family) >= 0) return family;
        return "sans-serif";
    }
    readonly property string iconFont: Config.iconFont
    readonly property bool dark: lum(Shell.Theme.surface) < 0.5
    readonly property string originLabel: "Ryoku desktop"
    readonly property color accent: Shell.Theme.primary
    readonly property color live: Config.s.albumTint && Shell.Media.playing ? Shell.Theme.secondary : accent
    readonly property color accentText: Shell.Theme.onPrimary
    readonly property color accent2: Shell.Theme.secondary
    readonly property color red: Shell.Theme.error
    readonly property color orange: Shell.Theme.tertiary
    readonly property color yellow: Shell.Theme.tertiary
    readonly property color green: Shell.Theme.secondary
    readonly property color teal: Shell.Theme.secondary
    readonly property color blue: accent
    readonly property color indigo: Shell.Theme.tertiary
    readonly property color purple: Shell.Theme.tertiary
    readonly property color pink: accent
    readonly property color gray: Shell.Theme.outline
    readonly property color fg: Shell.Theme.onSurface
    readonly property color fg2: Shell.Theme.onSurfaceVariant
    readonly property color fg3: alpha(fg2, 0.7)
    readonly property color fill: alpha(fg, 0.06)
    readonly property color fill2: alpha(fg, 0.11)
    readonly property color fill3: alpha(fg, 0.18)
    readonly property color sep: Shell.Theme.outlineVariant
    readonly property color shadow: alpha(Shell.Theme.shadow, dark ? 0.4 : 0.18)
    readonly property bool glass: Config.s.style !== "black"
    readonly property real glassA: Math.max(0.15, Config.s.glassOpacity)
    readonly property color glassBody: Config.s.glassAccentTint ? mix(Shell.Theme.surface, accent, 0.07) : Shell.Theme.surface
    readonly property color glassTint: alpha(glassBody, glass ? glassA : 1)
    readonly property color glassTop: alpha(Shell.Theme.surfaceContainerHigh, glass ? glassA : 1)
    readonly property color glassBottom: alpha(Shell.Theme.surface, glass ? glassA : 1)
    readonly property color card: Shell.Theme.surfaceContainerHigh
    readonly property color window: Shell.Theme.surface
    readonly property color group: Shell.Theme.surfaceContainerLow
    readonly property bool reduced: Shell.Motion.reduce || Config.s.motion === "reduced"
    readonly property real spring: ({ gentle: 3.0, balanced: 3.6, bouncy: 4.2, reduced: 7 })[Config.s.motion] || 3.6
    readonly property real damping: ({ gentle: 0.42, balanced: 0.30, bouncy: 0.21, reduced: 1.0 })[Config.s.motion] || 0.3
    readonly property int fast: reduced ? 1 : 180
    readonly property int med: reduced ? 1 : 300
}
