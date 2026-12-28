pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Qt5Compat.GraphicalEffects as GE
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.modules.common.functions

Scope {
    id: bar
    property bool showBarBackground: Config.options?.material?.bar?.showBackground ?? true
    // Note: Vignette effect moved to Backdrop.qml (backdrop wallpaper layer)

    // Global style and bar appearance decide which surfaces, decorators and insets
    // the bar window is built with, and several of them are Loaders that only
    // evaluate at creation. Rebuilding the window is what moving the bar and moving
    // it back used to do by hand — do it here instead.
    readonly property string rebuildKey: `${Config.options?.material?.style?.globalStyle ?? "material"}_${Config.options?.material?.bar?.appearanceStyle ?? "classic"}`
    property bool rebuilding: false
    onRebuildKeyChanged: {
        bar.rebuilding = true;
        barRebuildTimer.restart();
    }

    Timer {
        id: barRebuildTimer
        interval: 50
        onTriggered: bar.rebuilding = false
    }

    Variants {
        // For each monitor
        model: {
            const screens = Quickshell.screens;
            const list = Config.options?.material?.bar?.screenList ?? [];
            if (!list || list.length === 0)
                return screens;
            const matchedScreens = screens.filter(screen => {
                const screenName = screen?.name ?? "";
                return screenName.length > 0 && list.includes(screenName);
            });
            // Fallback safety: stale monitor names (e.g. output re-enumeration after VRR changes)
            // should never hide the bar on every screen.
            return matchedScreens.length > 0 ? matchedScreens : screens;
        }
        LazyLoader {
            id: barLoader
            // Kept while arranging: the bar slides out over its edge and back (BarContent's margins), never rebuilt.
            active: !bar.rebuilding && GlobalStates.barOpen && !GlobalStates.screenLocked
            required property ShellScreen modelData
            component: PanelWindow { // Bar window
                id: barRoot
                screen: barLoader.modelData
                visible: true
                readonly property bool zzzDetachedRounded: Appearance.zzzEverywhere
                    && Appearance.zzz.round
                    && ((Config.options?.material?.bar?.appearanceStyle ?? "classic") === "classic")
                    && bar.showBarBackground
                    && (((Config.options?.material?.bar?.cornerStyle ?? 0) === 1) || ((Config.options?.material?.bar?.cornerStyle ?? 0) === 3))
                readonly property real panelSurfaceHeight: zzzDetachedRounded
                    ? (Appearance.sizes.baseBarHeight + Appearance.sizes.elevationMargin * 2)
                    : Appearance.sizes.barHeight
                readonly property real islandShadowAllowance: barContent.islandShadowAllowance
                // Hug corners belong to the classic bar surface. Islands, scenic,
                // frame and pill draw their own, so the decorators must go with it.
                readonly property bool hugCorners: bar.showBarBackground
                    && (Config.options?.material?.bar?.cornerStyle ?? 0) === 0
                    && (Config.options?.material?.bar?.appearanceStyle ?? "classic") === "classic"
                    && !Appearance.zzzEverywhere
                readonly property real roundDecoratorAllowance: (!zzzDetachedRounded && hugCorners)
                    ? Appearance.rounding.screenRounding : 0
                readonly property bool rightDeadPixelWorkaround: (Config.options?.interactions?.deadPixelWorkaround?.enable ?? false)
                    && barRoot.anchors.right
                    && !barRoot.zzzDetachedRounded
                    && !Appearance.zzzEverywhere
                readonly property bool bottomDeadPixelWorkaround: (Config.options?.interactions?.deadPixelWorkaround?.enable ?? false)
                    && barRoot.anchors.bottom
                    && !barRoot.zzzDetachedRounded
                    && !Appearance.zzzEverywhere

                property real useShortenedForm: (Appearance.sizes.barHellaShortenScreenWidthThreshold >= screen.width) ? 2 : (Appearance.sizes.barShortenScreenWidthThreshold >= screen.width) ? 1 : 0
                readonly property int centerSideModuleWidth: (useShortenedForm == 2) ? Appearance.sizes.barCenterSideModuleWidthHellaShortened : (useShortenedForm == 1) ? Appearance.sizes.barCenterSideModuleWidthShortened : Appearance.sizes.barCenterSideModuleWidth

                Timer {
                    id: showBarTimer
                    interval: (Config?.options.material.bar.autoHide.showWhenPressingSuper.delay ?? 100)
                    repeat: false
                    onTriggered: {
                        barRoot.superShow = true
                    }
                }
                Connections {
                    target: GlobalStates
                    function onSuperDownChanged() {
                        if (!Config?.options.material.bar.autoHide.showWhenPressingSuper.enable) return;
                        if (GlobalStates.superDown) showBarTimer.restart();
                        else {
                            showBarTimer.stop();
                            barRoot.superShow = false;
                        }
                    }
                }
                property bool superShow: false
                readonly property bool autoHideEnabled: Config.options?.material?.bar?.autoHide?.enable ?? false
                readonly property bool pushWindowsWhenShown: Config.options?.material?.bar?.autoHide?.pushWindows ?? false
                readonly property bool overviewOwnsEdge: GlobalStates.overviewOpen
                    || (CompositorService.isNiri && NiriService.inOverview)
                readonly property string outputName: barRoot.screen?.name ?? ""
                property bool contextMenuHold: false
                property bool leftSidebarHold: false
                property bool rightSidebarHold: false
                property bool mediaControlsHold: false
                property bool controlPanelHold: false
                readonly property bool interactionHold: contextMenuHold || leftSidebarHold
                    || rightSidebarHold || mediaControlsHold || controlPanelHold
                readonly property bool pointerShow: !overviewOwnsEdge && barEdge.revealed
                // Shows on a rest at the edge, not on a pass; stays a moment after the pointer slips off.
                EdgeReveal {
                    id: barEdge
                    hovered: !barRoot.overviewOwnsEdge && (hoverRegion.containsMouse || autoHideEdgeHover.revealHover)
                }
                readonly property bool reservationWanted: pointerShow || interactionHold
                property bool mustShow: pointerShow || superShow || ShellEditSession.active || interactionHold
                property bool reservationActive: false
                readonly property real autoHideHoverWidth: autoHideEnabled
                    ? Math.max(1, Config.options?.material?.bar?.autoHide?.hoverRegionWidth ?? 2) : 0
                // Organic Spectrum paints beyond the bar surface, like the Media
                // widget's edge aura. Give the layer surface transparent render
                // headroom without changing the compositor reservation or input
                // region: exclusiveZone and hoverMaskRegion still describe only
                // the actual bar.
                readonly property real organicAuraAllowance:
                    (Config.options?.material?.bar?.visualizer?.enable ?? false)
                        && (Config.options?.material?.bar?.visualizer?.type ?? "bars") === "organic"
                        && (Config.options?.material?.bar?.visualizer?.organicFit ?? "auto") === "aura"
                    ? Math.ceil(barRoot.panelSurfaceHeight * 1.75) : 0
                exclusionMode: ExclusionMode.Ignore
                // With nothing reserved it spans its whole edge all the same: a zone of 0 would lay it out inside the dock's.
                exclusiveZone: GlobalStates.coverflowSelectorOpen ? -1
                    : !autoHideEnabled ? barRoot.panelSurfaceHeight
                    : (pushWindowsWhenShown && reservationActive ? barRoot.panelSurfaceHeight : -1)
                WlrLayershell.namespace: "quickshell:bar"
                WlrLayershell.keyboardFocus: !barRoot.desktopEditInput && barContent.editDragging ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
                implicitHeight: barRoot.panelSurfaceHeight + barRoot.roundDecoratorAllowance
                    + barRoot.islandShadowAllowance + barRoot.organicAuraAllowance
                // Explicit zero-size item prevents ambiguous null input region during
                // surface map/unmap transitions. Region { item: null } can be interpreted
                // as "full surface accepts input" by the compositor, causing an invisible
                // input-blocking area at the top of the screen.
                Item { id: emptyMask; width: 0; height: 0 }
                readonly property bool desktopEditInput: GlobalStates.widgetEditMode || DesktopEditStage.progressFor(barRoot.screen?.name ?? "") > 0
                mask: Region {
                    Region {
                        item: barRoot.desktopEditInput ? null : hoverMaskRegion
                    }
                    Region {
                        item: !barRoot.desktopEditInput && barRoot.autoHideEnabled ? autoHideEdgeHover : emptyMask
                    }
                    Region {
                        intersection: Intersection.Subtract
                        x: 0
                        y: (Config.options?.material?.bar?.bottom ?? false)
                            ? barRoot.height - barRoot.autoHideHoverWidth : 0
                        width: barRoot.edgeCornerReserve(true)
                        height: barRoot.autoHideHoverWidth
                    }
                    Region {
                        intersection: Intersection.Subtract
                        x: barRoot.width - barRoot.edgeCornerReserve(false)
                        y: (Config.options?.material?.bar?.bottom ?? false)
                            ? barRoot.height - barRoot.autoHideHoverWidth : 0
                        width: barRoot.edgeCornerReserve(false)
                        height: barRoot.autoHideHoverWidth
                    }
                }
                color: "transparent"

                function edgeCornerName(left: bool): string {
                    const bottom = Config.options?.material?.bar?.bottom ?? false
                    return bottom ? (left ? "bottomLeft" : "bottomRight")
                        : (left ? "topLeft" : "topRight")
                }

                function edgeCornerReserve(left: bool): real {
                    const corner = edgeCornerName(left)
                    let reserve = 0
                    if (CompositorService.isNiri && NiriService.isOverviewHotCornerActive(outputName, corner))
                        reserve = Math.max(reserve, 12)

                    const orbitEnabled = CompositorService.isNiri
                        && (Config.options?.panelFamily ?? "ii") === "ii"
                        && (Config.options?.orbit?.enable ?? true)
                        && (Config.options?.orbit?.hotCornerEnable ?? true)
                    if (orbitEnabled && String(Config.options?.orbit?.hotCorner ?? "topRight") === corner)
                        reserve = Math.max(reserve, Config.options?.orbit?.hotCornerSize ?? 12)

                    const sidebarCornerEnabled = Config.options?.cornerOpen?.enable ?? false
                    const sidebarCornerBottom = Config.options?.cornerOpen?.bottom ?? false
                    if (sidebarCornerEnabled && sidebarCornerBottom === (Config.options?.material?.bar?.bottom ?? false))
                        reserve = Math.max(reserve, Config.options?.cornerOpen?.cornerRegionWidth ?? 20)
                    return reserve
                }

                function syncReservation(): void {
                    reservationShowTimer.stop()
                    reservationHideTimer.stop()
                    if (!autoHideEnabled || !pushWindowsWhenShown) {
                        reservationActive = false
                        return
                    }
                    if (interactionHold) {
                        reservationActive = true
                        return
                    }
                    if (pointerShow)
                        reservationShowTimer.restart()
                    else if (reservationActive)
                        reservationHideTimer.restart()
                }

                onReservationWantedChanged: syncReservation()
                onAutoHideEnabledChanged: syncReservation()
                onPushWindowsWhenShownChanged: syncReservation()
                Component.onCompleted: syncReservation()

                Timer {
                    id: reservationShowTimer
                    interval: Appearance.animationsEnabled ? Appearance.animation.elementMoveEnter.duration : 1
                    onTriggered: {
                        if (barRoot.autoHideEnabled && barRoot.pushWindowsWhenShown && barRoot.reservationWanted)
                            barRoot.reservationActive = true
                    }
                }

                Timer {
                    id: reservationHideTimer
                    interval: Appearance.animationsEnabled ? Appearance.animation.elementMoveEnter.duration : 1
                    onTriggered: {
                        if (!barRoot.reservationWanted)
                            barRoot.reservationActive = false
                    }
                }

                Connections {
                    target: GlobalStates

                    function onActiveContextMenuCountChanged(): void {
                        if (GlobalStates.activeContextMenuCount <= 0) {
                            barRoot.contextMenuHold = false
                        } else if (barRoot.pointerShow || barEdge.hovered) {
                            barRoot.contextMenuHold = true
                        }
                    }

                    function onSidebarLeftOpenChanged(): void {
                        if (!GlobalStates.sidebarLeftOpen) {
                            barRoot.leftSidebarHold = false
                        } else if ((barRoot.pointerShow || barEdge.hovered)
                                && GlobalStates.sidebarLeftPresentationOutput === barRoot.outputName) {
                            barRoot.leftSidebarHold = true
                        }
                    }

                    function onSidebarRightOpenChanged(): void {
                        if (!GlobalStates.sidebarRightOpen) {
                            barRoot.rightSidebarHold = false
                        } else if ((barRoot.pointerShow || barEdge.hovered)
                                && GlobalStates.sidebarRightPresentationOutput === barRoot.outputName) {
                            barRoot.rightSidebarHold = true
                        }
                    }

                    function onMediaControlsOpenChanged(): void {
                        if (!GlobalStates.mediaControlsOpen)
                            barRoot.mediaControlsHold = false
                        else if (barRoot.pointerShow || barEdge.hovered)
                            barRoot.mediaControlsHold = true
                    }

                    function onControlPanelOpenChanged(): void {
                        if (!GlobalStates.controlPanelOpen)
                            barRoot.controlPanelHold = false
                        else if (barRoot.pointerShow || barEdge.hovered)
                            barRoot.controlPanelHold = true
                    }
                }

                // A hidden bar (auto-hide) slides out by margin, which the regions do not follow: drop them meanwhile.
                readonly property bool nativeBlurShown: barContent.nativeBlurActive && barContent.slide === 0
                // Shaped compositor blur; Niri applies the request only inside the
                // actual bar content rather than across the whole layer surface.
                property Region nativeBlurRegion: Region {
                    SurfaceBlurRegion {
                        // Flush with the screen and its hug corners there is no drawn edge to keep the blur under.
                        inset: barContent.backgroundItem.border.width > 0 || barContent.backgroundItem.radius > 0 ? 1 : 0
                        plate: barContent.backgroundItem
                        active: barRoot.nativeBlurShown && !barContent.isIslands
                    }
                    CornerBlurRegion {
                        plate: roundDecorators.item?.leftPlate ?? null
                        active: barRoot.nativeBlurShown && barRoot.hugCorners
                    }
                    CornerBlurRegion {
                        plate: roundDecorators.item?.rightPlate ?? null
                        active: barRoot.nativeBlurShown && barRoot.hugCorners
                    }
                    SurfaceBlurRegion {
                        plate: barContent.nativeBlurLeftIsland
                        active: barRoot.nativeBlurShown && barContent.isIslands
                    }
                    SurfaceBlurRegion {
                        plate: barContent.nativeBlurCenterLeftIsland
                        active: barRoot.nativeBlurShown && barContent.isIslands
                    }
                    SurfaceBlurRegion {
                        plate: barContent.nativeBlurCenterIsland
                        active: barRoot.nativeBlurShown && barContent.isIslands
                    }
                    SurfaceBlurRegion {
                        plate: barContent.nativeBlurCenterRightIsland
                        active: barRoot.nativeBlurShown && barContent.isIslands
                    }
                    SurfaceBlurRegion {
                        plate: barContent.nativeBlurRightIsland
                        active: barRoot.nativeBlurShown && barContent.isIslands
                    }
                }
                // ext-background-effect regions only where the compositor takes them (Niri); Umbriel blurs by layer rules.
                BackgroundEffect.blurRegion: CompositorService.blurRegions ? nativeBlurRegion : null

                anchors {
                    top: !(Config.options?.material?.bar?.bottom ?? false)
                    bottom: (Config.options?.material?.bar?.bottom ?? false)
                    left: true
                    right: true
                }

                margins {
                    right: barRoot.rightDeadPixelWorkaround ? -1 : 0
                    bottom: barRoot.bottomDeadPixelWorkaround ? -1 : 0
                }

                MouseArea  {
                    id: hoverRegion
                    hoverEnabled: true
                    property alias barContent: barContent
                    anchors {
                        fill: parent
                        rightMargin: barRoot.rightDeadPixelWorkaround ? 1 : 0
                        bottomMargin: barRoot.bottomDeadPixelWorkaround ? 1 : 0
                    }

                    Item {
                        id: hoverMaskRegion
                        anchors {
                            fill: barContent
                        }
                    }

                    BarContent {
                        id: barContent

                        property real slide: ((Config.options?.material?.bar?.autoHide?.enable && !barRoot.mustShow)
                            || GlobalStates.coverflowSelectorOpen || !GlobalStates.shellEntryReady) ? -(barRoot.panelSurfaceHeight + barRoot.islandShadowAllowance + barRoot.roundDecoratorAllowance) : 0
                        readonly property real offset: slide - barRoot.implicitHeight * DesktopEditStage.progressFor(barRoot.outputName)
                        Behavior on slide {
                            animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(this)
                        }

                        implicitHeight: barRoot.panelSurfaceHeight
                        anchors {
                            right: parent.right
                            left: parent.left
                            top: parent.top
                            bottom: undefined
                            topMargin: barContent.offset
                            bottomMargin: barRoot.bottomDeadPixelWorkaround ? -1 : 0
                            rightMargin: barRoot.rightDeadPixelWorkaround ? -1 : 0
                        }
                        states: State {
                            name: "bottom"
                            when: (Config.options?.material?.bar?.bottom ?? false)
                            AnchorChanges {
                                target: barContent
                                anchors {
                                    right: parent.right
                                    left: parent.left
                                    top: undefined
                                    bottom: parent.bottom
                                }
                            }
                            PropertyChanges {
                                target: barContent
                                anchors.topMargin: 0
                                anchors.bottomMargin: barContent.offset
                            }
                        }
                    }

                    ShellEditSurfaceFrame {
                        anchors.fill: barContent
                        surfaceId: "iiBar"
                        holes: barContent.editHoles
                        onContextRequested: ShellEditSession.openSheet("bar", "", barRoot.outputName,
                            BarModules.screenRect(barContent, barRoot, barRoot.screen, Config.options?.material?.bar?.bottom ?? false))
                        label: Translation.tr("Bar")
                        active: ShellEditSession.blocksNormalActions(surfaceId)
                        selected: ShellEditSession.selectedSurfaceId === surfaceId
                        lifted: ShellEditSession.liftedSurfaceId === surfaceId
                        slotHint: (Config.options?.material?.bar?.bottom ?? false) ? "bottom" : "top"
                        screenWidth: barRoot.screen?.width ?? 0
                        screenHeight: barRoot.screen?.height ?? 0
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

                    // Round decorators
                    Loader {
                        id: roundDecorators
                        anchors {
                            left: parent.left
                            right: parent.right
                            top: barContent.bottom
                            bottom: undefined
                        }
                        height: Appearance.rounding.screenRounding
                        active: barRoot.hugCorners

                        states: State {
                            name: "bottom"
                            when: (Config.options?.material?.bar?.bottom ?? false)
                            AnchorChanges {
                                target: roundDecorators
                                anchors {
                                    right: parent.right
                                    left: parent.left
                                    top: undefined
                                    bottom: barContent.top
                                }
                            }
                        }

                        sourceComponent: Item {
                            id: hugDecorators
                            property alias leftPlate: leftCorner
                            property alias rightPlate: rightCorner
                            implicitHeight: Appearance.rounding.screenRounding
                            
                            readonly property bool isAurora: Appearance.auroraEverywhere
                            readonly property bool isInir: Appearance.inirEverywhere
                            readonly property bool isBottom: Config.options?.material?.bar?.bottom ?? false
                            // Under Niri's blur the corners wear the strip's own translucent fill.
                            readonly property bool nativeBlur: barContent.nativeBlurActive
                            opacity: barContent.backgroundItem.opacity
                            readonly property color solidColor: !showBarBackground ? "transparent"
                                : nativeBlur ? barContent.backgroundItem.color
                                : (isInir ? Appearance.inir.colLayer0 
                                    : isAurora ? Appearance.aurora.colPopupSurface
                                    : Appearance.colors.colLayer0)
                            
                            // Left corner - solid for Material/Inir, blur for Aurora
                            RoundCorner {
                                id: leftCorner
                                visible: !hugDecorators.isAurora || hugDecorators.nativeBlur
                                anchors {
                                    top: parent.top
                                    bottom: parent.bottom
                                    left: parent.left
                                }

                                implicitSize: Appearance.rounding.screenRounding
                                color: hugDecorators.solidColor

                                corner: RoundCorner.CornerEnum.TopLeft
                                states: State {
                                    name: "bottom"
                                    when: hugDecorators.isBottom
                                    PropertyChanges {
                                        leftCorner.corner: RoundCorner.CornerEnum.BottomLeft
                                    }
                                }
                            }
                            
                            // Right corner - solid for Material/Inir
                            RoundCorner {
                                id: rightCorner
                                visible: !hugDecorators.isAurora || hugDecorators.nativeBlur
                                anchors {
                                    right: parent.right
                                    top: !hugDecorators.isBottom ? parent.top : undefined
                                    bottom: hugDecorators.isBottom ? parent.bottom : undefined
                                }
                                implicitSize: Appearance.rounding.screenRounding
                                color: hugDecorators.solidColor

                                corner: RoundCorner.CornerEnum.TopRight
                                states: State {
                                    name: "bottom"
                                    when: hugDecorators.isBottom
                                    PropertyChanges {
                                        rightCorner.corner: RoundCorner.CornerEnum.BottomRight
                                    }
                                }
                            }
                            
                            // Aurora blur corners
                            Loader {
                                active: hugDecorators.isAurora && !hugDecorators.nativeBlur
                                anchors.fill: parent
                                sourceComponent: Item {
                                    id: auroraCorners
                                    
                                    component AuroraBlurCorner: Item {
                                        id: blurCorner
                                        property int corner: RoundCorner.CornerEnum.TopLeft
                                        property real cornerSize: Appearance.rounding.screenRounding
                                        
                                        readonly property bool isLeft: corner === RoundCorner.CornerEnum.TopLeft || corner === RoundCorner.CornerEnum.BottomLeft
                                        readonly property bool isTop: corner === RoundCorner.CornerEnum.TopLeft || corner === RoundCorner.CornerEnum.TopRight
                                        
                                        width: cornerSize
                                        height: cornerSize
                                        clip: true
                                        
                                        // Solid background matching BarContent
                                        Rectangle {
                                            anchors.fill: parent
                                            color: ColorUtils.applyAlpha((barContent.blendedColors?.colLayer0 ?? Appearance.colors.colLayer0), 1)
                                        }

                                        // Blur background
                                        Image {
                                            id: blurImg
                                            // Position relative to screen
                                            x: blurCorner.isLeft ? 0 : -(barRoot.screen?.width ?? 1920) + blurCorner.cornerSize
                                            y: hugDecorators.isBottom 
                                                ? (-(barRoot.screen?.height ?? 1080) + Appearance.sizes.barHeight)
                                                : (-Appearance.sizes.barHeight)
                                            width: barRoot.screen?.width ?? 1920
                                            height: barRoot.screen?.height ?? 1080
                                            source: barContent.wallpaperUrl
                                            fillMode: Image.PreserveAspectCrop
                                            cache: true
                                            sourceSize.width: barRoot.screen?.width ?? 1920
                                            sourceSize.height: barRoot.screen?.height ?? 1080
                                            asynchronous: true
                                            
                                            // See #159 — skip QML blur when compositor blur covers this layer
                                            layer.enabled: Appearance.effectsEnabled && Appearance.auroraEverywhere && !barContent.nativeBlurActive
                                            layer.effect: MultiEffect {
                                                source: blurImg
                                                anchors.fill: source
                                                contrast: Appearance.aurora.backdropContrast
                                                brightness: Appearance.aurora.backdropBrightness
                                                saturation: Appearance.angelEverywhere
                                                    ? Appearance.angel.blurSaturation
                                                    : (Appearance.effectsEnabled ? Appearance.aurora.backdropSaturation : 0)
                                                blurEnabled: Appearance.effectsEnabled
                                                blurMax: 64
                                                blur: Appearance.effectsEnabled ? 1 : 0
                                            }
                                            
                                            Rectangle {
                                                anchors.fill: parent
                                                color: Appearance.angelEverywhere
                                                    ? ColorUtils.transparentize((barContent.blendedColors?.colLayer0 ?? Appearance.colors.colLayer0Base), Appearance.angel.overlayOpacity)
                                                    : ColorUtils.transparentize((barContent.blendedColors?.colLayer0 ?? Appearance.colors.colLayer0Base), Appearance.aurora.overlayTransparentize)
                                            }
                                        }
                                        
                                        // Mask to corner shape
                                        layer.enabled: Appearance.auroraEverywhere
                                        layer.effect: GE.OpacityMask {
                                            maskSource: RoundCorner {
                                                width: blurCorner.width
                                                height: blurCorner.height
                                                implicitSize: blurCorner.cornerSize
                                                corner: blurCorner.corner
                                                color: "white"
                                            }
                                        }
                                    }
                                    
                                    AuroraBlurCorner {
                                        anchors.left: parent.left
                                        anchors.top: !hugDecorators.isBottom ? parent.top : undefined
                                        anchors.bottom: hugDecorators.isBottom ? parent.bottom : undefined
                                        corner: hugDecorators.isBottom ? RoundCorner.CornerEnum.BottomLeft : RoundCorner.CornerEnum.TopLeft
                                    }
                                    
                                    AuroraBlurCorner {
                                        anchors.right: parent.right
                                        anchors.top: !hugDecorators.isBottom ? parent.top : undefined
                                        anchors.bottom: hugDecorators.isBottom ? parent.bottom : undefined
                                        corner: hugDecorators.isBottom ? RoundCorner.CornerEnum.BottomRight : RoundCorner.CornerEnum.TopRight
                                    }
                                }
                            }
                        }
                    }
                }

                MouseArea {
                    id: autoHideEdgeHover
                    hoverEnabled: true
                    enabled: barRoot.autoHideEnabled
                    readonly property bool inLeftReservedCorner: mouseX < barRoot.edgeCornerReserve(true)
                    readonly property bool inRightReservedCorner: mouseX >= width - barRoot.edgeCornerReserve(false)
                    readonly property bool revealHover: enabled && containsMouse
                        && !inLeftReservedCorner && !inRightReservedCorner && !barRoot.overviewOwnsEdge
                    onPositionChanged: mouse => barEdge.moved(mouse.x, mouse.y)
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: (Config.options?.material?.bar?.bottom ?? false) ? undefined : parent.top
                        bottom: (Config.options?.material?.bar?.bottom ?? false) ? parent.bottom : undefined
                    }
                    height: Config.options?.material?.bar?.autoHide?.hoverRegionWidth ?? 2
                }
            }
        }
    }

    // IPC target "bar" is registered once in shell.qml (always loaded, family-
    // agnostic). Both Bar and VerticalBar are instantiated under the ii family,
    // so a handler here would collide with VerticalBar's and Quickshell would
    // drop one with a "registered but will not be used" warning.

    Loader {
        active: CompositorService.isHyprland
        sourceComponent: Item {
            GlobalShortcut {
                name: "barToggle"
                description: "Toggles bar on press"

                onPressed: {
                    GlobalStates.barOpen = !GlobalStates.barOpen;
                }
            }

            GlobalShortcut {
                name: "barOpen"
                description: "Opens bar on press"

                onPressed: {
                    GlobalStates.barOpen = true;
                }
            }

            GlobalShortcut {
                name: "barClose"
                description: "Closes bar on press"

                onPressed: {
                    GlobalStates.barOpen = false;
                }
            }
        }
    }
}
