pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi
import "."
import "../config"

// Ryoku adapter for upstream services/Theme.qml. Upstream reads a generated
// quickshell.json (accent, border, font) from its theme scripts; here every
// colour role comes from Ryoku's palette bridge (StylePalette), so HakuSpace
// follows Ryoku's colours or the wallpaper, light or dark, live. Shape and
// typography follow Settings > Appearance > Style: Ryoku style uses Lithic's
// cuts and font, Subshell design keeps HakuSpace's authored radii and font.
// Every geometry token below the palette is upstream's, unchanged. Only
// Ryoku.Ui is imported, so the lock screen can use this in Ryoku's lock process.
QtObject {
    id: root

    readonly property var roles: RyokuUi.StylePalette.roles
    function role(key, base) {
        var value = root.roles ? root.roles[key] : undefined
        return value === undefined ? base : value
    }
    readonly property bool useSubshellDesign: ((RyokuUi.ShellSettings.data || {}).theme || {}).subshellDesign === "original"
    function designRadius(authored, cut) {
        return root.useSubshellDesign ? authored : RyokuUi.StylePalette.cornerRadius(cut, 100000, 100000)
    }

    // Light/dark is Ryoku's; HakuSpace's own colorMode preference is not used.
    readonly property bool isLight: !RyokuUi.StylePalette.dark
    readonly property string colorMode: isLight ? "light" : "dark"

    // Tray reload signaling across theme mode switches
    signal trayReloadRequested()
    property int trayGeneration: 0
    property string lastAppliedTrayMode: ""

    function reloadTray(force) {
        if (!force && lastAppliedTrayMode === colorMode) return
        trayModeTimer.stop()
        lastAppliedTrayMode = colorMode
        trayGeneration++
        trayReloadRequested()
    }

    property Timer trayModeTimer: Timer {
        interval: 650
        repeat: false
        onTriggered: root.reloadTray(true)
    }

    onColorModeChanged: {
        if (colorMode !== lastAppliedTrayMode) {
            trayModeTimer.restart()
        }
    }

    Component.onCompleted: {
        lastAppliedTrayMode = colorMode
    }

    // HakuSpace is monochrome plus one accent: its text and icons wear the
    // accent, which is Ryoku's primary role. Surface tone picks a tonal level.
    readonly property color accent: role("primary", isLight ? Design.defaultAccentLight : Design.defaultAccentDark)
    readonly property string accentSeed: accent.toString()
    readonly property color accentDark: accent
    readonly property color accentLight: accent
    // HakuMenu's Theme tab draws its layout track on `panel` in light mode.
    readonly property color panel: surface
    readonly property color surface: ShellSettingsStore.surfaceTone === "ink" ? role("surfaceContainerLowest", isLight ? Design.surfaceInkLight : Design.surfaceInkDark)
                                      : ShellSettingsStore.surfaceTone === "soft" ? role("surfaceContainer", isLight ? Design.surfaceSoftLight : Design.surfaceSoftDark)
                                      : role("surface", isLight ? Design.surfaceDefaultLight : Design.surfaceDefaultDark)
    readonly property color onAccentColor: role("onPrimary", isLight ? Design.onAccentLight : Design.onAccentDark)
    readonly property color onAccentMuted: Qt.alpha(onAccentColor, Design.onAccentMutedOpacity)
    readonly property color fg: accent
    readonly property color fgDim: Qt.alpha(accent, Design.fgDimOpacity)
    readonly property color fgDescription: role("onSurfaceVariant", isLight ? Design.fgDescriptionLight : Qt.hsla(0, 0, root.fgDim.hslLightness, 1))
    readonly property color ink: role("onSurface", isLight ? Design.overlayInkLight : Design.overlayInkDark)
    readonly property color fgMuted: Qt.alpha(ink, isLight ? Design.fgMutedLight.a : Design.fgMutedDark.a)
    readonly property color border: role("outlineVariant", Design.defaultBorder)
    readonly property color surfaceHi: accent
    readonly property color hoverMuted: ShellSettingsStore.surfaceTone === "ink" ? role("surfaceContainerLow", isLight ? Design.hoverInkLight : Design.hoverInkDark)
                                         : ShellSettingsStore.surfaceTone === "soft" ? role("surfaceContainerHighest", isLight ? Design.hoverSoftLight : Design.hoverSoftDark)
                                         : role("surfaceContainerHigh", isLight ? Design.hoverDefaultLight : Design.hoverDefaultDark)
    // Neutral overlays reverse polarity with the surface.
    readonly property color overlayInk: ink
    readonly property color scrollbarIdle: Qt.alpha(overlayInk, Design.scrollbarIdleOpacity)
    readonly property color scrollbarHover: Qt.alpha(overlayInk, Design.scrollbarHoverOpacity)
    readonly property color guideNavigation: isLight ? Design.guideNavigationLight : Design.guideNavigationDark
    readonly property color guideActions: isLight ? Design.guideActionsLight : Design.guideActionsDark
    readonly property color guideEditing: isLight ? Design.guideEditingLight : Design.guideEditingDark
    readonly property color guideReading: isLight ? Design.guideReadingLight : Design.guideReadingDark

    // Preserve dark-mode surface relationships while reversing their light-mode polarity.
    function surfaceHighlight(factor) {
        return isLight ? Qt.darker(hoverMuted, factor) : Qt.lighter(hoverMuted, factor)
    }
    function surfaceSubtle(factor) {
        return isLight ? Qt.lighter(hoverMuted, factor) : Qt.darker(hoverMuted, factor)
    }
    // Status colors retain readable text contrast on light surfaces.
    readonly property color danger: role("error", isLight ? Design.dangerLight : Design.dangerDark)
    readonly property color dangerFill: role("error", isLight ? Design.dangerFillLight : Design.dangerFillDark)
    readonly property color warning: isLight ? Design.warningLight : Design.warningDark
    readonly property color success: isLight ? Design.successLight : Design.successDark
    // Shared timing and foreground for the shell-mode wipe.
    readonly property color shellTransitionBlack: Design.shellTransitionBlack
    readonly property int shellTransitionAccentDuration: Motion.shellTransitionAccentDuration
    readonly property int shellTransitionBlackDuration: Motion.shellTransitionBlackDuration
    readonly property int shellTransitionBlackDelay: Motion.shellTransitionBlackDelay
    readonly property int shellTransitionHoldDuration: Motion.shellTransitionHoldDuration
    readonly property color workspaceDot: isLight ? Design.workspaceDotLight : Design.workspaceDotDark
    
    // Preserve the generated baseline with one shell-owned radius family.
    readonly property int authoredRadius: Math.round(ShellSettingsStore.baseRadius * Design.radiusFactor)
    readonly property int radius: Math.round(designRadius(authoredRadius, RyokuUi.StylePalette.cuts.small))
    readonly property int largeRadius: Math.round(designRadius(authoredRadius * Design.largeRadiusFactor, RyokuUi.StylePalette.cuts.mid))
    readonly property int hugRadius: Math.round(designRadius(authoredRadius * Design.hugRadiusFactor, RyokuUi.StylePalette.cuts.large))
    readonly property int giantRadius: Math.round(designRadius(authoredRadius * Design.giantRadiusFactor, RyokuUi.StylePalette.cuts.large * 2))
    property int borderWidth: Design.defaultBorderWidth
    property int gap: Design.defaultGap
    property int pad: Design.defaultPad
    // Comfortable metrics for floating panels, text cards and their controls.
    readonly property int spaceXs: Design.spaceXs
    readonly property int spaceSm: Design.spaceSm
    readonly property int spaceMd: Design.spaceMd
    readonly property int spaceLg: Design.spaceLg
    readonly property int spaceXl: Design.spaceXl
    readonly property int panelPadding: Design.panelPadding
    readonly property int cardPadding: Design.cardPadding
    readonly property int controlHeight: Design.controlHeight
    readonly property int comfortableControlHeight: Design.comfortableControlHeight
    readonly property int sectionGap: Design.sectionGap
    
    // Upstream's theme default is a monospace family; Ryoku style uses Ryoku's UI font.
    readonly property string font: useSubshellDesign ? ShellSettingsStore.fontFamily : RyokuUi.Tokens.ui
    readonly property string fontFamily: font
    // Keep Nerd Font glyphs independent of the user's text font.
    readonly property string iconFontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: ShellSettingsStore.fontSize
    readonly property int topBarTopPadding: Design.topBarTopPadding
    readonly property real topBarContentHeight: Math.max(Design.topBarMinContentHeight, fontSize * Design.topBarFontHeightFactor) + topBarTopPadding
    readonly property int topBarBottomPadding: Design.topBarBottomPadding
    readonly property real topBarHeight: topBarContentHeight + topBarBottomPadding
    readonly property real levelOsdWidth: Math.max(Design.levelOsdMinWidth, fontSize * Design.levelOsdFontWidthFactor)
    readonly property int levelOsdPadding: Design.levelOsdPadding
    readonly property real levelOsdHeight: Math.max(Design.levelOsdMinHeight, fontSize * Design.levelOsdFontHeightFactor + 2 * (levelOsdPadding + gap))
    readonly property int hakuMenuTopPadding: Design.hakuMenuTopPadding
    readonly property int hakuMenuBottomPadding: Design.hakuMenuBottomPadding
    readonly property int hakuMenuLeftPadding: Design.hakuMenuLeftPadding
    readonly property int hakuMenuRightPadding: Design.hakuMenuRightPadding
    readonly property int hakuMenuPadding: Design.hakuMenuBottomPadding
    readonly property real hakuMenuWidthRatio: Design.hakuMenuWidthRatio
    readonly property real hakuMenuGeneralWidthRatio: Design.hakuMenuGeneralWidthRatio
    readonly property real hakuMenuThemeWidthRatio: Design.hakuMenuThemeWidthRatio
    readonly property real hakuMenuMaxWidthRatio: Design.hakuMenuMaxWidthRatio
    readonly property real hakuMenuHeightRatio: Design.hakuMenuHeightRatio
    readonly property real taskManagerMiniWidthRatio: Design.taskManagerMiniWidthRatio
    readonly property real taskManagerMiniHeightRatio: Design.taskManagerMiniHeightRatio
    readonly property real taskManagerMiniLeftColumnRatio: Design.taskManagerMiniLeftColumnRatio
    readonly property real taskMetricPillHeight: Math.round(fontSize * Design.taskMetricPillHeightFactor)
    readonly property int taskMetricPillPaddingX: Design.taskMetricPillPaddingX
    readonly property real taskMetricPillIconFactor: Design.taskMetricPillIconFactor
    readonly property real taskMetricPillValueFactor: Design.taskMetricPillValueFactor
    readonly property real hakuMenuMinWidth: Design.hakuMenuMinWidth
    readonly property real hakuMenuMinHeight: Design.hakuMenuMinHeight
    readonly property real hakuMenuHoverScaleDelta: ShellSettingsStore.hakuMenuHoverScaleDelta
    readonly property real dashboardWidth: Design.dashboardWidth
    readonly property real dashboardHeight: Design.dashboardHeight
    readonly property int actionLayerPadding: Design.actionLayerPadding
    readonly property int actionLayerSectionSpacing: Design.actionLayerSectionSpacing
    readonly property int actionLayerListSpacing: Design.actionLayerListSpacing
    readonly property int actionLayerButtonHeight: Design.actionLayerButtonHeight
    readonly property real actionLayerRowHeight: Math.max(actionLayerButtonHeight, fontSize * 3.4)
    readonly property int actionLayerButtonPaddingX: Design.actionLayerButtonPaddingX
    readonly property int actionLayerButtonSpacing: Design.actionLayerButtonSpacing
    readonly property int actionLayerIconOffset: Design.actionLayerIconOffset
    readonly property int actionLayerHeaderIconOffset: Design.actionLayerHeaderIconOffset
    readonly property real actionLayerOptionWidthRatio: Design.actionLayerOptionWidthRatio
    readonly property real actionLayerOptionMinWidth: Design.actionLayerOptionMinWidth
    readonly property real actionLayerOptionMaxWidth: Design.actionLayerOptionMaxWidth
    readonly property real actionLayerOptionHeightRatio: Design.actionLayerOptionHeightRatio
    readonly property real actionLayerOptionMinHeight: Design.actionLayerOptionMinHeight
    readonly property real actionLayerOptionMaxHeight: Design.actionLayerOptionMaxHeight
    readonly property real actionLayerEmojiWidthRatio: Design.actionLayerEmojiWidthRatio
    readonly property real actionLayerEmojiMinWidth: Design.actionLayerEmojiMinWidth
    readonly property real actionLayerEmojiMaxWidth: Design.actionLayerEmojiMaxWidth
    readonly property real actionLayerEmojiHeightRatio: Design.actionLayerEmojiHeightRatio
    readonly property real actionLayerEmojiMinHeight: Design.actionLayerEmojiMinHeight
    readonly property real actionLayerEmojiMaxHeight: Design.actionLayerEmojiMaxHeight
    readonly property real actionLayerExitWidthRatio: Design.actionLayerExitWidthRatio
    readonly property real actionLayerExitMinWidth: Design.actionLayerExitMinWidth
    readonly property real actionLayerExitMaxWidth: Design.actionLayerExitMaxWidth
    readonly property real actionLayerExitHeightRatio: Design.actionLayerExitHeightRatio
    readonly property real actionLayerExitMinHeight: Design.actionLayerExitMinHeight
    readonly property real actionLayerExitMaxHeight: Design.actionLayerExitMaxHeight
    readonly property int actionLayerExitHeaderHeight: Design.actionLayerExitHeaderHeight
    readonly property real actionLayerExitRowHeight: Math.max(Design.actionLayerExitRowHeight, fontSize * 3.1)
    readonly property int actionLayerExitButtonMinWidth: Design.actionLayerExitButtonMinWidth
    readonly property real actionLayerPowerWidthRatio: Design.actionLayerPowerWidthRatio
    readonly property real actionLayerPowerMinWidth: Design.actionLayerPowerMinWidth
    readonly property real actionLayerPowerMaxWidth: Design.actionLayerPowerMaxWidth
    readonly property real actionLayerPowerHeight: Design.actionLayerPowerHeight
    readonly property real actionLayerPowerVerticalWidth: Design.actionLayerPowerVerticalWidth
    readonly property real actionLayerPowerVerticalHeight: Design.actionLayerPowerVerticalHeight
    readonly property int actionLayerPowerSpacing: Design.actionLayerPowerSpacing
    readonly property int actionLayerPowerTileSpacing: Design.actionLayerPowerTileSpacing
    readonly property real actionLayerPowerIconFactor: Design.actionLayerPowerIconFactor
}
