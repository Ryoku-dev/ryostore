import QtQuick
import Quickshell
import shell.barkit as Kit
import Ryoku.Ui.Singletons as RyokuUi
import Quickshell.Wayland
import "../../../../Core"
import "../../../../Core/Components"
import "../../../../Core/Services"
import "../.."
import "../../Components"
import "../Edge"

PanelWindow {
    id: root

    required property var notificationService
    required property real slideProgress
    property bool isShellReady: false
    property string activeBarStyle: "convex"
    // The cached settings are read asynchronously, so barStyle still holds its
    // "convex" default for the first frames. Require settingsLoaded so the
    // convex surface (content and mask) never flashes before the saved style
    // is known.
    readonly property bool desktopActive: SettingsService.settingsLoaded && SettingsService.usesBottomDrawer && !DisplayProfileService.gameModeActive
    readonly property bool isExiting: !desktopActive
    property int barHeight: BarStyleConfig.barHeight("convex")
    property real animatedBarHeight: barHeight
    property int bezelSize: Constants.sizeXs
    property bool hasFullscreen: RyokuUi.Wm.outputHasFullscreen(root.screen ? root.screen.name : "")
    property real fsTransitionProg: hasFullscreen ? 0 : 1
    readonly property bool needsFocus: root.desktopActive && (SettingsService.barEdgeMode
        ? AppState.isFocusWidget(convexPanels.drawerWidget)
        : AppState.isFocusWidgetOpen && convexPanels.hasAnyDrawerOpen)

    function triggerStyleSwitch() {
        root.activeBarStyle = SettingsService.barStyle;
    }

    WlrLayershell.layer: CompositorService.isNiri && needsFocus ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: {
        if (!needsFocus)
            return WlrKeyboardFocus.None;

        return CompositorService.isHyprland ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.Exclusive;
    }
    color: "transparent"
    Component.onCompleted: {
        activeBarStyle = SettingsService.barStyle;
        Qt.callLater(() => {
            isShellReady = true;
        });
    }
    Connections {
        function onSettingsLoadedChanged() {
            if (SettingsService.settingsLoaded)
                root.activeBarStyle = SettingsService.barStyle;

        }

        function onBarStyleChanged() {
            if (SettingsService.settingsLoaded && (root.activeBarStyle === "edge" || SettingsService.barEdgeMode))
                AppState.closeAllWidgets();
            root.activeBarStyle = SettingsService.barStyle;
        }

        target: SettingsService
    }

    Kit.FocusGrab {
        id: surfaceFocusGrab

        active: root.focusable
        windows: [root]
        onCleared: {
            if (AppState.activeWidget !== "")
                AppState.activeWidget = "";
        }
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    ConvexExclusions {
        hasFullscreen: root.hasFullscreen
        barHeight: root.barHeight
        bezelSize: Constants.sizeXs
        isExiting: root.isExiting
    }

    Item {
        id: unifiedShadowGroup

        anchors.fill: parent
        opacity: root.isConvexMode ? 1 : 0
        visible: root.isConvexMode || opacity > 0.001
        layer.enabled: CompositorService.shellShadow && !DisplayProfileService.gameModeActive && (SystemInfoService.powerProfile !== "power-saver")

        ConvexPanels {
            id: convexPanels

            enabled: root.desktopActive
            z: 1
            anchors.fill: parent
            barHeight: root.barHeight
            bezelSize: root.bezelSize
            notificationService: root.notificationService
        }

        Loader {
            id: feedback
            anchors.fill: parent
            z: 5
            active: root.desktopActive && SettingsService.barEdgeMode
            sourceComponent: EdgeFeedback {
                notificationService: root.notificationService
            }
        }

        ConvexFrameBezel {
            id: shellFrameContainer

            z: 10
            hasFrame: !SettingsService.barEdgeMode
            isShellReady: root.isShellReady
            barHeight: Math.round(root.animatedBarHeight)
            activeBarStyle: root.activeBarStyle
            bezelSize: root.bezelSize
            fsTransitionProg: root.fsTransitionProg
        }

        Item {
            id: barContainer

            property QtObject activeItem: convexLoader.item

            z: 20
            anchors.top: parent.top
            anchors.topMargin: -(1 - root.slideProgress) * (height + Constants.sizeXs)
            anchors.horizontalCenter: parent.horizontalCenter
            width: SettingsService.barEdgeMode ? Math.round(parent.width * Constants.edgeBarWidthRatio) : parent.width
            height: (activeItem && (activeItem.centerHeight || 0) > root.barHeight) ? activeItem.centerHeight : root.barHeight
            transformOrigin: Item.Top
            opacity: root.fsTransitionProg
            visible: opacity > 0.01

            Loader {
                id: convexLoader

                anchors.fill: parent
                active: root.desktopActive || unifiedShadowGroup.opacity > 0.001
                visible: true
                source: SettingsService.barStyle === "island" ? "" : (SettingsService.barEdgeMode ? "../Edge/EdgeBar.qml" : "ConvexBar.qml")
                onLoaded: {
                    if (item) {
                        item.notificationService = root.notificationService;
                        item.mainPanelWidget = Qt.binding(() => {
                            return convexPanels.dashboardWidget;
                        });
                        item.controlCenterWidget = Qt.binding(() => {
                            return convexPanels.controlCenterWidget;
                        });
                        item.notificationsCenterWidget = Qt.binding(() => {
                            return convexPanels.notificationsCenterWidget;
                        });
                    }
                }
            }

        }

        Behavior on opacity {
            enabled: root.slideProgress === 1 && SettingsService.barStyle !== "island"
            NumberAnimation {
                duration: Constants.animFast
                easing.type: Easing.OutCubic
            }

        }

        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(Theme.shadow.r, Theme.shadow.g, Theme.shadow.b, Theme.isDark ? 1 : Math.min(1, Theme.shadow.a * 1.6))
            blurMax: CompositorService.shellShadowRange
            shadowBlur: 1
            shadowVerticalOffset: 0
            shadowHorizontalOffset: 0
        }

    }

    Behavior on fsTransitionProg {
        NumberAnimation {
            duration: Constants.animNormal
            easing.type: Easing.InOutCubic
        }

    }

    BackgroundEffect.blurRegion: CompositorService.isNiri ? convexBlur : null

    property Region convexBlur: Region {
        readonly property var barShape: barContainer.activeItem?.blurShape
        readonly property bool barVisible: root.isConvexMode && barShape
            && barContainer.opacity * Theme.bg.a >= 0.45

        // The frame is a rounded cutout. Subtract it before adding the panels.
        Region {
            id: frameBlur
            readonly property bool shown: root.isConvexMode && shellFrameContainer.opacity * Theme.bg.a >= 0.45
            readonly property real bezel: shellFrameContainer.bezelSize * shellFrameContainer.fsTransitionProg
            readonly property real offset: shellFrameContainer.expandOffset
            y: shellFrameContainer.y
            width: shown ? shellFrameContainer.width : 0
            height: shown ? shellFrameContainer.height : 0

            Region {
                intersection: Intersection.Subtract
                x: frameBlur.bezel - frameBlur.offset
                y: frameBlur.y - frameBlur.offset
                width: Math.max(0, frameBlur.width - 2 * x)
                height: Math.max(0, frameBlur.height - frameBlur.bezel + 2 * frameBlur.offset)
                radius: shellFrameContainer.innerRadius
            }
        }
        Region {
            width: convexBlur.barVisible ? root.width : 0
            height: convexBlur.barShape?.topBezel ?? 0
        }
        Region {
            width: convexBlur.barVisible ? Math.max(0, convexBlur.barShape.leftW - convexBlur.barShape.flareWidth) : 0
            height: convexBlur.barShape?.baseHeight ?? 0
            bottomRightRadius: convexBlur.barShape?.bottomRadius ?? 0
        }
        Region {
            width: convexBlur.barVisible ? Math.max(0, convexBlur.barShape.rightW - convexBlur.barShape.flareWidth) : 0
            x: root.width - width
            height: convexBlur.barShape?.baseHeight ?? 0
            bottomLeftRadius: convexBlur.barShape?.bottomRadius ?? 0
        }
        Region {
            readonly property real flare: convexBlur.barShape?.flareWidth ?? 0
            x: (convexBlur.barShape?.centerX ?? 0) + flare
            width: convexBlur.barVisible ? Math.max(0, convexBlur.barShape.centerW - 2 * flare) : 0
            height: convexBlur.barShape?.centerHeight ?? 0
            bottomLeftRadius: convexBlur.barShape?.centerBottomRadius ?? 0
            bottomRightRadius: bottomLeftRadius
        }
        SurfaceBlurRegion {
            surfaceItem: convexPanels.leftBlurItem
            cornerRadius: surfaceItem?.cornerRadius ?? 0
        }
        SurfaceBlurRegion {
            surfaceItem: convexPanels.rightBlurItem
            cornerRadius: surfaceItem?.cornerRadius ?? 0
        }
        SurfaceBlurRegion {
            surfaceItem: convexPanels.bottomBlurItem
            cornerRadius: surfaceItem?.cornerRadius ?? 0
        }
    }

    mask: Region {
        Region {
            item: feedback.item?.popup.visible ? feedback.item.popup : null
        }
        EdgeBarRegion {
            bar: barContainer
            shown: root.desktopActive && SettingsService.barEdgeMode && barContainer.visible
        }
        // Convex top border and bar
        Region {
            x: 0
            y: barContainer.y
            width: root.desktopActive && SettingsService.barConvexMode ? root.width : 0
            height: root.desktopActive ? (root.barHeight * root.fsTransitionProg) : 0
        }

        // Left border
        Region {
            x: 0
            y: root.barHeight * root.fsTransitionProg
            width: root.desktopActive ? (root.bezelSize * root.fsTransitionProg) : 0
            height: root.desktopActive ? root.height : 0
        }

        // Right border
        Region {
            x: root.width - (root.bezelSize * root.fsTransitionProg)
            y: root.barHeight * root.fsTransitionProg
            width: root.desktopActive ? (root.bezelSize * root.fsTransitionProg) : 0
            height: root.desktopActive ? root.height : 0
        }

        // Bottom border
        Region {
            x: root.bezelSize * root.fsTransitionProg
            y: root.height - (root.bezelSize * root.fsTransitionProg)
            width: root.desktopActive ? (root.width - (2 * root.bezelSize * root.fsTransitionProg)) : 0
            height: root.desktopActive ? (root.bezelSize * root.fsTransitionProg) : 0
        }

        // Active Panels Overlay (Full Screen for Clicks/Focus)
        Region {
            property bool isActive: root.desktopActive && (convexPanels.hasAnyPanelOpen || convexPanels.isConvexCenterOpen)

            x: 0
            y: 0
            width: isActive ? root.width : 0
            height: isActive ? root.height : 0
        }

        // Convex Center Notch Expanded Region
        Region {
            readonly property bool isConvexExpanded: root.activeBarStyle === "convex" && barContainer.activeItem && (barContainer.activeItem.centerHeight > root.barHeight)
            readonly property real cX: (root.activeBarStyle === "convex" && barContainer.activeItem) ? (barContainer.activeItem.centerX || 0) : 0
            readonly property real cW: (root.activeBarStyle === "convex" && barContainer.activeItem) ? (barContainer.activeItem.centerWidth || 0) : 0
            readonly property real cH: (root.activeBarStyle === "convex" && barContainer.activeItem) ? (barContainer.activeItem.centerHeight || 0) : 0

            x: isConvexExpanded ? (cX - 8) : 0
            y: barContainer.y
            width: isConvexExpanded ? (cW + 16) : 0
            height: isConvexExpanded ? (cH + 16) : 0
        }

    }

}
