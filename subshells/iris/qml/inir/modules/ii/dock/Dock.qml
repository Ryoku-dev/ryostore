pragma ComponentBehavior: Bound

import inir
import inir.services
import inir.modules.common
import inir.modules.common.models
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.modules.ii.frame
import inir.modules.common.functions
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects as GE
import Quickshell.Io
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import inir.modules.ii.pill
import inir.modules.common.pill

Scope {
    id: root
    // pinnedOnStartup pins the dock for the whole session, which conflicts
    // with hover-reveal (a pinned dock can never hide). Let hover-reveal win
    // so the dock actually hides when the user asks it to; pinnedOnStartup
    // only applies when reveal mode is "Empty workspace".
    property bool pinned: (Config.options?.material?.dock?.pinnedOnStartup ?? false)
        && !(Config.options?.material?.dock?.hoverToReveal ?? false)
    readonly property bool framed: MaterialFrame.active
    readonly property string position: MaterialFrame.dockEdge
    readonly property string dockStyle: MaterialFrame.dockStyle
    readonly property bool isVertical: root.position === "left" || root.position === "right"
    readonly property bool isTop: root.position === "top"
    readonly property bool isLeft: root.position === "left"
    readonly property bool isPillStyle:   root.dockStyle === "pill"
    readonly property bool isMacosStyle:  root.dockStyle === "macos"
    readonly property bool isIslandStyle: root.dockStyle === "island"
    readonly property bool isM3Style:     root.dockStyle === "m3"
    // The M3 shelf keeps its own opaque face under every style but Liquid: there it is a lens like the rest.
    readonly property bool m3Face:        root.isM3Style && (root.framed || !Appearance.liquidEverywhere)
    readonly property bool isNotchStyle:  root.dockStyle === "notch"
    readonly property bool isPanelStyle:  root.dockStyle === "panel"
    // Island is a complete Ricelin material. Pill and macOS are layout modes
    // that still inherit the selected global worldview (except ZZZ, whose shelf
    // intentionally wins as before).
    readonly property string surfaceDialect: Appearance.surfaceDialectFor(
        root.framed ? "material" : root.isIslandStyle ? "island" : "")
    readonly property bool zzzEverywhere: !root.isM3Style && !root.isNotchStyle && root.surfaceDialect === "zzz"
    readonly property bool regaliaEverywhere: !root.isM3Style && !root.isNotchStyle && root.surfaceDialect === "regalia"

    // Track bar position to force dock recreation when bar changes
    readonly property bool barIsVertical: Config.options?.material?.bar?.vertical ?? false
    // Key to force panel recreation when dock OR bar position changes
    property string _positionKey: `${root.position}_${barIsVertical}_${Config.options?.material?.bar?.bottom ?? false}`

    Variants {
        model: {
            const screens = Quickshell.screens;
            const list = Config.options?.material?.dock?.screenList ?? [];
            const ready = screens.filter(screen => MaterialFrame.readyOn(screen?.name ?? ""));
            if (!list || list.length === 0)
                return ready;
            const matchedScreens = screens.filter(screen => {
                const screenName = screen?.name ?? "";
                return screenName.length > 0 && list.includes(screenName);
            });
            // Fallback safety: stale monitor names (e.g. output re-enumeration after VRR changes)
            // should never hide the dock on every screen.
            return matchedScreens.length > 0 ? matchedScreens.filter(screen => ready.includes(screen)) : ready;
        }

        Loader {
            id: panelLoader
            required property var modelData
            active: true

            // Recrear cuando cambie la posición del dock o de la barra
            property string posKey: root._positionKey
            onPosKeyChanged: {
                active = false
                reloadTimer.start()
            }

            Timer {
                id: reloadTimer
                interval: 50
                onTriggered: panelLoader.active = true
            }

            sourceComponent: PanelWindow {
                id: dockRoot
                screen: panelLoader.modelData
                // Arranging: it slides away over its edge (recede) and is kept, never rebuilt.
                visible: !GlobalStates.screenLocked && !(CompositorService.isJay
                    && GameMode.hasFullscreenOnOutput(dockRoot.screen?.name ?? ""))

                // Shows on a rest at the edge, not on a pass; stays a moment after the pointer slips off.
                EdgeReveal {
                    id: dockEdge
                    hovered: (Config.options?.material?.dock?.hoverToReveal ?? false) && dockMouseArea.containsMouse
                }
                property bool reveal: !GlobalStates.coverflowSelectorOpen
                    && !(GlobalStates.wallpaperLauncherOpen && root.position === "bottom")
                    && GlobalStates.shellEntryReady
                    && (ShellEditSession.active || root.pinned
                        || dockEdge.revealed
                        || (dockApps?.requestDockShow || dockAppsVertical?.requestDockShow)
                        || (Config.options?.material?.dock?.showOnDesktop !== false
                            && (CompositorService.isJay
                                ? CompositorService.workspaceEmptyOnOutput(dockRoot.screen?.name ?? "")
                                : !ToplevelManager.activeToplevel?.activated)))

                // Shell edit resize previews locally and persists once on release.
                property real editThicknessPreview: -1
                property real _editResizeBaseline: -1
                readonly property real dockHeight: editThicknessPreview >= 0
                    ? editThicknessPreview
                    : (Config.options?.material?.dock?.height ?? 70)

                // Shell edit: the grip lifts the dock off its edge (material.dock.lift) or sinks it into a notch.
                // Previews locally while held and writes once on release.
                property real liftPreview: -1
                property string edgeHint: "" // "notch" | "float" while the grip is held
                readonly property real lift: root.framed || root.isNotchStyle ? 0 : Math.max(0, Math.min(120,
                    liftPreview >= 0 ? liftPreview : (Config.options?.material?.dock?.lift ?? 0)))
                // Clear of the body's curve, so the first and last plates never cross it.
                readonly property real endInset: root.framed || root.isNotchStyle
                    ? Math.round(MaterialFrame.endInset(dockHeight, Math.max(0, (dockHeight
                        - (root.isVertical ? dockColumn.implicitWidth : dockRow.implicitHeight)) / 2), Appearance.rounding.normal)) : 5
                readonly property real notchFlare: MaterialFrame.notchFlare(dockRoot.dockHeight)
                readonly property real edgeGap: root.framed ? MaterialFrame.band : Appearance.sizes.hyprlandGapsOut + lift

                function beginDockResize(): void {
                    const baseline = Config.options?.material?.dock?.height ?? 70
                    if (!ShellEditSession.beginGesture("iiDock", "resize-thickness",
                            { thickness: baseline }))
                        return
                    dockRoot._editResizeBaseline = baseline
                    dockRoot.editThicknessPreview = baseline
                }

                function updateDockResize(deltaX: real, deltaY: real): void {
                    if (dockRoot._editResizeBaseline < 0)
                        return
                    const towardScreen = root.position === "bottom" ? -deltaY
                        : root.isTop ? deltaY
                        : root.isLeft ? deltaX : -deltaX
                    dockRoot.editThicknessPreview = Math.max(40, Math.min(200,
                        dockRoot._editResizeBaseline + towardScreen))
                }

                function finishDockResize(): void {
                    if (dockRoot.editThicknessPreview >= 0)
                        ShellLayoutController.setProperty("iiDock", "thickness",
                            dockRoot.editThicknessPreview, dockRoot.screen?.name ?? "")
                    dockRoot.editThicknessPreview = -1
                    dockRoot._editResizeBaseline = -1
                    ShellEditSession.finishGesture()
                }

                function cancelDockResize(): void {
                    dockRoot.editThicknessPreview = -1
                    dockRoot._editResizeBaseline = -1
                    ShellEditSession.cancelPending()
                }

                Connections {
                    target: ShellEditSession

                    function onGestureKindChanged(): void {
                        if (ShellEditSession.gestureKind.length > 0)
                            return
                        dockRoot.editThicknessPreview = -1
                        dockRoot._editResizeBaseline = -1
                    }
                }

                anchors {
                    top: root.isTop || root.isVertical
                    bottom: !root.isTop || root.isVertical
                    left: root.isLeft || !root.isVertical
                    right: !root.isLeft || !root.isVertical
                }

                exclusiveZone: root.framed ? -1 : root.pinned ? (dockHeight + Appearance.sizes.elevationMargin + dockRoot.lift) : 0

                implicitWidth: root.isVertical ? (dockHeight + (root.framed ? MaterialFrame.band : Appearance.sizes.elevationMargin + (root.isNotchStyle ? 0 : dockRoot.edgeGap))) : (dockBackground.implicitWidth + (root.isNotchStyle ? 2 * dockRoot.notchFlare : 0))
                implicitHeight: root.isVertical ? (dockBackground.implicitHeight + (root.isNotchStyle ? 2 * dockRoot.notchFlare : 0)) : (dockHeight + (root.framed ? MaterialFrame.band : Appearance.sizes.elevationMargin + (root.isNotchStyle ? 0 : dockRoot.edgeGap)))

                WlrLayershell.namespace: "quickshell:dock"
                color: "transparent"

                // The dock publishes one concrete Region item. Standard, macOS and
                // island capsules are exact rounded rectangles; the morphing pill,
                // concave notch and sharp/chamfered ZZZ silhouettes keep their wallpaper material.
                readonly property string nativeBlurTopology: !root.framed && !root.isPillStyle
                    && !(root.zzzEverywhere && !Appearance.zzz.round)
                    ? (root.isNotchStyle ? Appearance.blurTopology.islandsUnion : Appearance.blurTopology.roundedRectangle)
                    : Appearance.blurTopology.unsupported
                readonly property bool nativeBlurGeometryExact: Appearance.blurTopologyExact(
                    dockRoot.nativeBlurTopology)
                readonly property bool nativeBlurActive: Appearance.useCompositorBlur(
                        root.isIslandStyle ? "islands" : "dock", dockRoot.nativeBlurTopology)
                    && (Config.options?.material?.dock?.showBackground ?? true)
                    && !Appearance.gameModeMinimal
                readonly property Item nativeBlurItem: root.isMacosStyle ? macBackground
                    : root.isIslandStyle ? dockIslandBackground : dockVisualBackground

                property SurfaceBlurRegion nativeBlurRegion: SurfaceBlurRegion {
                    plate: dockRoot.nativeBlurItem
                    // A hidden dock slides out by margin, which the region does not follow: drop it meanwhile.
                    active: dockRoot.nativeBlurActive && !root.isNotchStyle && dockRoot.reveal
                }
                // ext-background-effect regions only where the compositor takes them (Niri); Umbriel blurs by layer rules.
                MaterialContourRegion {
                    id: notchRegion
                    enabled: CompositorService.blurRegions && root.isNotchStyle && dockRoot.nativeBlurActive
                    contour: notchLoader.item
                    origin: {
                        // Include the animated dock translation, not merely its rest geometry.
                        void dockMouseArea.x
                        void dockMouseArea.y
                        void dockBackground.x
                        void dockBackground.y
                        void dockVisualBackground.x
                        void dockVisualBackground.y
                        return dockVisualBackground.mapToItem(null, 0, 0)
                    }
                    clipWidth: dockRoot.width
                    clipHeight: dockRoot.height
                }
                BackgroundEffect.blurRegion: CompositorService.blurRegions && nativeBlurActive
                    ? (root.isNotchStyle ? notchRegion : nativeBlurRegion) : null

                readonly property bool desktopEditInput: GlobalStates.widgetEditMode || DesktopEditStage.progressFor(dockRoot.frameOutput) > 0
                mask: Region {
                    item: dockRoot.desktopEditInput ? null : dockMouseArea
                }

                // Where the dock rests when the desktop shows, for arranging widgets beside it (DesktopArrange.bodies):
                // worked out from its place on the edge, not where it is now (hidden, it waits past the edge). Never
                // written while arranging, when the dock is away.
                readonly property bool showsOnDesktop: root.pinned || Config.options?.material?.dock?.showOnDesktop !== false
                function publishBody(): void {
                    const name = dockRoot.screen?.name ?? ""
                    if (name.length === 0 || GlobalStates.widgetEditMode)
                        return
                    const item = dockRoot.nativeBlurItem
                    if (!dockRoot.showsOnDesktop || !item || (!root.framed && !(Config.options?.material?.dock?.showBackground ?? true))) {
                        DesktopArrange.setBodies(name, "dock", [])
                        return
                    }
                    const inBg = item.mapToItem(dockBackground, 0, 0)
                    const sw = dockRoot.screen?.width ?? 0
                    const sh = dockRoot.screen?.height ?? 0
                    const x = root.isVertical ? (root.isLeft ? 0 : sw - dockRoot.width) + inBg.x
                        : (sw - dockBackground.width) / 2 + inBg.x
                    const y = root.isVertical ? (sh - dockBackground.height) / 2 + inBg.y
                        : (root.isTop ? 0 : sh - dockRoot.height) + inBg.y
                    DesktopArrange.setBodies(name, "dock", [{ id: "dock", name: Translation.tr("Dock"), x: Math.round(x),
                        y: Math.round(y), w: Math.round(item.width), h: Math.round(item.height), radius: Math.round(item.radius ?? 0) }])
                }
                Timer { id: bodyTimer; interval: 400; onTriggered: dockRoot.publishBody() }
                onWidthChanged: bodyTimer.restart()
                onHeightChanged: bodyTimer.restart()
                onShowsOnDesktopChanged: bodyTimer.restart()
                readonly property real bodyWidth: dockBackground.width
                onBodyWidthChanged: bodyTimer.restart()
                readonly property string frameOutput: dockRoot.screen?.name ?? ""
                readonly property real framedSpan: root.isVertical ? dockBackground.height : dockBackground.width
                readonly property real framedDepth: Math.max(0, dockMouseArea.reach - dockMouseArea.offset)
                readonly property real framedReserve: root.pinned ? dockHeight + MaterialFrame.band : 0
                Component.onCompleted: {
                    bodyTimer.restart()
                    if (root.framed) MaterialFrame.register("docks", frameOutput, dockRoot)
                }
                // Made while arranging (a reload in the mode), nothing else asks again once it ends.
                Connections {
                    target: GlobalStates
                    function onWidgetEditModeChanged(): void { if (!GlobalStates.widgetEditMode) bodyTimer.restart() }
                }
                Component.onDestruction: {
                    MaterialFrame.unregister("docks", frameOutput, dockRoot)
                    DesktopArrange.setBodies(dockRoot.screen?.name ?? "", "dock", [])
                }

                MouseArea {
                    id: dockMouseArea
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                    onPositionChanged: mouse => dockEdge.moved(mouse.x, mouse.y)

                    width: root.isVertical
                        ? parent.width
                        : (dockBackground.implicitWidth + Math.max(Appearance.sizes.elevationMargin, root.isNotchStyle ? dockRoot.notchFlare : 0) * 2)
                    height: root.isVertical
                        ? (dockBackground.implicitHeight + Math.max(Appearance.sizes.elevationMargin, root.isNotchStyle ? dockRoot.notchFlare : 0) * 2)
                        : parent.height

                    anchors {
                        top: root.position === "bottom" ? parent.top : undefined
                        bottom: root.isTop ? parent.bottom : undefined
                        left: root.position === "right" ? parent.left : undefined
                        right: root.isLeft ? parent.right : undefined
                        horizontalCenter: !root.isVertical ? parent.horizontalCenter : undefined
                        verticalCenter: root.isVertical ? parent.verticalCenter : undefined
                    }

                    readonly property real reach: root.isVertical ? dockRoot.implicitWidth : dockRoot.implicitHeight
                    property real hideOffset: dockRoot.reveal ? 0
                        : (Config.options?.material?.dock?.hoverToReveal ?? false) ? reach - (Config.options?.material?.dock?.hoverRegionHeight ?? 5) : reach + 1
                    readonly property real editProgress: DesktopEditStage.progressFor(dockRoot.frameOutput)
                    readonly property real offset: hideOffset + (root.framed ? 0 : (reach + 1) * editProgress)
                    opacity: root.framed ? 1 - editProgress : 1
                    Behavior on hideOffset {
                        animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(this)
                    }

                    // Positive margins push content off-screen
                    anchors.topMargin: root.position === "bottom" ? offset : 0
                    anchors.bottomMargin: root.isTop ? offset : 0
                    anchors.leftMargin: root.position === "right" ? offset : 0
                    anchors.rightMargin: root.isLeft ? offset : 0

                    Item {
                        id: dockHoverRegion
                        anchors.fill: parent
                        // Remove binding loop - use dockRoot dimensions directly
                        // implicitWidth: dockBackground.implicitWidth
                        // implicitHeight: dockBackground.implicitHeight

                        // Mascot chaos: quakes and kicks rattle the dock too
                        property real _quakeY: 0
                        property real _quakeScale: 1
                        transform: Translate { y: dockHoverRegion._quakeY }
                        SequentialAnimation {
                            id: _dockQuakeAnim
                            NumberAnimation { target: dockHoverRegion; property: "_quakeY"; to: -6 * dockHoverRegion._quakeScale; duration: 60; easing.type: Easing.OutQuad }
                            NumberAnimation { target: dockHoverRegion; property: "_quakeY"; to: 4 * dockHoverRegion._quakeScale; duration: 70; easing.type: Easing.InOutQuad }
                            NumberAnimation { target: dockHoverRegion; property: "_quakeY"; to: -2 * dockHoverRegion._quakeScale; duration: 70; easing.type: Easing.InOutQuad }
                            NumberAnimation { target: dockHoverRegion; property: "_quakeY"; to: 0; duration: 90; easing.type: Easing.OutBack }
                        }
                        Connections {
                            target: MascotChaos
                            enabled: MascotChaos.enabled
                            function onPanelShake(intensity, output) {
                                if (dockRoot.screen?.name !== output || MascotChaos.suppressed) return
                                dockHoverRegion._quakeScale = Math.max(1, intensity)
                                if (Appearance.animationsEnabled) _dockQuakeAnim.restart()
                            }
                        }

                        Item {
                            id: dockBackground

                            // Keep live icons and indicators single-rendered during recolouring.

                            // Shell desaturation effect
                            layer.enabled: Appearance.shouldDesaturate("dock") && dockBackground.visible
                            layer.effect: ShellDesaturationEffect {}

                            anchors.centerIn: parent

                            // Use dockRoot dimensions to avoid binding loop
                            implicitWidth: root.isVertical ? (dockRoot.width - (root.framed ? 0 : Appearance.sizes.elevationMargin + (root.isNotchStyle ? 0 : dockRoot.edgeGap))) : (dockRow.implicitWidth + 2 * dockRoot.endInset)
                            implicitHeight: root.isVertical ? (dockColumn.implicitHeight + 2 * dockRoot.endInset) : (dockRoot.height - (root.framed ? 0 : Appearance.sizes.elevationMargin + (root.isNotchStyle ? 0 : dockRoot.edgeGap)))
                            width: root.isVertical ? parent.width : implicitWidth
                            height: root.isVertical ? implicitHeight : parent.height

                            StyledRectangularShadow {
                                target: dockVisualBackground
                                visible: !root.framed && (Config.options?.material?.dock?.showBackground ?? true) && !Appearance.gameModeMinimal && !root.zzzEverywhere && !root.isPillStyle && !root.isMacosStyle && !root.isIslandStyle && !root.isNotchStyle
                            }

                            // Island style carries its own surface (gradient card,
                            // hairline, top sheen) and its own shadow, exactly like
                            // the island bar. It replaces dockVisualBackground.
                            IslandPanel {
                                id: dockIslandBackground
                                anchors.fill: parent
                                anchors.topMargin: root.isTop ? dockRoot.edgeGap : (root.isVertical ? 0 : Appearance.sizes.elevationMargin)
                                anchors.bottomMargin: root.position === "bottom" ? dockRoot.edgeGap : (root.isVertical ? 0 : Appearance.sizes.elevationMargin)
                                anchors.leftMargin: root.isLeft ? dockRoot.edgeGap : (root.isVertical ? Appearance.sizes.elevationMargin : 0)
                                anchors.rightMargin: root.position === "right" ? dockRoot.edgeGap : (root.isVertical ? Appearance.sizes.elevationMargin : 0)
                                visible: (Config.options?.material?.dock?.showBackground ?? true) && root.isIslandStyle
                                glassEnabled: true
                                nativeBlurActive: dockRoot.nativeBlurActive
                                screen: dockRoot.screen
                                // Docked panels round a touch harder than the bar;
                                // still follows the shared island skin knob.
                                radius: (Config.options?.material?.style?.island?.radius ?? 18) + 4
                            }

                                Rectangle {
                                    id: dockVisualBackground
                                    property bool cardStyle: Config.options?.material?.dock?.cardStyle ?? false
                                    readonly property real flareSize: root.isNotchStyle ? dockRoot.notchFlare : 0
                                    readonly property bool zzzGlassActive: root.zzzEverywhere
                                        && Appearance.effectsEnabled
                                        && (Config.options?.material?.style?.zzz?.glass ?? true)
                                    readonly property bool regaliaEverywhere: !root.isM3Style && !root.isNotchStyle && root.surfaceDialect === "regalia"
                                    readonly property bool angelEverywhere: !root.isM3Style && root.surfaceDialect === "angel"
                                    readonly property bool auroraEverywhere: !root.m3Face && (root.surfaceDialect === "aurora" || angelEverywhere)
                                    // The notch's flares are no slab's shape: it stays frosted.
                                    readonly property bool liquid: auroraEverywhere && Appearance.liquidEverywhere && !root.isNotchStyle
                                    readonly property bool inirEverywhere: !root.isM3Style && root.surfaceDialect === "inir"
                                    readonly property bool gameModeMinimal: Appearance.gameModeMinimal
                                    readonly property bool editorialGlassActive: Appearance.editorialEverywhere
                                        && Appearance.editorial.glassActive
                                        && !gameModeMinimal
                                    readonly property bool editorialBackdropReady: editorialGlassActive
                                        && (dockRoot.nativeBlurActive || dockBlurredWallpaper.ready)
                                    readonly property string wallpaperUrl: {
                                        const _dep1 = WallpaperListener.multiMonitorEnabled
                                        const _dep2 = WallpaperListener.effectivePerMonitor
                                        const _dep3 = Wallpapers.effectiveWallpaperUrl
                                        return WallpaperListener.wallpaperUrlForScreen(dockRoot.screen)
                                    }

                                    ColorQuantizer {
                                        id: dockWallpaperQuantizer
                                        source: dockVisualBackground.auroraEverywhere ? dockVisualBackground.wallpaperUrl : ""
                                        depth: 0
                                        rescaleSize: 10
                                    }

                                    readonly property color wallpaperDominantColor: dockWallpaperQuantizer?.colors?.[0] ?? Appearance.colors.colPrimary
                                    readonly property QtObject blendedColors: AdaptedMaterialScheme {
                                        color: ColorUtils.mix(dockVisualBackground.wallpaperDominantColor, Appearance.colors.colPrimaryContainer, 0.8) || Appearance.colors.colSecondaryContainer
                                    }

                                    anchors.fill: parent
                                    anchors.topMargin: root.framed ? (root.isTop ? MaterialFrame.band : 0) : root.isTop ? (root.isNotchStyle ? 0 : dockRoot.edgeGap) : (root.isVertical ? -dockVisualBackground.flareSize : Appearance.sizes.elevationMargin)
                                    anchors.bottomMargin: root.framed ? (root.position === "bottom" ? MaterialFrame.band : 0) : root.position === "bottom" ? (root.isNotchStyle ? 0 : dockRoot.edgeGap) : (root.isVertical ? -dockVisualBackground.flareSize : Appearance.sizes.elevationMargin)
                                    anchors.leftMargin: root.framed ? (root.isLeft ? MaterialFrame.band : 0) : root.isLeft ? (root.isNotchStyle ? 0 : dockRoot.edgeGap) : (root.isVertical ? Appearance.sizes.elevationMargin : -dockVisualBackground.flareSize)
                                    anchors.rightMargin: root.framed ? (root.position === "right" ? MaterialFrame.band : 0) : root.position === "right" ? (root.isNotchStyle ? 0 : dockRoot.edgeGap) : (root.isVertical ? Appearance.sizes.elevationMargin : -dockVisualBackground.flareSize)

                                // Hide shared background in pill mode — each pill is its own background
                                // Hide in macOS mode — DockMacBackground is the unified shelf
                                // Island is an explicit opt-in to the Ricelin dialect,
                                // so it replaces the zzz surface too (same rule as the
                                // islands bar).
                                visible: !root.framed && (Config.options?.material?.dock?.showBackground ?? true) && !gameModeMinimal && ((root.zzzEverywhere && !root.isIslandStyle) || (!root.isPillStyle && !root.isMacosStyle && !root.isIslandStyle))
                                // ZZZ: the visible shelf is the chamfered ZzzPlate below.
                                readonly property color surfaceColor: dockVisualBackground.editorialGlassActive
                                    ? (!dockVisualBackground.editorialBackdropReady ? Appearance.editorial.rail
                                        : dockRoot.nativeBlurActive && !Appearance.editorial.paperStack ? Appearance.editorial.glassRail
                                        : "transparent")
                                    : Appearance.editorialEverywhere ? Appearance.editorial.rail
                                    : root.m3Face ? Appearance.glassTint(Appearance.colors.colLayer0, dockRoot.nativeBlurActive)
                                    : root.zzzEverywhere || regaliaEverywhere ? "transparent"
                                    : auroraEverywhere ? (dockRoot.nativeBlurActive
                                        ? ColorUtils.transparentize((blendedColors?.colLayer0 ?? Appearance.colors.colLayer0),
                                            angelEverywhere ? Appearance.angel.compositorPanelTransparentize
                                                : Appearance.aurora.compositorOverlayTransparentize)
                                        : ColorUtils.applyAlpha((blendedColors?.colLayer0 ?? Appearance.colors.colLayer0), 1))
                                    : inirEverywhere ? Appearance.glassTint(Appearance.inir.colLayer1, dockRoot.nativeBlurActive)
                                    : Appearance.glassTint(cardStyle ? Appearance.colors.colLayer1 : Appearance.colors.colLayer0, dockRoot.nativeBlurActive)
                                color: root.isNotchStyle ? "transparent" : surfaceColor
                                border.width: root.isNotchStyle ? 0
                                    : root.m3Face ? 1
                                    : root.zzzEverywhere || regaliaEverywhere ? 0
                                    : angelEverywhere ? Appearance.angel.panelBorderWidth : 1
                                border.color: root.m3Face ? Appearance.glassBorder(Appearance.colors.colLayer0Border, dockRoot.nativeBlurActive)
                                    : root.zzzEverywhere || regaliaEverywhere ? "transparent"
                                    : angelEverywhere ? Appearance.angel.colPanelBorder
                                    : inirEverywhere ? Appearance.inir.colBorder
                                    : Appearance.glassBorder(Appearance.colors.colLayer0Border, dockRoot.nativeBlurActive)
                                radius: (root.isM3Style || root.isNotchStyle) ? Appearance.rounding.normal + 6
                                    : root.zzzEverywhere ? Appearance.zzz.panelRadius
                                    : regaliaEverywhere && root.isPanelStyle ? Appearance.regalia.roundLarge
                                    : regaliaEverywhere ? Appearance.regalia.panelRadius
                                    : angelEverywhere ? Appearance.angel.roundingNormal
                                    : inirEverywhere ? Appearance.inir.roundingNormal
                                    : cardStyle ? Appearance.rounding.normal : Appearance.rounding.large
                                topLeftRadius: root.isNotchStyle && (root.isTop || root.isLeft) ? 0 : radius
                                topRightRadius: root.isNotchStyle && (root.isTop || root.position === "right") ? 0 : radius
                                bottomLeftRadius: root.isNotchStyle && (root.position === "bottom" || root.isLeft) ? 0 : radius
                                bottomRightRadius: root.isNotchStyle && (root.position === "bottom" || root.position === "right") ? 0 : radius

                                Loader {
                                    id: notchLoader
                                    anchors.fill: parent
                                    active: root.isNotchStyle && dockVisualBackground.visible
                                    sourceComponent: MaterialFrameContour {
                                        fill: dockVisualBackground.surfaceColor
                                        glassEdge: dockRoot.nativeBlurActive
                                        corner: 0
                                        topDepth: 0
                                        rightDepth: 0
                                        bottomDepth: 0
                                        leftDepth: 0
                                        joinRadius: MaterialFrame.notchJoin
                                        capRadius: MaterialFrame.notchRadius
                                        dockEdge: root.position
                                        dockSpan: Math.max(0, (root.isVertical ? height : width) - 2 * dockVisualBackground.flareSize)
                                        dockDepth: root.isVertical ? width : height
                                    }
                                }

                                EditorialPaperStack {
                                    anchors.fill: parent
                                    visible: !root.isNotchStyle && Appearance.editorialEverywhere && Appearance.editorial.paperStack
                                    faceColor: Appearance.editorial.rail
                                    radius: dockVisualBackground.radius
                                    materialOpacity: dockVisualBackground.editorialBackdropReady ? Appearance.editorial.glassOpacity : 1
                                    backingOpacity: dockVisualBackground.editorialBackdropReady ? Appearance.editorial.glassBackingOpacity : 1
                                }
                                // Radius is a direct style binding. Adding a Behavior here
                                // installs a second interceptor when the dock Rectangle is
                                // rebuilt after an edge move, which Qt rejects at runtime.
                                Behavior on color { enabled: Appearance.colourFades; ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve } }
                                Behavior on border.width { enabled: Appearance.animationsEnabled; NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve } }
                                Behavior on border.color { enabled: Appearance.colourFades; ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve } }

                                RegaliaPlate {
                                    anchors.fill: parent
                                    visible: root.isPanelStyle && dockVisualBackground.regaliaEverywhere
                                    fillColor: Appearance.regalia.barSurfaceFloating
                                    radius: dockVisualBackground.radius
                                    inset: Appearance.regalia.surfaceInset
                                    deepFrame: true
                                    glassEnabled: true
                                }

                                ZzzPlate {
                                    anchors.fill: parent
                                    z: -1
                                    visible: root.zzzEverywhere
                                    chamfer: Appearance.zzz.cutCorner
                                    chamferBottomRight: true
                                    chamferTopRight: false
                                    // Glass on: the wash below owns the fill (blurred
                                    // wallpaper + veil). A translucent fill here let the
                                    // SHARP wallpaper through instead of a blurred one.
                                    fillColor: dockVisualBackground.zzzGlassActive
                                        ? "transparent"
                                        : Appearance.zzz.chromeAlt
                                    strokeColor: Appearance.zzz.hairline
                                    strokeWidth: 1
                                }

                                ZzzGlassWash {
                                    anchors.fill: parent
                                    z: -2
                                    // dockVisualBackground.radius is a fixed small corner-soften
                                    // (Appearance.zzz.panelRadius), unrelated to round/square shape
                                    // mode. Passing it straight through forced this mask onto
                                    // ZzzPlate's ROUNDED renderer (radius>0 wins over chamfer),
                                    // so the wash ignored the chamfer and leaked past the real
                                    // chamfered shelf plate below. Only use it in round mode.
                                    maskRadius: Appearance.zzz.round ? dockVisualBackground.radius : 0
                                    chamfer: Appearance.zzz.cutCorner
                                    chamferTopRight: false
                                    chamferBottomRight: true
                                    glassEnabled: dockVisualBackground.zzzGlassActive
                                    selfBacked: true
                                    // The dock holds icons, not text — it can drink
                                    // more wallpaper than the bar without costing
                                    // legibility.
                                    veilAlpha: Appearance.zzz.dark ? 0.66 : 0.72
                                }

                                clip: true
                                layer.enabled: (auroraEverywhere || dockVisualBackground.editorialGlassActive)
                                    && !inirEverywhere && !root.zzzEverywhere
                                    && !gameModeMinimal && !dockRoot.nativeBlurActive
                                    && !dockVisualBackground.liquid
                                layer.effect: GE.OpacityMask {
                                    maskSource: Item {
                                        width: dockVisualBackground.width
                                        height: dockVisualBackground.height
                                        Rectangle {
                                            anchors.fill: parent
                                            visible: !root.isNotchStyle
                                            radius: dockVisualBackground.radius
                                            color: "white"
                                        }
                                        Loader {
                                            anchors.fill: parent
                                            active: root.isNotchStyle
                                            sourceComponent: MaterialFrameContour {
                                                fill: "white"
                                                corner: 0
                                                topDepth: 0
                                                rightDepth: 0
                                                bottomDepth: 0
                                                leftDepth: 0
                                                joinRadius: MaterialFrame.notchJoin
                                                capRadius: MaterialFrame.notchRadius
                                                dockEdge: root.position
                                                dockSpan: Math.max(0, (root.isVertical ? height : width) - 2 * dockVisualBackground.flareSize)
                                                dockDepth: root.isVertical ? width : height
                                            }
                                        }
                                    }
                                }

                                WallpaperFrostView {
                                    id: dockBlurredWallpaper
                                    readonly property bool wanted: (dockVisualBackground.auroraEverywhere || dockVisualBackground.editorialGlassActive)
                                        && !dockVisualBackground.inirEverywhere
                                        && !root.zzzEverywhere
                                        && !dockVisualBackground.gameModeMinimal
                                        && !dockRoot.nativeBlurActive
                                    readonly property bool requested: wanted && !dockVisualBackground.liquid
                                    x: root.isVertical 
                                        ? (root.isLeft ? 0 : (-(dockRoot.screen?.width ?? 1920) + dockVisualBackground.width + (root.isNotchStyle ? 0 : dockRoot.edgeGap)))
                                        : (-(dockRoot.screen?.width ?? 1920) / 2 + dockVisualBackground.width / 2)
                                    y: root.isVertical 
                                        ? (-(dockRoot.screen?.height ?? 1080) / 2 + dockVisualBackground.height / 2)
                                        : (root.isTop ? 0 : (-(dockRoot.screen?.height ?? 1080) + dockVisualBackground.height + (root.isNotchStyle ? 0 : dockRoot.edgeGap)))
                                    width: dockRoot.screen?.width ?? 1920
                                    height: dockRoot.screen?.height ?? 1080
                                    visible: requested
                                    // An invisible Image still decodes its source: gate it too,
                                    // or non-aurora users keep a screen-sized wallpaper resident.

                                    active: requested && dockBlurredWallpaper.visible
                                    wallpaperUrl: dockVisualBackground.wallpaperUrl

                                    // See #159 — skip QML blur when compositor blur covers this layer

                                    contrast: Appearance.aurora.backdropContrast
                                    brightness: Appearance.aurora.backdropBrightness
                                    saturation: dockVisualBackground.angelEverywhere
                                        ? (Appearance.angel.blurSaturation * Appearance.angel.colorStrength)
                                        : dockVisualBackground.editorialGlassActive ? 0.04
                                        : (Appearance.effectsEnabled ? Appearance.aurora.backdropSaturation : 0)
                                    blurMax: 64
                                    blur: Appearance.effectsEnabled
                                        ? (dockVisualBackground.angelEverywhere ? Appearance.angel.blurIntensity
                                            : dockVisualBackground.editorialGlassActive ? Appearance.editorial.glassBlur : 1)
                                        : 0

                                    Rectangle {
                                        anchors.fill: parent
                                        color: dockVisualBackground.angelEverywhere
                                            ? ColorUtils.transparentize((dockVisualBackground.blendedColors?.colLayer0 ?? Appearance.colors.colLayer0Base), Appearance.angel.overlayOpacity * Appearance.angel.panelTransparentize)
                                            : dockVisualBackground.editorialGlassActive
                                                ? (Appearance.editorial.paperStack ? "transparent" : Appearance.editorial.glassRail)
                                            : ColorUtils.transparentize((dockVisualBackground.blendedColors?.colLayer0 ?? Appearance.colors.colLayer0Base), Appearance.aurora.overlayTransparentize)
                                    }
                                }

                                Loader {
                                    anchors.fill: parent
                                    active: dockVisualBackground.liquid && (dockBlurredWallpaper.wanted || dockRoot.nativeBlurActive)
                                    sourceComponent: LiquidGlass {
                                        topLeftRadius: dockVisualBackground.topLeftRadius
                                        topRightRadius: dockVisualBackground.topRightRadius
                                        bottomLeftRadius: dockVisualBackground.bottomLeftRadius
                                        bottomRightRadius: dockVisualBackground.bottomRightRadius
                                        screenX: -dockBlurredWallpaper.x
                                        screenY: -dockBlurredWallpaper.y
                                        screenWidth: dockBlurredWallpaper.width
                                        screenHeight: dockBlurredWallpaper.height
                                        wallpaperUrl: dockVisualBackground.wallpaperUrl
                                        compositorBacked: dockRoot.nativeBlurActive
                                        tint: dockVisualBackground.blendedColors?.colLayer0 ?? Appearance.colors.colLayer0Base
                                        tintOpacity: dockRoot.nativeBlurActive ? 0 : 1 - Appearance.aurora.overlayTransparentize
                                    }
                                }

                                AngelPartialBorder {
                                    visible: dockVisualBackground.angelEverywhere && !root.isNotchStyle
                                    targetRadius: dockVisualBackground.radius
                                }

                            }

                             // macOS unified shelf background — visible only in macOS style
                               DockMacBackground {
                                   id: macBackground
                                   visible: (Config.options?.material?.dock?.showBackground ?? true)
                                            && root.isMacosStyle && !root.zzzEverywhere && !Appearance.gameModeMinimal
                                   anchors.fill: parent
                                   anchors.topMargin:    root.isTop     ? dockRoot.edgeGap : (root.isVertical ? 0 : Appearance.sizes.elevationMargin)
                                   anchors.bottomMargin: root.position === "bottom" ? dockRoot.edgeGap : (root.isVertical ? 0 : Appearance.sizes.elevationMargin)
                                   anchors.leftMargin:   root.isLeft   ? dockRoot.edgeGap : (root.isVertical ? Appearance.sizes.elevationMargin : 0)
                                   anchors.rightMargin:  root.position === "right" ? dockRoot.edgeGap : (root.isVertical ? Appearance.sizes.elevationMargin : 0)
                                   dockHeight:    dockRoot.dockHeight
                                   vertical:      root.isVertical
                                   wallpaperUrl:  dockVisualBackground.wallpaperUrl
                                   dockScreen:    dockRoot.screen
                                   nativeBlurActive: dockRoot.nativeBlurActive
                                   surfaceDialect: root.surfaceDialect
                                   blendedLayer0: dockVisualBackground.blendedColors?.colLayer0 ?? Appearance.colors.colLayer0
                               }

                            RowLayout {
                                id: dockRow
                                visible: !root.isVertical
                                anchors.centerIn: (root.isMacosStyle && !root.zzzEverywhere) ? macBackground : dockVisualBackground
                                spacing: root.isM3Style ? 3 : (root.zzzEverywhere ? 5 : 2)
                                property real padding: root.zzzEverywhere ? 7 : 5

                                DockApps {
                                    id: dockApps
                                    enabled: !root.isVertical
                                    buttonPadding: dockRow.padding
                                    vertical: false
                                    dockPosition: root.position
                                }
                                DockButton {
                                    vertical: false
                                    dockPosition: root.position
                                    onClicked: GlobalStates.toggleOverview(dockRoot.screen?.name ?? "")
                                    contentItem: MaterialSymbol {
                                        anchors.centerIn: parent
                                        font.pixelSize: parent.width * 0.5
                                        text: "apps"
                                        color: root.zzzEverywhere ? Appearance.zzz.ink : Appearance.colors.colOnLayer0
                                        Behavior on color {
                                            enabled: Appearance.colourFades
                                            ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
                                        }
                                    }
                                }
                            }

                              ColumnLayout {
                                  id: dockColumn
                                  visible: root.isVertical
                                  anchors.centerIn: (root.isMacosStyle && !root.zzzEverywhere) ? macBackground : dockVisualBackground
                                spacing: root.isM3Style ? 3 : (root.zzzEverywhere ? 5 : 2)
                                property real padding: root.zzzEverywhere ? 7 : 5

                                DockApps {
                                    id: dockAppsVertical
                                    enabled: root.isVertical
                                    buttonPadding: dockColumn.padding
                                    vertical: true
                                    dockPosition: root.position
                                }
                                DockButton {
                                    vertical: true
                                    dockPosition: root.position
                                    onClicked: GlobalStates.toggleOverview(dockRoot.screen?.name ?? "")
                                    contentItem: MaterialSymbol {
                                        anchors.centerIn: parent
                                        font.pixelSize: parent.width * 0.5
                                        text: "apps"
                                        color: root.zzzEverywhere ? Appearance.zzz.ink : Appearance.colors.colOnLayer0
                                        Behavior on color {
                                            enabled: Appearance.colourFades
                                            ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    ShellEditSurfaceFrame {
                        id: dockEditFrame
                        // Hug the visible dock body, not the transparent
                        // hover/elevation region around it.
                        readonly property Item visualTarget: dockRoot.nativeBlurItem
                            ?? dockBackground
                        // Keep every dependency explicit. mapToItem() hides the
                        // target's anchor changes from QML's binding tracker and
                        // left stale frame origins after dock content reflowed.
                        x: Math.round(dockBackground.x + visualTarget.x)
                        y: Math.round(dockBackground.y + visualTarget.y)
                        width: Math.round(visualTarget.width)
                        height: Math.round(visualTarget.height)
                        surfaceId: "iiDock"
                        // Right click opens the Dock's sheet beside it (rect in screen coordinates).
                        onContextRequested: {
                            const scr = dockRoot.screen
                            const pos = Config.options?.material?.dock?.position ?? "bottom"
                            const outW = scr?.width ?? dockRoot.width
                            const outH = scr?.height ?? dockRoot.height
                            const ox = pos === "left" ? 0 : pos === "right" ? outW - dockRoot.width
                                : (dockRoot.width >= outW - 2 ? 0 : (outW - dockRoot.width) / 2)
                            const oy = pos === "top" ? 0 : pos === "bottom" ? outH - dockRoot.height
                                : (dockRoot.height >= outH - 2 ? 0 : (outH - dockRoot.height) / 2)
                            ShellEditSession.openSheet("dock", "", scr?.name ?? "",
                                { x: ox + dockEditFrame.x, y: oy + dockEditFrame.y, width: dockEditFrame.width, height: dockEditFrame.height })
                        }
                        label: Translation.tr("Dock")
                        active: ShellEditSession.blocksNormalActions(surfaceId)
                        selected: ShellEditSession.selectedSurfaceId === surfaceId
                        lifted: ShellEditSession.liftedSurfaceId === surfaceId
                        slotHint: Config.options?.material?.dock?.position ?? "bottom"
                        screenWidth: dockRoot.screen?.width ?? 0
                        screenHeight: dockRoot.screen?.height ?? 0
                        onDragStarted: surface => ShellEditSession.beginDrag(surface)
                        onDragMoved: (surface, screenX, screenY) =>
                            ShellEditSession.updateDrag(screenX, screenY)
                        onDragEnded: () => ShellEditSession.endDrag()
                        onDragCanceled: () => ShellEditSession.cancelDrag()
                        accentColor: Appearance.colors.colPrimary
                        surfaceColor: Appearance.colors.colLayer2
                        textColor: Appearance.colors.colOnLayer2
                        frameRadius: Appearance.rounding.small
                        fontFamily: Appearance.font.family.main
                        fontPixelSize: Appearance.font.pixelSize.smaller
                        animationDuration: Appearance.animationsEnabled
                            ? Appearance.animation.elementMoveFast.duration : 0
                        onActivated: surface => ShellEditSession.selectSurface(surface)
                    }

                    // Grip on the edge side: drag away from the edge to lift the dock, into the edge to make it a notch,
                    // out of the edge to float a notch again. Nothing is written until release.
                    ShellEditResizeHandle {
                        id: dockLiftGrip
                        z: 11000
                        width: root.isVertical ? 16 : 64
                        height: root.isVertical ? 64 : 16
                        x: root.isVertical
                            ? (root.isLeft ? dockEditFrame.x + 2 : dockEditFrame.x + dockEditFrame.width - width - 2)
                            : dockEditFrame.x + (dockEditFrame.width - width) / 2
                        y: root.isVertical
                            ? dockEditFrame.y + (dockEditFrame.height - height) / 2
                            : (root.isTop ? dockEditFrame.y + 2 : dockEditFrame.y + dockEditFrame.height - height - 2)
                        axis: root.isVertical ? "horizontal" : "vertical"
                        active: !root.framed && ShellEditSession.active && ShellEditSession.liftedSurfaceId.length === 0
                        accentColor: Appearance.colors.colPrimary
                        surfaceColor: Appearance.colors.colLayer2
                        animationsEnabled: Appearance.animationsEnabled
                        radius: Appearance.rounding.full

                        property point pressPoint: Qt.point(0, 0)
                        property real startDist: 0
                        property real startLift: 0
                        property bool startNotch: false

                        // Pointer distance from the screen edge. The window grows with the lift, so the press point
                        // (window coordinates at the press) plus the translation is read against the current size.
                        function edgeDist(dx: real, dy: real): real {
                            const px = pressPoint.x + dx
                            const py = pressPoint.y + dy
                            return root.isTop ? py : root.isLeft ? px
                                : root.position === "right" ? dockRoot.width - px : dockRoot.height - py
                        }
                        function reset(): void {
                            dockRoot.liftPreview = -1
                            dockRoot.edgeHint = ""
                        }
                        onDragStarted: {
                            pressPoint = dockLiftGrip.mapToItem(null, width / 2, height / 2)
                            startDist = edgeDist(0, 0)
                            startLift = Config.options?.material?.dock?.lift ?? 0
                            startNotch = root.isNotchStyle
                        }
                        onDragged: (axis, dx, dy) => {
                            const dist = edgeDist(dx, dy)
                            const moved = dist - startDist
                            if (startNotch) {
                                dockRoot.edgeHint = moved > 24 ? "float" : "notch"
                                return
                            }
                            const pull = startLift + moved
                            // Pressed against the screen edge, or pushed well past rest: sink into a notch.
                            dockRoot.edgeHint = pull < -24 || (dist <= 4 && pull <= 0) ? "notch" : ""
                            dockRoot.liftPreview = Math.round(Math.max(0, Math.min(120, pull)))
                        }
                        onDragFinished: {
                            const hint = dockRoot.edgeHint
                            const style = Config.options?.material?.dock?.style ?? "m3"
                            if (startNotch && hint === "float") {
                                const back = Config.options?.material?.dock?.styleBeforeNotch ?? "m3"
                                Config.setNestedValues({ "material.dock.style": back === "notch" ? "m3" : back, "material.dock.lift": 0 })
                            } else if (!startNotch && hint === "notch") {
                                Config.setNestedValues({ "material.dock.styleBeforeNotch": style, "material.dock.style": "notch", "material.dock.lift": 0 })
                            } else if (!startNotch && dockRoot.liftPreview >= 0 && dockRoot.liftPreview !== startLift) {
                                Config.setNestedValue("material.dock.lift", dockRoot.liftPreview)
                            }
                            reset()
                        }
                        onDragCanceled: reset()
                    }

                    // Where the dock settles while the grip is held.
                    Rectangle {
                        z: 11001
                        visible: dockLiftGrip.dragging
                        anchors.centerIn: dockEditFrame
                        radius: Appearance.rounding.full
                        color: dockRoot.edgeHint.length > 0 ? Appearance.colors.colPrimary : Appearance.colors.colLayer2
                        implicitWidth: liftChipText.implicitWidth + 20
                        implicitHeight: liftChipText.implicitHeight + 8
                        StyledText {
                            id: liftChipText
                            anchors.centerIn: parent
                            text: dockRoot.edgeHint === "notch" ? Translation.tr("Notch")
                                : dockRoot.edgeHint === "float" || dockRoot.lift <= 0 ? Translation.tr("At the edge")
                                : Translation.tr("Lifted %1 px").arg(Math.round(dockRoot.lift))
                            font.pixelSize: Appearance.font.pixelSize.small
                            font.weight: Font.Medium
                            color: dockRoot.edgeHint.length > 0 ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer2
                        }
                    }

                    ShellEditResizeHandle {
                        z: 11000
                        width: root.isVertical ? 20 : 96
                        height: root.isVertical ? 96 : 20
                        anchors {
                            horizontalCenter: root.isVertical
                                ? (root.isLeft ? dockEditFrame.right : dockEditFrame.left)
                                : dockEditFrame.horizontalCenter
                            verticalCenter: root.isVertical
                                ? dockEditFrame.verticalCenter
                                : (root.isTop ? dockEditFrame.bottom : dockEditFrame.top)
                        }
                        axis: root.isVertical ? "horizontal" : "vertical"
                        active: ShellEditSession.active
                            && ShellEditSession.selectedSurfaceId === "iiDock"
                            && ShellEditSession.liftedSurfaceId.length === 0
                        accentColor: Appearance.colors.colPrimary
                        surfaceColor: Appearance.colors.colLayer2
                        animationsEnabled: Appearance.animationsEnabled
                        radius: Appearance.rounding.full
                        onDragStarted: dockRoot.beginDockResize()
                        onDragged: (axis, deltaX, deltaY) =>
                            dockRoot.updateDockResize(deltaX, deltaY)
                        onDragFinished: dockRoot.finishDockResize()
                        onDragCanceled: dockRoot.cancelDockResize()
                    }

                    ShellEditSizeBadge {
                        z: 12000
                        anchors.centerIn: dockEditFrame
                        active: dockRoot.editThicknessPreview >= 0
                        valueText: Math.round(dockRoot.dockHeight) + " px"
                        accentColor: Appearance.colors.colPrimary
                        surfaceColor: Appearance.colors.colLayer2
                        textColor: Appearance.colors.colOnLayer2
                        fontFamily: Appearance.font.family.main
                        fontPixelSize: Appearance.font.pixelSize.smaller
                    }
                }
            }
        }
    }
}
