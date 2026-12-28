pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.common.functions
import inir.services
import "FluentSet.js" as FluentSet
import inir.host

Singleton {
    id: root

    readonly property bool worn: Plugins.active === "waffle"
    readonly property var theming: Config.options?.waffles?.theming ?? ({})
    readonly property var bar: Config.options?.waffles?.bar ?? ({})

    readonly property bool dark: Appearance.m3colors.darkmode
    readonly property string material: ["acrylic", "mica", "solid"].includes(root.theming.material) ? root.theming.material : "mica"
    readonly property bool followsGlobal: root.theming.styleFromMaterial ?? true
    readonly property bool liquid: root.followsGlobal && Appearance.liquidEverywhere
    readonly property bool inheritedGlass: root.followsGlobal && (Appearance.auroraEverywhere || Appearance.angelEverywhere)
    function backendFor(area: string): string {
        return Appearance.blurBackendFor(area, Appearance.blurTopology.roundedRectangle, "wallpaper")
    }
    readonly property string backdrop: root.backendFor("panels")
    readonly property string barBackdrop: root.backendFor("bar")
    readonly property bool glass: root.inheritedGlass || root.material === "acrylic"
    readonly property bool blurs: root.glass && root.backdrop === "compositor"
    readonly property real veilStrength: root.inheritedGlass ? Appearance.aurora.popupTransparentize : 0.30
    readonly property bool motion: Appearance.animationsEnabled

    readonly property string accentSource: ["wallpaper", "syrup", "custom"].includes(root.theming.accent) ? root.theming.accent : "wallpaper"
    readonly property color customAccent: /^#[0-9a-fA-F]{6}$/.test(String(root.theming.customAccent ?? "")) ? root.theming.customAccent : "#0078D4"
    readonly property color themeAccent: ThemeService.isAutoTheme && Appearance.glyphPaletteColours.length > 0 ? Appearance.wallpaperAccent : Appearance.colors.colPrimary
    readonly property color syrup: "#D08A2E"
    readonly property color seed: root.accentSource === "custom" ? root.customAccent : root.accentSource === "syrup" ? root.syrup : root.themeAccent
    readonly property real hue: Math.max(0, root.seed.hslHue)
    readonly property real tint: !root.inheritedGlass && root.material === "solid" ? 0 : Math.min(root.seed.hslSaturation, root.dark ? 0.14 : 0.22)

    function clamp(value: real, low: real, high: real): real { return Math.max(low, Math.min(high, value)) }
    function neutral(lightness: real, alpha: real): color { return Qt.hsla(root.hue, root.tint, lightness, alpha ?? 1) }
    function tone(c: color, lightness: real): color {
        return Qt.hsla(Math.max(0, c.hslHue), Math.min(Math.max(c.hslSaturation, 0.35), root.dark ? 0.78 : 0.72), lightness, 1)
    }
    function ink(alpha: real): color { return root.dark ? Qt.rgba(1, 1, 1, alpha) : Qt.rgba(0, 0, 0, alpha) }
    function on(fill: color): color {
        return ColorUtils.contrastRatio("#FFFFFF", fill) >= ColorUtils.contrastRatio("#141414", fill) ? "#FFFFFF" : "#141414"
    }
    function veil(c: color, alpha: real): color { return Qt.rgba(c.r, c.g, c.b, alpha) }

    readonly property color accent: root.seed
    readonly property color accentHover: Qt.tint(root.accent, root.veil(root.accentInk, 0.08))
    readonly property color accentPressed: Qt.tint(root.accent, root.veil(root.accentInk, 0.16))
    readonly property color accentQuiet: root.veil(root.accent, root.dark ? 0.16 : 0.12)
    readonly property color accentQuietHover: root.veil(root.accent, root.dark ? 0.22 : 0.17)
    readonly property color accentInk: root.on(root.accent)
    /// The light the surfaces hold (LBloom): its strength, its colour and the one it thins into.
    readonly property real bloom: root.material === "solid" && !root.inheritedGlass ? 0 : (root.dark ? 0.34 : 0.3) * (root.glass ? 0.6 : 1)
    readonly property color bloomNear: root.tone(root.seed, root.dark ? 0.6 : 0.68)
    readonly property color bloomFar: root.tone(Appearance.colors.colTertiary, root.dark ? 0.5 : 0.74)
    readonly property color accentText: root.tone(root.seed, root.dark ? 0.78 : 0.36)

    readonly property real paneAlpha: root.blurs ? (root.dark ? 0.8 : 0.78) : 1
    // Both presets and generated schemes publish the same live colour roles.
    // Native chrome keeps its neutral bias. Material uses the scheme unmodified.
    readonly property bool materialColors: (root.followsGlobal && Appearance.globalStyle === "editorial") || (root.theming.useMaterialColors ?? true)
    function surface(role: color, level: real): color {
        if (root.materialColors) return role
        const base = root.neutral(level, 1)
        return Qt.tint(base, root.veil(role, root.material === "mica" ? 0.82 : 0.65))
    }
    readonly property color canvas: root.veil(root.surface(Appearance.m3colors.m3background, root.dark ? 0.125 : 0.952), root.paneAlpha)
    readonly property color panel: root.surface(Appearance.m3colors.m3surfaceContainer, root.dark ? 0.145 : 0.955)
    readonly property color taskbar: root.surface(Appearance.m3colors.m3surfaceContainerLow, root.dark ? 0.105 : 0.945)
    readonly property color dialog: root.surface(Appearance.m3colors.m3surfaceContainerHigh, root.dark ? 0.17 : 0.985)
    readonly property color dialogFooter: root.taskbar
    readonly property color smoke: Qt.rgba(0, 0, 0, 0.3)
    readonly property color backdropTint: root.dark ? Qt.rgba(0.07, 0.07, 0.09, 0.96) : Qt.rgba(0.92, 0.92, 0.94, 0.96)
    readonly property color taskCard: root.dark ? Qt.rgba(0.15, 0.15, 0.17, 0.92) : Qt.rgba(0.98, 0.98, 0.99, 0.92)
    readonly property color taskCardHover: root.dark ? Qt.rgba(0.20, 0.20, 0.23, 0.95) : Qt.rgba(1, 1, 1, 0.97)
    readonly property color switchOff: Qt.rgba(0, 0, 0, 0.1)
    readonly property color footer: Qt.rgba(0, 0, 0, root.dark ? 0.18 : 0.035)
    readonly property color flyout: root.surface(Appearance.m3colors.m3surfaceContainerHigh, root.dark ? 0.17 : 0.975)
    readonly property color sheet: root.surface(Appearance.m3colors.m3surface, root.dark ? 0.135 : 0.962)

    readonly property color layer: root.dark ? Qt.rgba(1, 1, 1, 0.051) : Qt.rgba(1, 1, 1, 0.7)
    readonly property color layerHover: root.dark ? Qt.rgba(1, 1, 1, 0.083) : Qt.rgba(0.976, 0.976, 0.976, 0.5)
    readonly property color layerPressed: root.dark ? Qt.rgba(1, 1, 1, 0.035) : Qt.rgba(0.976, 0.976, 0.976, 0.3)
    readonly property color layerQuiet: root.dark ? Qt.rgba(1, 1, 1, 0.025) : Qt.rgba(0, 0, 0, 0.022)
    readonly property color fill: root.dark ? Qt.rgba(1, 1, 1, 0.061) : Qt.rgba(1, 1, 1, 0.7)
    readonly property color fillHover: root.dark ? Qt.rgba(1, 1, 1, 0.084) : Qt.rgba(0.976, 0.976, 0.976, 0.5)
    readonly property color fillPressed: root.dark ? Qt.rgba(1, 1, 1, 0.033) : Qt.rgba(0.976, 0.976, 0.976, 0.3)
    readonly property color fillDisabled: root.dark ? Qt.rgba(1, 1, 1, 0.04) : Qt.rgba(0.975, 0.975, 0.975, 0.3)
    readonly property color subtleHover: root.ink(root.dark ? 0.061 : 0.037)
    readonly property color subtlePressed: root.ink(root.dark ? 0.042 : 0.024)
    readonly property color selected: root.ink(root.dark ? 0.10 : 0.06)
    readonly property color strong: root.ink(root.dark ? 0.56 : 0.46)
    readonly property color track: root.ink(root.dark ? 0.2 : 0.16)
    readonly property color input: root.dark ? Qt.rgba(0, 0, 0, 0.22) : Qt.rgba(1, 1, 1, 0.86)

    readonly property color stroke: root.ink(root.dark ? 0.08 : 0.075)
    readonly property color strokeControl: root.dark ? Qt.rgba(1, 1, 1, 0.075) : Qt.rgba(0, 0, 0, 0.07)
    readonly property color strokeEdge: root.dark ? Qt.rgba(0, 0, 0, 0.26) : Qt.rgba(0, 0, 0, 0.16)
    readonly property color strokeCard: root.dark ? Qt.rgba(0, 0, 0, 0.18) : Qt.rgba(0, 0, 0, 0.06)
    readonly property color strokeSurface: root.ink(0.09)
    readonly property color divider: root.ink(root.dark ? 0.085 : 0.08)
    readonly property color focus: root.dark ? "#FFFFFF" : "#141414"
    readonly property color focusInner: root.dark ? "#141414" : "#FFFFFF"
    readonly property color shadow: Qt.rgba(0, 0, 0, root.dark ? 0.46 : 0.18)

    readonly property color text: Appearance.m3colors.m3onSurface
    readonly property color textSecondary: Appearance.m3colors.m3onSurfaceVariant
    readonly property color textTertiary: root.dark ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(0, 0, 0, 0.46)
    readonly property color textDisabled: root.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.36)

    readonly property color success: root.dark ? "#7FD18B" : "#1E7D32"
    readonly property color caution: root.dark ? "#F5C84C" : "#946200"
    readonly property color critical: root.dark ? "#FF8F8F" : "#C3313B"
    readonly property color successQuiet: root.veil(root.success, root.dark ? 0.16 : 0.12)
    readonly property color cautionQuiet: root.veil(root.caution, root.dark ? 0.16 : 0.14)
    readonly property color criticalQuiet: root.veil(root.critical, root.dark ? 0.16 : 0.1)

    readonly property real scale: root.clamp((root.theming.font?.scale ?? 1) * (Appearance.fontSizeScale ?? 1), 0.6, 2)
    function s(value: real): int { return Math.round(value * root.scale) }

    readonly property string font: String(root.theming.font?.family ?? "").length > 0 ? root.theming.font.family : "Noto Sans"
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property int caption: root.s(12)
    readonly property int body: root.s(14)
    readonly property int bodyLarge: root.s(18)
    readonly property int subtitle: root.s(20)
    readonly property int title: root.s(28)
    readonly property int titleLarge: root.s(40)
    readonly property int display: root.s(68)

    readonly property int space1: root.s(2)
    readonly property int space2: root.s(4)
    readonly property int space3: root.s(8)
    readonly property int space4: root.s(12)
    readonly property int space5: root.s(16)
    readonly property int space6: root.s(20)
    readonly property int space7: root.s(24)
    readonly property int space8: root.s(32)
    readonly property int space9: root.s(40)

    readonly property int radiusIndicator: root.s(2)
    readonly property int radiusSmall: root.s(4)
    readonly property int radiusControl: root.s(root.liquid ? 12 : 4)
    readonly property int radiusCard: root.s(root.liquid ? 16 : 6)
    readonly property int radiusPanel: root.s(root.liquid ? 22 : 8)

    readonly property int controlHeight: root.s(32)
    readonly property int rowHeight: root.s(40)
    readonly property int iconSize: root.s(16)

    readonly property bool barFloating: root.bar.floating ?? false
    readonly property bool barBottom: root.bar.bottom ?? true
    readonly property int barHeight: root.s(48)
    readonly property int barGap: root.barFloating ? root.s(8) : 0
    readonly property int barReach: root.barHeight + root.barGap
    readonly property int barIcon: root.clamp(root.s(root.bar.iconSize ?? 26), 16, 48)
    readonly property bool monochromeApps: root.bar.monochromeIcons ?? false

    function screenPoint(item: Item, x: real, y: real): point {
        const window = item?.QsWindow?.window
        if (!window) return Qt.point(x, y)
        const p = item.mapToItem(window.contentItem, x, y)
        const screen = window.screen
        const a = window.anchors ?? ({})
        const m = window.margins ?? ({})
        const left = a.left ? (m.left ?? 0) : a.right ? (screen?.width ?? 0) - window.width - (m.right ?? 0) : ((screen?.width ?? 0) - window.width) / 2
        const top = a.top ? (m.top ?? 0) : a.bottom ? (screen?.height ?? 0) - window.height - (m.bottom ?? 0) : ((screen?.height ?? 0) - window.height) / 2
        return Qt.point(left + p.x, top + p.y)
    }
    function ms(value: real): int { return root.motion ? Appearance.calcEffectiveDuration(value) : 0 }
    readonly property int quick: root.ms(120)
    readonly property int brisk: root.ms(200)
    readonly property int calm: root.ms(250)
    readonly property int slow: root.ms(300)
    readonly property int lingering: root.ms(500)
    readonly property var decelerate: [0, 0, 0, 1, 1, 1]
    readonly property var accelerate: [1, 0, 1, 1, 1, 1]
    readonly property var glide: [0.1, 0.9, 0.2, 1, 1, 1]
    readonly property var pointToPoint: [0.55, 0.55, 0, 1, 1, 1]

    readonly property string icons: Host.shellPath("modules/waffle/assets/icons/fluent")
    function hasFilled(name: string): bool { return FluentSet.filled[name] === true }
    function iconUrl(name: string, filled: bool): string {
        return name.length === 0 ? "" : `${root.icons}/${name}${filled && root.hasFilled(name) ? "-filled" : ""}.svg`
    }
}
