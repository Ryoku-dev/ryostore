pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.frame
import inir.modules.ii.kit

// Separate Material 3 bar selected by `bar.appearanceStyle === "m3"`.
// It replaces modules/ii/bar/Bar.qml entirely while active (see ShellIiPanelsImpl),
// so it deliberately registers no IPC target and no GlobalShortcut: "bar" is
// owned by shell.qml and the shortcuts by modules/ii/bar/Bar.qml. Toggling
// GlobalStates.barOpen through either still drives this bar.
Scope {
    id: bar
    property bool showBarBackground: Config.options.material.bar.m3.showBackground

    Variants {
        // For each monitor
        model: {
            const screens = Quickshell.screens;
            const list = Config.options.material.bar.screenList;
            const ready = screens.filter(screen => MaterialFrame.readyOn(screen?.name ?? ""));
            if (!list || list.length === 0)
                return ready;
            const matched = screens.filter(screen => {
                const screenName = screen?.name ?? "";
                return screenName.length > 0 && list.includes(screenName);
            });
            return matched.length > 0 ? matched.filter(screen => ready.includes(screen)) : ready;
        }
        LazyLoader {
            id: barLoader
            active: GlobalStates.barOpen && !GlobalStates.screenLocked
            required property ShellScreen modelData
            component: PanelWindow { // Bar window
                id: barRoot
                screen: barLoader.modelData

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
                readonly property bool framed: MaterialFrame.active
                readonly property bool vertical: BarEdge.vertical
                readonly property bool far: BarEdge.far
                readonly property real framedDepth: Math.max(0, BarEdge.thickness + barContent.offset)
                readonly property var framedBodies: barRoot.framed && MaterialFrame.groupedBar
                    ? barContent.framedSections.map(section => ({
                        edge: MaterialFrame.barEdge,
                        // The contour runs clockwise: the bottom and the left edge count from their far end.
                        center: barRoot.vertical
                            ? (barRoot.far ? barContent.y + section.pos + section.length / 2
                                : barRoot.height - (barContent.y + section.pos + section.length / 2))
                            : (barRoot.far ? barRoot.width - (barContent.x + section.pos + section.length / 2)
                                : barContent.x + section.pos + section.length / 2),
                        span: section.length + 2 * Appearance.sizes.spacingSmall,
                        depth: barRoot.framedDepth, corner: true
                    })) : []
                readonly property real framedReserve: !autoHideEnabled || (pushWindowsWhenShown && reservationActive)
                    ? BarEdge.thickness : 0
                readonly property real layerGap: framed ? 0 : Config.options.material.bar.m3.cornerStyle === 3
                    ? Config.options.material.bar.m3.gapsOut : 0
                readonly property real shownExclusiveZone: BarEdge.exclusiveZone
                // Keep Organic's exterior field inside the layer-shell buffer,
                // while leaving shownExclusiveZone and the input mask untouched.
                readonly property real organicAuraAllowance:
                    (Config.options?.material?.bar?.visualizer?.enable ?? false)
                        && (Config.options?.material?.bar?.visualizer?.type ?? "bars") === "organic"
                        && (Config.options?.material?.bar?.visualizer?.organicFit ?? "auto") === "aura"
                    ? Math.ceil(BarEdge.thickness * 1.75) : 0
                property bool contextMenuHold: false
                property bool leftSidebarHold: false
                property bool rightSidebarHold: false
                property bool mediaControlsHold: false
                property bool controlPanelHold: false
                readonly property bool interactionHold: contextMenuHold || leftSidebarHold
                    || rightSidebarHold || mediaControlsHold || controlPanelHold
                readonly property bool pointerShow: !overviewOwnsEdge && hoverRegion.containsMouse
                property bool mustShow: pointerShow || superShow || ShellEditSession.active || interactionHold
                property bool reservationActive: false
                exclusionMode: ExclusionMode.Ignore
                // With nothing reserved it spans its whole edge all the same: a zone of 0 would lay it out inside the dock's.
                exclusiveZone: framed ? -1 : !autoHideEnabled ? shownExclusiveZone
                    : (pushWindowsWhenShown && reservationActive ? shownExclusiveZone : -1)
                WlrLayershell.namespace: barRoot.vertical ? "quickshell:verticalBar" : "quickshell:bar"
                WlrLayershell.keyboardFocus: !barRoot.desktopEditInput && barContent.editDragging ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
                // Upstream raised the bar to Overlay only while a Hyprland
                // special workspace sat over a fullscreen window. Niri has no
                // special workspace, so the bar stays on Top and fullscreen
                // windows cover it, which is what iNiR's own bar does too.
                WlrLayershell.layer: WlrLayer.Top
                readonly property real surfaceThickness: BarEdge.thickness + Appearance.rounding.screenRounding
                    + (barRoot.autoHideEnabled ? barRoot.layerGap : 0)
                    + barRoot.organicAuraAllowance
                // Both ways, though the stretched one is ignored: turning the bar live moves the anchors one by one, and a
                // zero size between them is a protocol error that ends the shell.
                implicitWidth: barRoot.surfaceThickness
                implicitHeight: barRoot.surfaceThickness
                // When Overlay-layer, bar shares a layer with the screen-corner click zones (ScreenCorners.qml)
                // and same-layer overlap is resolved by stacking, not layer priority - bar was winning and
                // swallowing the tiny corner-open hit rects. Carve them out of the bar's own mask so clicks
                // reach the corners underneath. Only relevant on the edge the bar and corners share.
                // The corner-open cutout only mattered while the bar was raised
                // to Overlay and shared a layer with the screen-corner click
                // zones. On Top layer the corners are already above it.
                property int cornerOpenCutHeight: autoHideEnabled
                    ? Math.max(1, Config.options?.material?.bar?.autoHide?.hoverRegionWidth ?? 2) + layerGap : 0
                readonly property bool desktopEditInput: GlobalStates.widgetEditMode || DesktopEditStage.progressFor(barRoot.outputName) > 0
                mask: Region {
                    item: barRoot.desktopEditInput ? null : hoverMaskRegion
                    // Keep a fixed screen-edge hit strip while barContent is
                    // translated off-screen. Anchoring the only hit region to
                    // the moving bar made M3 hide correctly but unable to reveal
                    // reliably on some layer-shell/compositor combinations.
                    Region {
                        item: barRoot.desktopEditInput ? null : autoHideEdgeRegion
                    }
                    Region {
                        intersection: Intersection.Subtract
                        readonly property real cutWidth: barRoot.vertical ? barRoot.cornerOpenCutHeight : barRoot.edgeCornerReserve(true)
                        readonly property real cutHeight: barRoot.vertical ? barRoot.edgeCornerReserve(true) : barRoot.cornerOpenCutHeight
                        x: barRoot.vertical && barRoot.far ? barRoot.width - cutWidth : 0
                        y: !barRoot.vertical && barRoot.far ? barRoot.height - cutHeight : 0
                        width: cutWidth
                        height: cutHeight
                    }
                    Region {
                        intersection: Intersection.Subtract
                        readonly property real cutWidth: barRoot.vertical ? barRoot.cornerOpenCutHeight : barRoot.edgeCornerReserve(false)
                        readonly property real cutHeight: barRoot.vertical ? barRoot.edgeCornerReserve(false) : barRoot.cornerOpenCutHeight
                        x: barRoot.vertical && !barRoot.far ? 0 : barRoot.width - cutWidth
                        y: !barRoot.vertical && !barRoot.far ? 0 : barRoot.height - cutHeight
                        width: cutWidth
                        height: cutHeight
                    }
                }
                color: "transparent"
                readonly property string blurBackend: !framed && showBarBackground && !Appearance.gameModeMinimal
                    ? Appearance.blurBackendFor("bar", Appearance.blurTopology.islandsUnion) : "off"
                readonly property bool nativeBlurActive: blurBackend === "compositor"
                // Auto-hide moves the bar by position, which the regions do not follow: keep them only at rest, shown.
                readonly property bool nativeBlurShown: nativeBlurActive && barContent.slide === (autoHideEnabled ? layerGap : 0)
                property Region nativeBlurRegion: Region {
                    SurfaceBlurRegions {
                        surfaces: barContent.blurItems
                        inset: barContent.blurInset
                        active: barRoot.nativeBlurShown
                    }
                    CornerBlurRegion {
                        plate: startPillCorner
                        active: barRoot.nativeBlurShown && startPillCorner.visible
                    }
                    CornerBlurRegion {
                        plate: endPillCorner
                        active: barRoot.nativeBlurShown && endPillCorner.visible
                    }
                    CornerBlurRegion {
                        plate: startHugCorner
                        active: barRoot.nativeBlurShown && startHugCorner.visible
                    }
                    CornerBlurRegion {
                        plate: endHugCorner
                        active: barRoot.nativeBlurShown && endHugCorner.visible
                    }
                }
                BackgroundEffect.blurRegion: CompositorService.blurRegions && nativeBlurActive ? nativeBlurRegion : null

                // The screen corner at the bar's start (left or top) or end.
                function edgeCornerName(start: bool): string {
                    if (vertical)
                        return (start ? "top" : "bottom") + (far ? "Right" : "Left")
                    return (far ? "bottom" : "top") + (start ? "Left" : "Right")
                }

                function edgeCornerReserve(start: bool): real {
                    if (!autoHideEnabled)
                        return 0
                    const corner = edgeCornerName(start)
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
                    if (sidebarCornerEnabled && sidebarCornerBottom === corner.startsWith("bottom"))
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

                onPointerShowChanged: syncReservation()
                onInteractionHoldChanged: syncReservation()
                onAutoHideEnabledChanged: syncReservation()
                onPushWindowsWhenShownChanged: syncReservation()
                Component.onCompleted: {
                    syncReservation()
                    if (framed) MaterialFrame.register("bars", outputName, barRoot)
                }
                Component.onDestruction: MaterialFrame.unregister("bars", outputName, barRoot)

                Timer {
                    id: reservationShowTimer
                    interval: Appearance.animationsEnabled ? Appearance.animation.elementMoveEnter.duration : 1
                    onTriggered: {
                        if (barRoot.autoHideEnabled && barRoot.pushWindowsWhenShown
                                && (barRoot.pointerShow || barRoot.interactionHold))
                            barRoot.reservationActive = true
                    }
                }

                Timer {
                    id: reservationHideTimer
                    interval: Appearance.animationsEnabled ? Appearance.animation.elementMoveEnter.duration : 1
                    onTriggered: {
                        if (!barRoot.pointerShow && !barRoot.interactionHold)
                            barRoot.reservationActive = false
                    }
                }

                Connections {
                    target: GlobalStates
                    function onActiveContextMenuCountChanged(): void {
                        if (GlobalStates.activeContextMenuCount <= 0)
                            barRoot.contextMenuHold = false
                        else if (barRoot.pointerShow)
                            barRoot.contextMenuHold = true
                    }
                    function onSidebarLeftOpenChanged(): void {
                        if (!GlobalStates.sidebarLeftOpen)
                            barRoot.leftSidebarHold = false
                        else if (barRoot.pointerShow
                                && GlobalStates.sidebarLeftPresentationOutput === barRoot.outputName)
                            barRoot.leftSidebarHold = true
                    }
                    function onSidebarRightOpenChanged(): void {
                        if (!GlobalStates.sidebarRightOpen)
                            barRoot.rightSidebarHold = false
                        else if (barRoot.pointerShow
                                && GlobalStates.sidebarRightPresentationOutput === barRoot.outputName)
                            barRoot.rightSidebarHold = true
                    }
                    function onMediaControlsOpenChanged(): void {
                        if (!GlobalStates.mediaControlsOpen)
                            barRoot.mediaControlsHold = false
                        else if (barRoot.pointerShow)
                            barRoot.mediaControlsHold = true
                    }
                    function onControlPanelOpenChanged(): void {
                        if (!GlobalStates.controlPanelOpen)
                            barRoot.controlPanelHold = false
                        else if (barRoot.pointerShow)
                            barRoot.controlPanelHold = true
                    }
                }

                Item {
                    id: autoHideEdgeRegion
                    readonly property real depth: barRoot.autoHideEnabled
                        ? Math.max(1, Config.options?.material?.bar?.autoHide?.hoverRegionWidth ?? 2) + barRoot.layerGap : 0
                    x: barRoot.vertical && barRoot.far ? parent.width - width : 0
                    y: !barRoot.vertical && barRoot.far ? parent.height - height : 0
                    width: barRoot.vertical ? depth : parent.width
                    height: barRoot.vertical ? parent.height : depth
                }

                // Positioning
                anchors {
                    top: BarEdge.edge !== "bottom"
                    bottom: BarEdge.edge !== "top"
                    left: BarEdge.edge !== "right"
                    right: BarEdge.edge !== "left"
                }

                readonly property bool deadPixel: Config.options.interactions.deadPixelWorkaround.enable
                readonly property real shownGap: barRoot.autoHideEnabled ? 0 : barRoot.layerGap
                margins {
                    top: BarEdge.edge === "top" ? barRoot.shownGap : 0
                    left: BarEdge.edge === "left" ? barRoot.shownGap : 0
                    right: (barRoot.deadPixel && barRoot.anchors.right ? -1 : 0)
                        + (BarEdge.edge === "right" ? barRoot.shownGap : 0)
                    bottom: (barRoot.deadPixel && barRoot.anchors.bottom ? -1 : 0)
                        + (BarEdge.edge === "bottom" ? barRoot.shownGap : 0)
                }

                MouseArea {
                    id: hoverRegion
                    hoverEnabled: true
                    anchors {
                        fill: parent
                        rightMargin: barRoot.deadPixel && barRoot.anchors.right ? 1 : 0
                        bottomMargin: barRoot.deadPixel && barRoot.anchors.bottom ? 1 : 0
                    }

                    Item {
                        id: hoverMaskRegion
                        readonly property real reach: Config.options.material.bar.autoHide.hoverRegionWidth
                        anchors {
                            fill: barContent
                            topMargin: barRoot.vertical ? 0 : -reach
                            bottomMargin: barRoot.vertical ? 0 : -reach
                            leftMargin: barRoot.vertical ? -reach : 0
                            rightMargin: barRoot.vertical ? -reach : 0
                        }
                    }

                    BarContent {
                        id: barContent
                        framed: barRoot.framed
                        blurBackend: barRoot.blurBackend

                        readonly property real hidden: BarEdge.thickness + (hoverRegion.hugs ? Appearance.rounding.screenRounding : 0)
                        property real slide: barRoot.autoHideEnabled ? (!barRoot.mustShow ? -hidden : barRoot.layerGap) : 0
                        readonly property real editProgress: DesktopEditStage.progressFor(barRoot.outputName)
                        readonly property real offset: slide - (barRoot.framed ? 0 : barRoot.surfaceThickness * editProgress)
                        opacity: barRoot.framed ? 1 - editProgress : 1
                        Behavior on slide {
                            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                        }
                        readonly property real endInset: barRoot.framed ? MaterialFrame.band : 0
                        readonly property real overshoot: barRoot.deadPixel && !barRoot.framed ? 1 : 0

                        x: !barRoot.vertical ? endInset : barRoot.far ? parent.width - width - offset : offset
                        y: barRoot.vertical ? endInset : barRoot.far ? parent.height - height - offset : offset
                        width: barRoot.vertical ? BarEdge.thickness : parent.width - 2 * endInset + overshoot
                        height: barRoot.vertical ? parent.height - 2 * endInset + overshoot : BarEdge.thickness
                    }

                    // The concave pieces of a hugging bar: past its ends on the desktop's side, or beside a lone centre
                    // pill on the screen's edge. All wear the plate's own fill, so they read as one surface.
                    WallpaperFrostSource {
                        id: hugFrost
                        active: barContent.huggingFrost && hoverRegion.hugs
                        blur: barContent.hugBlur
                        blurMax: barContent.hugBlurMax
                        saturation: barContent.hugSaturation
                        contrast: barContent.hugContrast
                        brightness: barContent.hugBrightness
                    }
                    component HugCorner: RoundCorner {
                        id: hug
                        implicitSize: Appearance.rounding.screenRounding
                        wallpaperFill: hugFrost.ready ? hugFrost.texture : null
                        wallpaperOrigin: {
                            void hug.x; void hug.y
                            const pos = hug.mapToItem(null, 0, 0)
                            return Qt.point(pos.x + (barRoot.vertical && barRoot.far ? barRoot.screen.width - barRoot.width : 0),
                                pos.y + (!barRoot.vertical && barRoot.far ? barRoot.screen.height - barRoot.height : 0))
                        }
                        color: barContent.huggingFrost
                            ? (hugFrost.ready ? Qt.alpha(Appearance.colors.colLayer0Base, barContent.hugTint) : Appearance.colors.colLayer0)
                            : barContent.glassFill
                    }
                    readonly property bool hugs: !barRoot.framed && bar.showBarBackground && barContent.cornerStyle === 0

                    HugCorner {
                        id: startPillCorner
                        visible: hoverRegion.hugs && barContent.centerOnly
                        x: barRoot.vertical ? (barRoot.far ? barContent.x + barContent.width - width : barContent.x)
                            : barContent.x + barContent.centerPillPos - width
                        y: barRoot.vertical ? barContent.y + barContent.centerPillPos - height
                            : (barRoot.far ? barContent.y + barContent.height - height : barContent.y)
                        corner: ({ top: RoundCorner.CornerEnum.TopRight, bottom: RoundCorner.CornerEnum.BottomRight,
                            left: RoundCorner.CornerEnum.BottomLeft, right: RoundCorner.CornerEnum.BottomRight })[BarEdge.edge]
                    }
                    HugCorner {
                        id: endPillCorner
                        visible: startPillCorner.visible
                        x: barRoot.vertical ? startPillCorner.x
                            : barContent.x + barContent.centerPillPos + barContent.centerPillLength
                        y: barRoot.vertical ? barContent.y + barContent.centerPillPos + barContent.centerPillLength
                            : startPillCorner.y
                        corner: ({ top: RoundCorner.CornerEnum.TopLeft, bottom: RoundCorner.CornerEnum.BottomLeft,
                            left: RoundCorner.CornerEnum.TopLeft, right: RoundCorner.CornerEnum.TopRight })[BarEdge.edge]
                    }
                    HugCorner {
                        id: startHugCorner
                        visible: hoverRegion.hugs && !barContent.centerOnly
                        x: !barRoot.vertical ? 0 : barRoot.far ? barContent.x - width : barContent.x + barContent.width
                        y: barRoot.vertical ? 0 : barRoot.far ? barContent.y - height : barContent.y + barContent.height
                        corner: ({ top: RoundCorner.CornerEnum.TopLeft, bottom: RoundCorner.CornerEnum.BottomLeft,
                            left: RoundCorner.CornerEnum.TopLeft, right: RoundCorner.CornerEnum.TopRight })[BarEdge.edge]
                    }
                    HugCorner {
                        id: endHugCorner
                        visible: startHugCorner.visible
                        x: barRoot.vertical ? startHugCorner.x : parent.width - width
                        y: barRoot.vertical ? parent.height - height : startHugCorner.y
                        corner: ({ top: RoundCorner.CornerEnum.TopRight, bottom: RoundCorner.CornerEnum.BottomRight,
                            left: RoundCorner.CornerEnum.BottomLeft, right: RoundCorner.CornerEnum.BottomRight })[BarEdge.edge]
                    }
                }
            }
        }
    }

}
