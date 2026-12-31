pragma ComponentBehavior: Bound

import inir
import QtQuick
import Quickshell
import Quickshell.Wayland
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions as CF
import inir.modules.ii.settings

// Material Settings inside the shell: a window over a dimmed desktop, the panel and the desktop live behind it so a
// change shows as it is made. SettingsChrome draws everything in it.
Scope {
    id: root

    property bool settingsOpen: GlobalStates.settingsOverlayOpen ?? false
    // keep the layer a moment after closing so the scrim fades instead of cutting
    property bool _closing: false
    onSettingsOpenChanged: {
        root._closing = !root.settingsOpen
        if (root._closing)
            closeTimer.restart()
    }
    Timer {
        id: closeTimer
        interval: Appearance.animation.elementMoveFast.duration + 40
        onTriggered: root._closing = false
    }

    Loader {
        id: panelLoader
        active: root.settingsOpen || root._closing

        sourceComponent: PanelWindow {
            id: panel
            visible: root.settingsOpen || root._closing
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:settingsOverlay"
            // a native file dialog has to come above it
            WlrLayershell.layer: GlobalStates.settingsNativeDialogOpen ? WlrLayer.Bottom : WlrLayer.Overlay
            WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen ? WlrKeyboardFocus.None : root.settingsOpen && !GlobalStates.regionSelectorOpen && !GlobalStates.settingsNativeDialogOpen
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            color: "transparent"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            readonly property var look: Config.options?.material?.settingsUi?.overlayAppearance ?? ({})
            readonly property real bgOpacity: Math.max(0.6, panel.look.backgroundOpacity ?? 1.0)
            // Compositor blur (Settings › Effects › Panels): Niri blurs the desktop behind the scrim, or behind the
            // card alone, instead of a blurred copy of the wallpaper. Regalia keeps its own plate.
            readonly property bool nativeBlur: Appearance.effectsEnabled && !Appearance.regaliaEverywhere
                && Appearance.useCompositorBlur("panels", Appearance.blurTopology.roundedRectangle)
            readonly property bool backdropWanted: (panel.look.backdropBlur ?? 0) > 0 && Appearance.effectsEnabled
            readonly property real glassTransparency: {
                const base = Appearance.angelEverywhere ? Appearance.angel.panelTransparentize : Appearance.aurora.overlayTransparentize
                return base + (1 - base) * (1 - panel.bgOpacity)
            }

            Item { id: noBlur; width: 0; height: 0 }
            property Region nativeBlurRegion: Region {
                Region {
                    readonly property bool shown: panel.nativeBlur && panel.backdropWanted && root.settingsOpen
                    width: shown ? panel.width : 0
                    height: shown ? panel.height : 0
                }
                SurfaceBlurRegion {
                    plate: card
                    active: panel.nativeBlur && root.settingsOpen && card.color.a < 0.999
                }
            }
            BackgroundEffect.blurRegion: CompositorService.blurRegions && panel.nativeBlur ? nativeBlurRegion : null

            // Blurred desktop behind the scrim (Settings › Modules › Settings UI).
            Loader {
                anchors.fill: parent
                active: panel.backdropWanted && !panel.nativeBlur
                visible: active && root.settingsOpen
                sourceComponent: GlassBackground {
                    radius: 0
                    liquid: false
                    forceBackdrop: true
                    blurStrength: (panel.look.backdropBlur ?? 0) / 100
                    screenWidth: panel.width
                    screenHeight: panel.height
                    fallbackColor: "transparent"
                    auroraTransparency: 0.35
                }
            }

            Rectangle {
                anchors.fill: parent
                color: Appearance.colors.colScrim
                opacity: root.settingsOpen
                    ? Math.max((panel.look.scrimDim ?? 35) / 100,
                        Appearance.umbrielNativeGlass && panel.nativeBlur && panel.backdropWanted ? 0.04 : 0)
                    : 0
                visible: opacity > 0
                Behavior on opacity {
                    enabled: Appearance.animationsEnabled
                    NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
                }
            }
            // its own sibling: a fully clear scrim (dim 0) still closes on a click outside
            MouseArea {
                anchors.fill: parent
                visible: root.settingsOpen
                enabled: !GlobalStates.settingsNativeDialogOpen
                onClicked: GlobalStates.settingsOverlayOpen = false
            }

            CompositorFocusGrab {
                id: grab
                windows: [panel]
                active: false
                onCleared: () => {
                    if (!active && !GlobalStates.settingsNativeDialogOpen)
                        GlobalStates.settingsOverlayOpen = false
                }
            }
            Timer {
                id: grabTimer
                interval: 100
                onTriggered: grab.active = root.settingsOpen && !GlobalStates.settingsNativeDialogOpen
            }
            Connections {
                target: GlobalStates
                function onSettingsOverlayOpenChanged() {
                    grabTimer.restart()
                    if (GlobalStates.settingsOverlayOpen) {
                        chrome.forceActiveFocus()
                        root.applyRequestedNavigation()
                    }
                }
                function onSettingsNativeDialogOpenChanged() { grabTimer.restart() }
                function onSettingsOverlayRequestedPageChanged() { root.applyRequestedNavigation() }
                function onSettingsOverlayRequestedSectionChanged() { root.applyRequestedNavigation() }
            }

            // beside the card, never inside it: a child shadow painted ~30 % black over the card's own fill
            StyledRectangularShadow {
                target: card
                opacity: card.opacity
                visible: card.visible && !SettingsMaterialPreset.glass
            }

            Rectangle {
                id: card
                anchors.centerIn: parent
                // Clear of the bar and the dock on every edge (on a 768 px laptop the card covered the clock and sat
                // under the dock), and fixed: resizing the bar from this card never moves it under the pointer.
                readonly property int safeEdge: 68
                width: Math.min(panel.width - 2 * safeEdge, Math.round(1320 * Appearance.fontSizeScale))
                height: Math.min(panel.height - 2 * safeEdge, Math.round(900 * Appearance.fontSizeScale))
                radius: SettingsMaterialPreset.windowRadius
                color: Appearance.regaliaEverywhere ? "transparent"
                    : SettingsMaterialPreset.glass ? (panel.nativeBlur
                        ? CF.ColorUtils.transparentize(Appearance.colors.colLayer0Base, panel.glassTransparency) : "transparent")
                    : Appearance.glassTint(CF.ColorUtils.applyAlpha(SettingsMaterialPreset.windowColor, panel.bgOpacity), panel.nativeBlur)
                // glass needs a lit rim to read as a pane over a dimmed desktop, not a patch of it
                border.width: Appearance.inirEverywhere || Appearance.angelEverywhere || Appearance.zzzEverywhere || ((SettingsMaterialPreset.glass || panel.nativeBlur) && !Appearance.liquidEverywhere) ? 1 : 0
                border.color: Appearance.angelEverywhere ? Appearance.angel.colPanelBorder
                    : Appearance.zzzEverywhere ? Appearance.zzz.hairline
                    : Appearance.inirEverywhere ? Appearance.inir.colBorder
                    : SettingsMaterialPreset.glass ? CF.ColorUtils.transparentize(Appearance.colors.colOnSurface, SettingsMaterialPreset.dark ? 0.86 : 0.7)
                    : Appearance.glassBorder("transparent", panel.nativeBlur)
                opacity: root.settingsOpen ? 1 : 0
                visible: opacity > 0
                clip: true

                RegaliaPlate {
                    anchors.fill: parent
                    z: -1
                    visible: Appearance.regaliaEverywhere
                    fillColor: CF.ColorUtils.applyAlpha(Appearance.regalia.bg0, panel.bgOpacity)
                    radius: card.radius
                    inset: Appearance.regalia.panelInset
                    elevated: true
                    glassEnabled: true
                    glassScreenX: card.x
                    glassScreenY: card.y
                }

                // aurora and angel: the wallpaper, blurred and tinted, is the window
                GlassBackground {
                    anchors.fill: parent
                    z: -1
                    visible: SettingsMaterialPreset.glass && !panel.nativeBlur
                    screenX: card.x
                    screenY: card.y
                    screenWidth: panel.width
                    screenHeight: panel.height
                    // GameMode turns the blur off: an opaque window, never a vanished one
                    fallbackColor: Appearance.effectsEnabled ? "transparent" : Appearance.colors.colLayer0Base
                    auroraTransparency: panel.glassTransparency
                    radius: card.radius
                }

                // clicks inside never reach the scrim
                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse => mouse.accepted = true
                }

                SettingsChrome {
                    id: chrome
                    anchors.fill: parent
                    focus: true
                    active: root.settingsOpen
                    onCloseRequested: GlobalStates.settingsOverlayOpen = false
                    onWindowRequested: page => CF.ShellExec.ipc("settings", "openWindowAt", [String(page)])
                    onCurrentPageChanged: GlobalStates.settingsOverlayCurrentPage = chrome.currentPage
                    Component.onCompleted: {
                        root.chrome = chrome
                        root.applyRequestedNavigation()
                        root.applyDevDestination()
                    }
                    Component.onDestruction: if (root.chrome === chrome) root.chrome = null
                }
            }
        }
    }

    property Item chrome: null

    function applyRequestedNavigation(): void {
        if (!root.settingsOpen || !root.chrome)
            return
        const page = GlobalStates.settingsOverlayRequestedPage ?? -1
        const section = String(GlobalStates.settingsOverlayRequestedSection ?? "")
        if (page < 0 && section.length === 0)
            return
        GlobalStates.settingsOverlayRequestedPage = -1
        GlobalStates.settingsOverlayRequestedSection = ""
        root.chrome.openPage(page, section)
    }

    function applyDevDestination(): void {
        if (!root.chrome || !DevNavigation.currentDestination.startsWith("settings/"))
            return
        const key = DevNavigation.currentDestination.substring("settings/".length)
        const index = SettingsPageRegistry.pages.findIndex(page => page.key === key)
        if (index >= 0)
            root.chrome.openPage(index, "")
    }
    Connections {
        target: DevNavigation
        function onCurrentDestinationChanged(): void { root.applyDevDestination() }
    }
    // another family's pages have other numbers
    Connections {
        target: Config.options ?? null
        function onPanelFamilyChanged() {
            if (root.chrome)
                root.chrome.currentPage = 0
        }
    }
}
