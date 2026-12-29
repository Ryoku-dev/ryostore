pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.UPower
import QtQuick.Effects
import Qt5Compat.GraphicalEffects as GE
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions

Scope {
    id: bar
    property bool showBarBackground: Config.options?.material?.bar?.showBackground ?? true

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
            // Kept while arranging: the bar slides out over its edge and back, never rebuilt.
            active: GlobalStates.barOpen && !GlobalStates.screenLocked
            required property ShellScreen modelData
            component: PanelWindow { // Bar window
                id: barRoot
                screen: barLoader.modelData
                visible: true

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
                property bool mustShow: hoverRegion.containsMouse || superShow
                    || ShellEditSession.active
                // Same transparent render headroom as the horizontal bar, on
                // the desktop-facing side. The explicit exclusiveZone below is
                // deliberately unchanged so Organic never relayouts windows.
                readonly property real organicAuraAllowance:
                    (Config.options?.material?.bar?.visualizer?.enable ?? false)
                        && (Config.options?.material?.bar?.visualizer?.type ?? "bars") === "organic"
                        && (Config.options?.material?.bar?.visualizer?.organicFit ?? "auto") === "aura"
                    ? Math.ceil(Appearance.sizes.verticalBarWidth * 1.75) : 0
                exclusionMode: ExclusionMode.Ignore
                // With nothing reserved it spans its whole edge all the same: a zone of 0 would lay it out inside the dock's.
                exclusiveZone:
                    (GlobalStates.coverflowSelectorOpen || (Config?.options.material.bar.autoHide.enable && (!mustShow || !Config?.options.material.bar.autoHide.pushWindows))) ? -1 :
                    Appearance.sizes.baseVerticalBarWidth + ((Config.options?.material?.bar?.cornerStyle ?? 0) === 1 ? Appearance.sizes.hyprlandGapsOut : 0)
                WlrLayershell.namespace: "quickshell:verticalBar"
                // Default Top layer ON PURPOSE: fullscreen surfaces render
                // above Top, so videos/games naturally cover the bar. Overlay
                // would draw the bar over fullscreen content (GameMode only
                // detects games, not videos).
                implicitWidth: Appearance.sizes.verticalBarWidth + Appearance.rounding.screenRounding
                    + barRoot.organicAuraAllowance
                Item { id: emptyMask; width: 0; height: 0 }
                readonly property bool desktopEditInput: GlobalStates.widgetEditMode || DesktopEditStage.progressFor(barRoot.screen?.name ?? "") > 0
                mask: Region {
                    item: barRoot.desktopEditInput ? null : hoverMaskRegion
                    // The strip that calls a hidden bar back, wherever the bar itself has gone.
                    Region { item: barRoot.desktopEditInput ? null : edgeStrip }
                }
                color: "transparent"

                // A hidden bar (auto-hide) slides out by margin, which the regions do not follow: drop them meanwhile.
                readonly property bool nativeBlurShown: barContent.nativeBlurActive && barContent.slide === 0
                property Region nativeBlurRegion: Region {
                    SurfaceBlurRegion {
                        // Flush with the screen and its hug corners there is no drawn edge to keep the blur under.
                        inset: barContent.backgroundItem.border.width > 0 || barContent.backgroundItem.radius > 0 ? 1 : 0
                        plate: barContent.backgroundItem
                        active: barRoot.nativeBlurShown
                    }
                    CornerBlurRegion {
                        plate: roundDecorators.item?.topPlate ?? null
                        active: barRoot.nativeBlurShown && roundDecorators.active
                    }
                    CornerBlurRegion {
                        plate: roundDecorators.item?.bottomPlate ?? null
                        active: barRoot.nativeBlurShown && roundDecorators.active
                    }
                }
                // ext-background-effect regions only where the compositor takes them (Niri); Umbriel blurs by layer rules.
                BackgroundEffect.blurRegion: CompositorService.blurRegions ? nativeBlurRegion : null

                anchors {
                    left: !(Config.options?.material?.bar?.bottom ?? false)
                    right: (Config.options?.material?.bar?.bottom ?? false)
                    top: true
                    bottom: true
                }

                // Focus grab is handled by layer shell (PanelWindow)

                MouseArea  {
                    id: hoverRegion
                    hoverEnabled: true
                    anchors.fill: parent

                    Item {
                        id: hoverMaskRegion
                        anchors {
                            fill: barContent
                            leftMargin: -(Config.options?.material?.bar?.autoHide?.hoverRegionWidth ?? 2)
                            rightMargin: -(Config.options?.material?.bar?.autoHide?.hoverRegionWidth ?? 2)
                        }
                    }

                    Item {
                        id: edgeStrip
                        x: (Config.options?.material?.bar?.bottom ?? false) ? parent.width - width : 0
                        width: !(Config.options?.material?.bar?.autoHide?.enable ?? false) ? 0
                            : Math.max(1, Config.options?.material?.bar?.autoHide?.hoverRegionWidth ?? 2)
                        height: parent.height
                    }

                    VerticalBarContent {
                        id: barContent

                        property real slide: ((Config.options?.material?.bar?.autoHide?.enable && !barRoot.mustShow)
                            || GlobalStates.coverflowSelectorOpen || !GlobalStates.shellEntryReady) ? -(Appearance.sizes.verticalBarWidth + (roundDecorators.active ? Appearance.rounding.screenRounding : 0)) : 0
                        readonly property real offset: slide - barRoot.implicitWidth * DesktopEditStage.progressFor(barRoot.screen?.name ?? "")
                        Behavior on slide {
                            animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(this)
                        }

                        implicitWidth: Appearance.sizes.verticalBarWidth
                        anchors {
                            top: parent.top
                            bottom: parent.bottom
                            left: parent.left
                            right: undefined
                            leftMargin: barContent.offset
                            rightMargin: 0
                        }
                        states: State {
                            name: "right"
                            when: (Config.options?.material?.bar?.bottom ?? false)
                            AnchorChanges {
                                target: barContent
                                anchors {
                                    top: parent.top
                                    bottom: parent.bottom
                                    left: undefined
                                    right: parent.right
                                }
                            }
                            PropertyChanges {
                                target: barContent
                                anchors.topMargin: 0
                                anchors.rightMargin: barContent.offset
                            }
                        }
                    }

                    ShellEditSurfaceFrame {
                        anchors.fill: barContent
                        surfaceId: "iiBar"
                        label: Translation.tr("Bar")
                        active: ShellEditSession.blocksNormalActions(surfaceId)
                        selected: ShellEditSession.selectedSurfaceId === surfaceId
                        lifted: ShellEditSession.liftedSurfaceId === surfaceId
                        slotHint: (Config.options?.material?.bar?.bottom ?? false) ? "right" : "left"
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
                            top: parent.top
                            bottom: parent.bottom
                            left: barContent.right
                            right: undefined
                        }
                        width: Appearance.rounding.screenRounding
                        active: showBarBackground && (Config.options?.material?.bar?.cornerStyle ?? 0) === 0 && !Appearance.zzzEverywhere
                            && !(Config.options?.material?.bar?.appearanceStyle === "islands")

                        states: State {
                            name: "right"
                            when: (Config.options?.material?.bar?.bottom ?? false)
                            AnchorChanges {
                                target: roundDecorators
                                anchors {
                                    top: parent.top
                                    bottom: parent.bottom
                                    left: undefined
                                    right: barContent.left
                                }
                            }
                        }

                        sourceComponent: Item {
                            id: hugDecorators
                            property alias topPlate: topCorner
                            property alias bottomPlate: bottomCorner
                            implicitHeight: Appearance.rounding.screenRounding
                            opacity: barContent.backgroundItem.opacity
                            // Under the compositor's blur the corners wear the strip's own translucent fill.
                            readonly property bool nativeBlur: barContent.nativeBlurActive

                            readonly property bool isInir: Appearance.inirEverywhere
                            readonly property bool isAurora: Appearance.auroraEverywhere
                            readonly property bool isRight: Config.options?.material?.bar?.bottom ?? false
                            // Color must match the bar background color exactly
                            readonly property color solidColor: showBarBackground
                                ? nativeBlur ? barContent.backgroundItem.color
                                : (isInir ? Appearance.inir.colLayer0
                                    : isAurora ? Appearance.aurora.colPopupSurface
                                    : Appearance.colors.colLayer0)
                                : "transparent"

                            // Top corner - solid for Material/Inir
                            RoundCorner {
                                id: topCorner
                                visible: !hugDecorators.isAurora || hugDecorators.nativeBlur
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    top: parent.top
                                }

                                implicitSize: Appearance.rounding.screenRounding
                                color: hugDecorators.solidColor

                                corner: RoundCorner.CornerEnum.TopLeft
                                states: State {
                                    name: "right"
                                    when: hugDecorators.isRight
                                    PropertyChanges {
                                        topCorner.corner: RoundCorner.CornerEnum.TopRight
                                    }
                                }
                            }

                            // Bottom corner - solid for Material/Inir
                            RoundCorner {
                                id: bottomCorner
                                visible: !hugDecorators.isAurora || hugDecorators.nativeBlur
                                anchors {
                                    bottom: parent.bottom
                                    left: !hugDecorators.isRight ? parent.left : undefined
                                    right: hugDecorators.isRight ? parent.right : undefined
                                }
                                implicitSize: Appearance.rounding.screenRounding
                                color: hugDecorators.solidColor

                                corner: RoundCorner.CornerEnum.BottomLeft
                                states: State {
                                    name: "right"
                                    when: hugDecorators.isRight
                                    PropertyChanges {
                                        bottomCorner.corner: RoundCorner.CornerEnum.BottomRight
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
                                            // Position relative to screen for vertical bar
                                            x: hugDecorators.isRight
                                                ? (-(barRoot.screen?.width ?? 1920) + Appearance.sizes.verticalBarWidth)
                                                : (-Appearance.sizes.verticalBarWidth)
                                            y: blurCorner.isTop ? 0 : -(barRoot.screen?.height ?? 1080) + blurCorner.cornerSize
                                            width: barRoot.screen?.width ?? 1920
                                            height: barRoot.screen?.height ?? 1080
                                            source: Wallpapers.effectiveWallpaperUrl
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
                                        layer.enabled: true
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
                                        anchors.left: !hugDecorators.isRight ? parent.left : undefined
                                        anchors.right: hugDecorators.isRight ? parent.right : undefined
                                        anchors.top: parent.top
                                        corner: hugDecorators.isRight ? RoundCorner.CornerEnum.TopRight : RoundCorner.CornerEnum.TopLeft
                                    }

                                    AuroraBlurCorner {
                                        anchors.left: !hugDecorators.isRight ? parent.left : undefined
                                        anchors.right: hugDecorators.isRight ? parent.right : undefined
                                        anchors.bottom: parent.bottom
                                        corner: hugDecorators.isRight ? RoundCorner.CornerEnum.BottomRight : RoundCorner.CornerEnum.BottomLeft
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // IPC target "bar" is registered once in shell.qml (always loaded, family-
    // agnostic). See the note in Bar.qml — both bars coexist under the ii
    // family, so a handler here would collide with the horizontal bar's.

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
