pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.common.functions
import inir.host

Singleton {
    id: root
    property QtObject darkColors
    property QtObject lightColors
    property QtObject colors
    property QtObject radius
    property QtObject settings
    property QtObject font
    property QtObject transition
    property string iconsPath: Host.shellPath("modules/waffle/assets/icons/fluent")
    property bool dark: Appearance.m3colors.darkmode
    readonly property bool styleFromMaterial: Config.options?.waffles?.theming?.styleFromMaterial ?? true
    readonly property string materialStyle: root.styleFromMaterial ? Appearance.globalStyle : "waffle"
    readonly property bool auroraEverywhere: root.materialStyle === "aurora" || root.materialStyle === "angel"
    readonly property bool angelEverywhere: root.materialStyle === "angel"
    readonly property bool inirEverywhere: root.materialStyle === "inir"
    readonly property bool cookieEverywhere: root.materialStyle === "cookie"
    readonly property bool editorialEverywhere: root.materialStyle === "editorial"
    property bool useMaterial: Lattice.materialColors
    readonly property bool glassActive: Lattice.glass

    readonly property bool effectsEnabled: Appearance.effectsEnabled
    readonly property bool barFloating: Lattice.barFloating
    readonly property int barGap: Lattice.barGap
    function barReach() {
        return Lattice.barReach
    }
    readonly property bool gameModeActive: Appearance._gameModeActive
    readonly property bool gameModeMinimal: Appearance.gameModeMinimal

    readonly property string fontFamily: {
        if (root.editorialEverywhere) return Appearance.font.family.main
        const f = Config.options?.waffles?.theming?.font?.family;
        return (f && f.length > 0) ? f : "Noto Sans";
    }
    readonly property real fontScale: (Config.options?.waffles?.theming?.font?.scale ?? 1.0) * Appearance.fontSizeScale

    readonly property bool transparencyEnabled: root.styleFromMaterial && (Appearance.styleConfig?.transparency?.enable ?? false)
    property real backgroundTransparency: root.auroraEverywhere
        ? Math.max(Appearance.backgroundTransparency ?? 0, root.glassActive ? 0.12 : 0)
        : (transparencyEnabled ? 0.13 : 0)
    property real panelBackgroundTransparency: root.auroraEverywhere
        ? Math.max(Appearance.backgroundTransparency ?? 0, root.glassActive ? 0.10 : 0)
        : (transparencyEnabled ? 0.12 : 0)
    property real panelLayerTransparency: root.auroraEverywhere ? (Appearance.aurora.popupSurfaceTransparentize ?? 0.5) : (root.dark ? 0.6 : 0.5)
    property real contentTransparency: root.auroraEverywhere
        ? Math.max(Appearance.contentTransparency ?? 0, root.glassActive ? 0.15 : 0)
        : (root.dark ? 0.87 : 0.5)
    function clamp(value, minimum, maximum) {
        return Math.max(minimum, Math.min(maximum, value))
    }
    function screenScale(screen, minimum, maximum) {
        minimum = minimum ?? 0.92
        maximum = maximum ?? 1.08
        const width = screen?.width ?? 1920
        const height = screen?.height ?? 1080
        const shortSide = Math.min(width, height)
        return root.clamp(shortSide / 1080, minimum, maximum)
    }
    function barScale(screen, minimum, maximum) {
        minimum = minimum ?? 0.9
        maximum = maximum ?? 1.18
        const width = screen?.width ?? 1920
        const height = screen?.height ?? 1080
        return root.clamp(Math.min(width / 1920, height / 1080), minimum, maximum)
    }
    function scaled(value, screen, minimum, maximum) {
        minimum = minimum ?? 0.92
        maximum = maximum ?? 1.08
        return Math.round(value * root.screenScale(screen, minimum, maximum) * root.fontScale)
    }
    function scaledBar(value, screen, minimum, maximum) {
        minimum = minimum ?? 0.9
        maximum = maximum ?? 1.18
        return Math.round(value * root.barScale(screen, minimum, maximum) * root.fontScale)
    }
    function dp(value) {
        return Math.round(value * root.fontScale)
    }
    function effectiveDuration(value) {
        return Appearance.calcEffectiveDuration(value)
    }
    function applyBackgroundTransparency(col) {
        return ColorUtils.applyAlpha(col, 1 - root.backgroundTransparency)
    }
    function applyContentTransparency(col) {
        return ColorUtils.applyAlpha(col, 1 - root.contentTransparency)
    }
    function ensureMinOpacity(col, minAlpha) {
        const c = Qt.color(col)
        if (!c || c.valid === false)
            return col
        return Qt.rgba(c.r, c.g, c.b, Math.max(c.a, minAlpha))
    }
    lightColors: QtObject {
        id: lightColors
        property color bgPanelFooter: "#ECEDF1"
        property color bgPanelBody: "#F2F2F5"
        property color bgPanelSeparator: "#E0E1E6"
        property color bg0: "#F1F2F5"
        property color bg0Border: '#adadad'
        property color bg1: "#F7F7F7"
        property color bg1Base: "#F7F7F7"
        property color bg1Hover: "#F7F7F7"
        property color bg1Active: '#EFEFEF'
        property color bg1Border: '#d7d7d7'
        property color bg2: "#FBFBFB"
        property color bg2Base: "#FBFBFB"
        property color bg2Hover: '#ffffff'
        property color bg2Active: '#eeeeee'
        property color bg2Border: '#cdcdcd'
        property color subfg: "#5C5C5C"
        property color fg: "#000000"
        property color fg1: "#626262"
        property color inactiveIcon: "#C4C4C4"
        property color controlBgInactive: '#555458'
        property color controlBg: '#807F85'
        property color controlBgHover: '#57575B'
        property color controlFg: "#FFFFFF"
        property color accentUnfocused: "#848484"
        property color link: "#235CCF"
        property color inputBg: ColorUtils.transparentize(bg0, 0.4)
    }
    darkColors: QtObject {
        id: darkColors
        property color bgPanelFooter: "#1A1B1F"
        property color bgPanelBody: '#616161'
        property color bgPanelSeparator: "#16171A"
        property color bg0: "#17181C"
        property color bg0Border: "#3B3D44"
        property color bg1Base: "#25262B"
        property color bg1: "#a8a8a8"
        property color bg1Hover: "#b3b3b3"
        property color bg1Active: '#727272'
        property color bg1Border: '#bebebe'
        property color bg2Base: "#2D2E34"
        property color bg2: '#8a8a8a'
        property color bg2Hover: '#b1b1b1'
        property color bg2Active: '#919191'
        property color bg2Border: '#bdbdbd'
        property color subfg: "#CED1D7"
        property color fg: "#FFFFFF"
        property color fg1: "#D1D1D1"
        property color inactiveIcon: "#494949"
        property color controlBgInactive: "#CDCECF"
        property color controlBg: "#9B9B9B"
        property color controlBgHover: "#CFCED1"
        property color controlFg: "#454545"
        property color accentUnfocused: "#989898"
        property color link: "#A7C9FC"
        property color inputBg: ColorUtils.transparentize(darkColors.bg0, 0.5)
    }
    colors: QtObject {
        id: colors
        property color shadow: ColorUtils.transparentize('#08090C', root.dark ? 0.45 : 0.72)
        property color ambientShadow: ColorUtils.transparentize("#000000", 0.75)
        
        property color bgPanelFooterBase: root.useMaterial
            ? Appearance.colors.colLayer0
            : ColorUtils.transparentize(Lattice.taskbar, root.panelBackgroundTransparency)
        property color bgPanelFooter: root.useMaterial
            ? Appearance.colors.colLayer1
            : ColorUtils.transparentize(Lattice.taskbar, root.panelLayerTransparency)
        property color bgPanelBody: root.glassActive && root.useMaterial
            ? "transparent"
            : root.useMaterial
                ? Appearance.colors.colLayer2
                : ColorUtils.transparentize(
                    Lattice.panel,
                    root.panelLayerTransparency)
        property color bgPanelSeparator: root.glassActive && root.useMaterial
            ? (root.angelEverywhere ? Appearance.angel.colBorderSubtle ?? "transparent" : Appearance.colors.colBorderSubtle ?? "transparent")
            : root.useMaterial
                ? Appearance.colors.colOutlineVariant
                : ColorUtils.transparentize(
                    root.glassActive && root.dark ? root.darkColors.bg0Border : (root.dark ? root.darkColors.bgPanelSeparator : root.lightColors.bgPanelSeparator),
                    root.backgroundTransparency)
        property color bg0Opaque: root.editorialEverywhere ? Appearance.editorial.paper : root.useMaterial
            ? Appearance.m3colors.m3background
            : Qt.alpha(Lattice.canvas, 1)
        property color bg0: root.useMaterial
            ? Appearance.colors.colLayer0 
            : ColorUtils.transparentize(bg0Opaque, root.backgroundTransparency)
        property color bg0Border: root.glassActive && root.useMaterial
            ? (root.angelEverywhere ? Appearance.angel.colBorderSubtle ?? "transparent" : Appearance.colors.colBorderSubtle ?? "transparent")
            : root.useMaterial 
                ? Appearance.colors.colLayer0Border 
                : ColorUtils.transparentize(root.dark ? root.darkColors.bg0Border : root.lightColors.bg0Border, root.backgroundTransparency)
        property color bg1Base: root.useMaterial 
            ? Appearance.colors.colLayer1 
            : ColorUtils.transparentize(Lattice.panel, root.backgroundTransparency)
        property color bg1: root.useMaterial 
            ? Appearance.colors.colLayer1 
            : ColorUtils.transparentize(
                Lattice.panel,
                root.glassActive ? root.backgroundTransparency : root.contentTransparency)
        property color bg1Hover: root.useMaterial 
            ? Appearance.colors.colLayer1Hover 
            : ColorUtils.transparentize(
                Qt.tint(Lattice.panel, Lattice.subtleHover),
                root.glassActive ? root.backgroundTransparency : root.contentTransparency)
        property color bg1Active: root.useMaterial 
            ? Appearance.colors.colLayer1Active 
            : ColorUtils.transparentize(
                Qt.tint(Lattice.panel, Lattice.subtlePressed),
                root.glassActive ? root.backgroundTransparency : root.contentTransparency)
        property color bg1Border: root.glassActive && root.useMaterial
            ? (root.angelEverywhere ? Appearance.angel.colBorderSubtle ?? "transparent" : Appearance.colors.colBorderSubtle ?? "transparent")
            : root.useMaterial 
                ? Appearance.colors.colOutlineVariant 
                : ColorUtils.transparentize(
                    root.glassActive && root.dark ? root.darkColors.bg0Border : (root.dark ? root.darkColors.bg1Border : root.lightColors.bg1Border),
                    root.glassActive ? root.backgroundTransparency : root.contentTransparency)
        property color bg2Base: root.useMaterial 
            ? Appearance.colors.colLayer2 
            : ColorUtils.transparentize(Lattice.dialog, root.backgroundTransparency)
        property color bg2: root.useMaterial 
            ? Appearance.colors.colLayer2 
            : ColorUtils.transparentize(
                Lattice.dialog,
                root.glassActive ? root.backgroundTransparency : root.contentTransparency)
        property color bg2Hover: root.useMaterial 
            ? Appearance.colors.colLayer2Hover 
            : ColorUtils.transparentize(
                Qt.tint(Lattice.dialog, Lattice.subtleHover),
                root.glassActive ? root.backgroundTransparency : root.contentTransparency)
        property color bg2Active: root.useMaterial 
            ? Appearance.colors.colLayer2Active 
            : ColorUtils.transparentize(
                Qt.tint(Lattice.dialog, Lattice.subtlePressed),
                root.glassActive ? root.backgroundTransparency : root.contentTransparency)
        property color bg2Border: root.glassActive && root.useMaterial
            ? (root.angelEverywhere ? Appearance.angel.colBorderSubtle ?? "transparent" : Appearance.colors.colBorderSubtle ?? "transparent")
            : root.useMaterial 
                ? Appearance.colors.colOutlineVariant 
                : ColorUtils.transparentize(
                    root.glassActive && root.dark ? root.darkColors.bg0Border : (root.dark ? root.darkColors.bg2Border : root.lightColors.bg2Border),
                    root.glassActive ? root.backgroundTransparency : root.contentTransparency)
        property color interactiveSurface: root.glassActive && root.useMaterial
            ? root.ensureMinOpacity(root.angelEverywhere ? Appearance.angel.colGlassCard : Appearance.aurora.colSubSurface, 0.72)
            : bg1
        property color interactiveSurfaceHover: root.glassActive && root.useMaterial
            ? (root.angelEverywhere ? root.ensureMinOpacity(Appearance.angel.colGlassCardHover, 0.78) : Qt.tint(interactiveSurface, Appearance.aurora.colSubSurfaceHover))
            : bg2Hover
        property color interactiveSurfaceActive: root.glassActive && root.useMaterial
            ? (root.angelEverywhere ? root.ensureMinOpacity(Appearance.angel.colGlassCardActive, 0.84) : Qt.tint(interactiveSurface, Appearance.aurora.colSubSurfaceActive))
            : bg2Active
        property color popupSurface: root.glassActive && root.useMaterial
            ? root.ensureMinOpacity(root.angelEverywhere ? Appearance.angel.colGlassPopup : Appearance.aurora.colPopupSurface, 0.85)
            : bg2
        property color popupSurfaceHover: root.glassActive && root.useMaterial
            ? root.ensureMinOpacity(root.angelEverywhere ? Appearance.angel.colGlassPopupHover : Appearance.aurora.colPopupSurfaceHover, 0.88)
            : bg2Hover
        property color popupSurfaceActive: root.glassActive && root.useMaterial
            ? root.ensureMinOpacity(root.angelEverywhere ? Appearance.angel.colGlassPopupActive : Appearance.aurora.colPopupSurfaceActive, 0.92)
            : bg2Active
        property color tooltipSurface: root.glassActive && root.useMaterial
            ? root.ensureMinOpacity(root.angelEverywhere ? Appearance.angel.colGlassTooltip : Appearance.aurora.colTooltipSurface, 0.90)
            : bg2
        property color tooltipBorder: root.glassActive && root.useMaterial
            ? (root.angelEverywhere ? Appearance.angel.colBorderSubtle : Appearance.aurora.colTooltipBorder)
            : bg2Border
        property color subfg: root.useMaterial 
            ? Appearance.colors.colSubtext 
            : Lattice.textSecondary
        property color fg: root.useMaterial 
            ? Appearance.colors.colOnLayer0 
            : Lattice.text
        property color fg1: root.useMaterial 
            ? Appearance.colors.colOnLayer1 
            : Lattice.textSecondary
        property color inactiveIcon: root.useMaterial 
            ? Appearance.colors.colOnLayer1Inactive 
            : (root.dark ? root.darkColors.inactiveIcon : root.lightColors.inactiveIcon)
        property color controlBgInactive: root.useMaterial 
            ? Appearance.colors.colSecondaryContainer 
            : (root.dark ? root.darkColors.controlBgInactive : root.lightColors.controlBgInactive)
        property color controlBg: root.editorialEverywhere ? Appearance.editorial.accent : root.useMaterial
            ? Appearance.colors.colSecondary 
            : (root.dark ? root.darkColors.controlBg : root.lightColors.controlBg)
        property color controlBgHover: root.useMaterial 
            ? Appearance.colors.colSecondaryHover 
            : (root.dark ? root.darkColors.controlBgHover : root.lightColors.controlBgHover)
        property color controlFg: root.editorialEverywhere ? Appearance.editorial.accentInk : root.useMaterial
            ? Appearance.colors.colOnSecondary 
            : (root.dark ? root.darkColors.controlFg : root.lightColors.controlFg)
        property color inputBg: root.useMaterial 
            ? Appearance.colors.colLayer1 
            : Lattice.input
        property color link: root.useMaterial 
            ? Appearance.colors.colPrimary 
            : Lattice.accentText
        property color danger: Appearance.m3colors.m3error ?? "#C42B1C"
        property color dangerActive: Qt.darker(danger, 1.1)
        property color warning: Appearance.m3colors.m3tertiary ?? "#FF9900"
        property color accent: Lattice.accent
        property color accentHover: Lattice.accentHover
        property color accentActive: Lattice.accentPressed
        property color accentUnfocused: root.useMaterial 
            ? (root.glassActive ? colors.subfg : Appearance.colors.colOutline)
            : (root.dark ? root.darkColors.accentUnfocused : root.lightColors.accentUnfocused)
        property color accentFg: Lattice.accentInk
        property color selection: Lattice.accentQuiet
        property color selectionFg: Lattice.text
        property color rim: ColorUtils.applyAlpha("#FFFFFF", root.dark ? 0.09 : 0.75) // literal: light caught by the glass edge
        property color ring: ColorUtils.applyAlpha("#000000", root.dark ? 0.42 : 0.10) // literal: the hairline that separates glass from the wallpaper
        property color accentWash: ColorUtils.applyAlpha(accent, root.dark ? 0.16 : 0.12)
        property color accentWashHover: ColorUtils.applyAlpha(accent, root.dark ? 0.22 : 0.17)
    }

    radius: QtObject {
        id: radius
        property int none: 0
        property int small: Lattice.radiusSmall
        property int medium: Lattice.radiusControl
        property int large: Lattice.radiusPanel
        property int xLarge: Lattice.radiusPanel + Lattice.space2
        property int pill: 9999
    }

    settings: QtObject {
        readonly property int radiusSmall: Lattice.radiusSmall
        readonly property int radiusMedium: Lattice.radiusControl
        readonly property int radiusLarge: Lattice.radiusCard
        readonly property int radiusXLarge: Lattice.radiusPanel
        readonly property int panelPadding: Lattice.space5
        readonly property color ink: Lattice.text
        readonly property color stroke: Lattice.divider
        readonly property color strokeStrong: Lattice.strong
        readonly property color tile: Lattice.subtleHover
        readonly property color tileHover: Lattice.selected
        readonly property color tilePressed: Lattice.subtlePressed
        readonly property color card: Lattice.layer
        readonly property color cardHover: Lattice.layerHover
        readonly property color cardPressed: Lattice.layerPressed
        readonly property color wallpaperStandIn: Lattice.tone(Lattice.seed, 0.36)
        readonly property color cardStroke: Lattice.strokeCard
        readonly property color canvas: Qt.alpha(Lattice.canvas, 1)
        readonly property color pane: canvas
        readonly property int addressBar: Lattice.s(36)
        readonly property int navItemHeight: Lattice.s(36)
        readonly property int cardMinHeight: Lattice.s(48)
        readonly property int cardItemMinHeight: Lattice.s(48)
        readonly property int cardPadding: Lattice.space5
        readonly property int cardSpacing: Lattice.space2
        readonly property int cardIconSize: Lattice.s(20)
        readonly property int caption: Lattice.caption
        readonly property int body: Lattice.body
        readonly property int subtitle: Lattice.subtitle
        readonly property int title: Lattice.title
        readonly property int display: Lattice.titleLarge
    }

    font: QtObject {
        id: font
        property QtObject family: QtObject {
            readonly property string ui: root.fontFamily
            readonly property string monospace: "JetBrainsMono Nerd Font"
        }
        property QtObject variableAxes: QtObject {
            property var ui: ({
                "wdth": 25
            })
        }
        property QtObject weight: QtObject {
            property int thin: Font.Normal
            property int regular: Font.Medium
            property int strong: Font.DemiBold
            property int stronger: (Font.DemiBold + 2*Font.Bold) / 3
            property int strongest: Font.Bold
        }
        property QtObject pixelSize: QtObject {
            property real tiny: Math.round(9 * root.fontScale)
            property real small: Lattice.caption
            property real normal: Lattice.body
            property real large: Lattice.s(15)
            property real larger: Lattice.s(16)
            property real xlarger: Lattice.bodyLarge
        }
    }

    transition: QtObject {
        id: transition

        readonly property bool enabled: Appearance.animationsEnabled
        
        property int velocity: 850

        property QtObject easing: QtObject {
            property QtObject bezierCurve: QtObject {
                readonly property list<real> easeInOut: [0.42, 0.00, 0.58, 1.00, 1, 1]
                readonly property list<real> easeIn: [0.42, 0.0, 1.0, 1.0, 1, 1]
                readonly property list<real> easeOut: [0.0, 0.0, 0.58, 1.0, 1, 1]
                
                readonly property list<real> decelerate: [0.0, 0.0, 0.0, 1.0, 1, 1]      // Fast start, smooth stop (entries)
                readonly property list<real> accelerate: [0.7, 0.0, 1.0, 0.5, 1, 1]      // Smooth start, fast end (exits)
                readonly property list<real> standard: [0.4, 0.0, 0.2, 1.0, 1, 1]        // Balanced movement (Win11)
                readonly property list<real> emphasize: [0.0, 0.0, 0.2, 1.0, 1, 1]       // Dramatic deceleration
                readonly property list<real> spring: [0.175, 0.885, 0.32, 1.075, 1, 1]   // Subtle overshoot
                
                readonly property list<real> popIn: [0.0, 0.0, 0.0, 1.0, 1, 1]           // Pop-in effect for menus/tooltips
                readonly property list<real> popOut: [0.5, 0.0, 1.0, 0.5, 1, 1]          // Quick pop-out
                readonly property list<real> bounce: [0.34, 1.56, 0.64, 1.0, 1, 1]       // Playful bounce
                readonly property list<real> smooth: [0.25, 0.1, 0.25, 1.0, 1, 1]        // Very smooth, natural
                readonly property list<real> arrive: [0.05, 0.7, 0.1, 1.0, 1, 1]
                readonly property list<real> leave: [0.3, 0.0, 0.8, 0.15, 1, 1]
                readonly property list<real> glide: [0.2, 0.0, 0.0, 1.0, 1, 1]
            }
        }
        
        property QtObject duration: QtObject {
            readonly property int instant: 0
            readonly property int ultraFast: 67      // ~4 frames at 60fps
            readonly property int fast: Lattice.quick
            readonly property int normal: Lattice.brisk
            readonly property int medium: Lattice.brisk
            readonly property int slow: 300
            readonly property int panel: Lattice.calm
            readonly property int leave: Lattice.brisk
            readonly property int overlay: 300
            readonly property int page: Lattice.brisk
            readonly property int chromeHover: 90
            readonly property int chromePress: 120
            readonly property int chromeRelease: 170
            readonly property int chromeMove: 170
            readonly property int chromePanel: 220
        }

        property Component color: Component {
            ColorAnimation {
                duration: transition.enabled ? 70 : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.standard
            }
        }

        property Component opacity: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.normal : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.standard
            }
        }

        property Component resize: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.standard
            }
        }

        property Component enter: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.panel : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.decelerate
            }
        }

        property Component exit: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.accelerate
            }
        }

        property Component move: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.standard
            }
        }

        property Component rotate: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.standard
            }
        }

        property Component anchor: Component {
            AnchorAnimation {
                duration: transition.enabled ? transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.standard
            }
        }

        property Component longMovement: Component {
            NumberAnimation {
                duration: transition.enabled ? 800 : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.emphasize
            }
        }

        property Component scroll: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.slow : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.decelerate
            }
        }

        property Component panelSlide: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.panel : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.decelerate
            }
        }
        
        property Component panelScale: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.panel : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.spring
            }
        }
        
        property Component panelFade: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.standard
            }
        }
        
        property Component overlayFade: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.overlay : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.decelerate
            }
        }

        property Component itemEnter: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.medium : 0
                easing.type: Easing.OutBack
                easing.overshoot: 0.3
            }
        }
        
        property Component hover: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.normal : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.standard
            }
        }
        
        property Component press: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.fast : 0
                easing.type: Easing.OutQuad
            }
        }

        property Component menuReveal: Component {
            ParallelAnimation {
                NumberAnimation {
                    property: "opacity"
                    duration: transition.enabled ? transition.duration.normal : 0
                    easing.type: Easing.OutQuad
                }
                NumberAnimation {
                    property: "scale"
                    duration: transition.enabled ? transition.duration.medium : 0
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: transition.easing.bezierCurve.popIn
                }
            }
        }
        
        property Component buttonPress: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.ultraFast : 0
                easing.type: Easing.OutQuad
            }
        }
        
        property Component smoothValue: Component {
            NumberAnimation {
                duration: transition.enabled ? transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.smooth
            }
        }
        
        property Component listItem: Component {
            SequentialAnimation {
                PauseAnimation { duration: 0 }  // Will be set by staggerDelay
                ParallelAnimation {
                    NumberAnimation {
                        property: "opacity"
                        from: 0; to: 1
                        duration: transition.enabled ? transition.duration.normal : 0
                        easing.type: Easing.OutQuad
                    }
                    NumberAnimation {
                        property: "y"
                        from: 8
                        duration: transition.enabled ? transition.duration.medium : 0
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: transition.easing.bezierCurve.decelerate
                    }
                }
            }
        }

        function staggerDelay(index: int, baseDelay: int): int {
            if (!enabled) return 0
            return Math.min(index * baseDelay, 400)  // Cap at 400ms
        }
        
        function durationForDistance(distance: real, minDuration: int, maxDuration: int): int {
            if (!enabled) return 0
            const normalized = Math.min(Math.abs(distance) / 200, 1)
            return minDuration + (maxDuration - minDuration) * normalized
        }
    }
}
