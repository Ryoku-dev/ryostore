pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.waffle.looks

Loader {
    id: root

    // What the popup shows, built with its window: a closed menu costs nothing (every task button keeps one).
    required property Component content
    property real padding: Looks.radius.large - Looks.radius.medium
    property bool noSmoothClosing: !(Config.options?.waffles?.tweaks?.smootherMenuAnimations ?? true)
    property bool closeOnFocusLost: true
    property bool closeOnHoverLost: true  // Close when mouse leaves both popup and anchor
    property int closeOnHoverLostDelay: 300  // Delay in ms before closing on hover lost
    property bool anchorHovered: false  // Set by parent to indicate if anchor button is hovered

    property Item anchorItem: parent
    property real visualMargin: Looks.dp(12)
    readonly property bool barAtBottom: Config.options?.waffles?.bar?.bottom ?? false
    property bool popupBelow: false  // Force popup to appear below anchor
    property real ambientShadowWidth: 1

    function close() {
        if (item) item.close();
        else root.active = false;
    }

    function updateAnchor() {
        item?.anchor.updateAnchor();
    }

    active: false  // Default value, can be overridden by binding from parent
    visible: active
    sourceComponent: PopupWindow {
        id: popupWindow
        visible: true
        grabFocus: CompositorService.isNiri && root.closeOnFocusLost
        onClosed: if (root.active) root.active = false

        Component.onCompleted: {
            openAnim.start();
        }

        anchor {
            adjustment: PopupAdjustment.ResizeY | PopupAdjustment.SlideX
            item: root.anchorItem
            gravity: root.popupBelow ? Edges.Bottom : (root.barAtBottom ? Edges.Top : Edges.Bottom)
            edges: root.popupBelow ? Edges.Bottom : (root.barAtBottom ? Edges.Top : Edges.Bottom)
        }

        // Close on Escape key — handled via Shortcut since PopupWindow is not an Item
        Shortcut {
            sequences: [StandardKey.Cancel]
            onActivated: root.close()
        }
        
        // Timer to close when mouse leaves both popup AND anchor
        // Same pattern as TaskPreview - only runs when conditions are met
        Timer {
            id: closeTimer
            interval: root.closeOnHoverLostDelay
            running: root.closeOnHoverLost && popupWindow.visible && !popupWindow.popupContainsMouse && !root.anchorHovered
            onTriggered: {
                root.close();
            }
        }

        function close() {
            if (root.noSmoothClosing) root.active = false;
            else closeAnim.start();
        }

        implicitWidth: realContent.implicitWidth + (root.ambientShadowWidth * 2) + (root.visualMargin * 2)
        implicitHeight: realContent.implicitHeight + (root.ambientShadowWidth * 2) + (root.visualMargin * 2)

        property real sourceEdgeMargin: -implicitHeight
        ParallelAnimation {
            id: openAnim
            PropertyAnimation {
                target: popupWindow
                property: "sourceEdgeMargin"
                to: (root.ambientShadowWidth + root.visualMargin)
                duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Looks.transition.easing.bezierCurve.decelerate
            }
            NumberAnimation {
                target: realContent
                property: "opacity"
                to: 1
                duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Looks.transition.easing.bezierCurve.standard
            }
            NumberAnimation {
                target: realContent
                property: "scale"
                to: 1
                duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Looks.transition.easing.bezierCurve.popIn
            }
        }
        SequentialAnimation {
            id: closeAnim
            ParallelAnimation {
                PropertyAnimation {
                    target: popupWindow
                    property: "sourceEdgeMargin"
                    to: -implicitHeight
                    duration: Looks.transition.enabled ? Looks.transition.duration.fast : 0
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Looks.transition.easing.bezierCurve.accelerate
                }
                NumberAnimation {
                    target: realContent
                    property: "opacity"
                    to: 0
                    duration: Looks.transition.enabled ? Looks.transition.duration.fast : 0
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Looks.transition.easing.bezierCurve.standard
                }
                NumberAnimation {
                    target: realContent
                    property: "scale"
                    to: 1
                    duration: Looks.transition.enabled ? Looks.transition.duration.fast : 0
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Looks.transition.easing.bezierCurve.popOut
                }
            }
            ScriptAction {
                script: {
                    root.active = false;
                }
            }
        }

        color: "transparent"
        
        // The taskbar's material: its colour, its wallpaper glass or its compositor blur.
        readonly property bool nativeBlurActive: Looks.glassActive
            && Lattice.backdrop === "compositor"
        property SurfaceBlurRegion nativeBlurRegion: SurfaceBlurRegion {
            plate: realContent
            active: popupWindow.nativeBlurActive && realContent.opacity > 0.01
        }
        BackgroundEffect.blurRegion: CompositorService.blurRegions ? nativeBlurRegion : null

        WAmbientShadow {
            target: realContent
        }

        // Its own children are the menu (children: below), so the glass sits beside it, moving with it.
        GlassBackground {
            liquid: Lattice.liquid
            forceNeutralMaterial: !Lattice.inheritedGlass
            z: 1
            x: realContent.x
            y: realContent.y
            width: realContent.width
            height: realContent.height
            opacity: realContent.opacity
            scale: realContent.scale
            visible: Looks.glassActive
            compositorBacked: popupWindow.nativeBlurActive
            forceBackdrop: !popupWindow.nativeBlurActive && Lattice.backdrop !== "off"
            wallpaperBackdropEnabled: Lattice.backdrop !== "off"
            radius: realContent.radius
            fallbackColor: Lattice.sheet
            overlayColor: Lattice.sheet
            followWindow: true
            auroraTransparency: Lattice.inheritedGlass ? Appearance.aurora.overlayTransparentize : Lattice.veilStrength
        }
        
        Rectangle {
            id: realContent
            z: 1
            opacity: 0
            scale: 1
            anchors {
                left: parent.left
                right: parent.right
                top: root.barAtBottom ? undefined : parent.top
                bottom: root.barAtBottom ? parent.bottom : undefined
                margins: root.ambientShadowWidth + root.visualMargin
                // Opening anim
                bottomMargin: root.barAtBottom ? popupWindow.sourceEdgeMargin : (root.ambientShadowWidth + root.visualMargin)
                topMargin: root.barAtBottom ? (root.ambientShadowWidth + root.visualMargin) : popupWindow.sourceEdgeMargin
            }
            color: Looks.glassActive ? "transparent" : Looks.colors.bg0
            radius: Lattice.radiusPanel

            border.width: 1
            border.color: Lattice.strokeSurface

            implicitWidth: contentLoader.implicitWidth + (root.padding * 2)
            implicitHeight: contentLoader.implicitHeight + (root.padding * 2)

            Loader {
                id: contentLoader
                anchors.centerIn: parent
                sourceComponent: root.content
            }
        }
        
        // Hover detection for auto-close - uses HoverHandler which doesn't block events
        HoverHandler {
            id: popupHoverHandler
        }
        property alias popupHoverArea: popupHoverHandler  // Alias for compatibility
        // Expose containsMouse for the timer
        readonly property bool popupContainsMouse: popupHoverHandler.hovered
        
        // Fullscreen transparent backdrop for Niri to detect clicks outside
        // Uses WlrLayer.Top so it's below the popup (Overlay) but above normal windows
        PanelWindow {
            id: clickOutsideBackdrop
            visible: popupWindow.visible && CompositorService.isNiri && root.closeOnFocusLost
            color: "transparent"
            exclusiveZone: 0
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "quickshell:barPopupBackdrop"
            
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.close();
                }
            }
        }
    }
}
