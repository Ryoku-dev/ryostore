import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

LazyLoader {
    id: root

    property Item hoverTarget
    property bool hoverActivates: true
    property bool popupHovered: false
    // A popup with controls in it stays while the pointer is on it, and for the moment it takes to get there.
    property bool interactive: false
    property bool _held: false
    readonly property bool targetHovered: hoverTarget ? (hoverTarget.containsMouse ?? hoverTarget.buttonHovered ?? false) : false
    function _hold(): void {
        if (!root.interactive) return
        if (root.targetHovered || root.popupHovered) {
            root.leaving.stop()
            root._held = true
        } else {
            root.leaving.restart()
        }
    }
    onTargetHoveredChanged: root._hold()
    onPopupHoveredChanged: root._hold()
    property Timer leaving: Timer {
        interval: 220
        onTriggered: root._held = false
    }
    // What the popup shows, built with its window: a popup not open costs nothing.
    default property Component content
    property real popupBackgroundMargin: 0

    active: root.hoverActivates && (root.targetHovered || root._held)
    onActiveChanged: {
        if (!root.active)
            root.popupHovered = false;
    }

    component: PanelWindow {
        id: popupWindow
        readonly property bool nativeBlurActive: !Appearance.regaliaEverywhere
            && !(Appearance.zzzEverywhere && !Appearance.zzz.round)
            && Appearance.useCompositorBlur("panels", Appearance.blurTopology.roundedRectangle)
        property SurfaceBlurRegion nativeBlurRegion: SurfaceBlurRegion {
            plate: popupBackground
            active: popupWindow.nativeBlurActive && popupBackground.opacity > 0.01
        }
        BackgroundEffect.blurRegion: CompositorService.blurRegions && nativeBlurActive ? nativeBlurRegion : null

        color: "transparent"

        HoverHandler {
            id: popupHoverHandler
            onHoveredChanged: root.popupHovered = hovered
        }

        anchors.left: !(Config.options?.material?.bar?.vertical ?? false) || ((Config.options?.material?.bar?.vertical ?? false) && !(Config.options?.material?.bar?.bottom ?? false))
        anchors.right: (Config.options?.material?.bar?.vertical ?? false) && (Config.options?.material?.bar?.bottom ?? false)
        anchors.top: (Config.options?.material?.bar?.vertical ?? false) || (!(Config.options?.material?.bar?.vertical ?? false) && !(Config.options?.material?.bar?.bottom ?? false))
        anchors.bottom: !(Config.options?.material?.bar?.vertical ?? false) && (Config.options?.material?.bar?.bottom ?? false)

        implicitWidth: popupBackground.implicitWidth + Appearance.sizes.elevationMargin * 2 + root.popupBackgroundMargin
        implicitHeight: popupBackground.implicitHeight + Appearance.sizes.elevationMargin * 2 + root.popupBackgroundMargin

        readonly property real centeredLeft: {
            const margin = Appearance.sizes.elevationMargin
            const base = root.QsWindow?.mapFromItem(
                root.hoverTarget,
                ((root.hoverTarget?.width ?? 0) - popupBackground.implicitWidth) / 2,
                0
            ).x ?? margin
            // The window carries the shadow's margin on both sides, so the card starts one margin in.
            const maxLeft = Math.max(0,
                (popupWindow.screen?.width ?? popupBackground.implicitWidth)
                - popupBackground.implicitWidth - margin * 2)
            return Math.max(0, Math.min(base - margin, maxLeft))
        }

        readonly property real centeredTop: {
            const margin = Appearance.sizes.elevationMargin
            const base = root.QsWindow?.mapFromItem(
                root.hoverTarget,
                0,
                ((root.hoverTarget?.height ?? 0) - popupBackground.implicitHeight) / 2
            ).y ?? margin
            const maxTop = Math.max(0,
                (popupWindow.screen?.height ?? popupBackground.implicitHeight)
                - popupBackground.implicitHeight - margin * 2)
            return Math.max(0, Math.min(base - margin, maxTop))
        }

        mask: Region {
            item: popupBackground
        }

        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0
        margins {
            left: {
                if (!(Config.options?.material?.bar?.vertical ?? false))
                    return popupWindow.centeredLeft
                return Appearance.sizes.verticalBarWidth
            }
            top: {
                if (!(Config.options?.material?.bar?.vertical ?? false)) return Appearance.sizes.barHeight;
                return popupWindow.centeredTop
            }
            right: Appearance.sizes.verticalBarWidth
            bottom: Appearance.sizes.barHeight
        }
        WlrLayershell.namespace: "quickshell:popup"
        WlrLayershell.layer: WlrLayer.Overlay

        StyledRectangularShadow {
            target: popupBackground
        }

        Rectangle {
            id: popupBackground
            readonly property real margin: 10

            property bool _shown: false
            Component.onCompleted: _shown = true

            opacity: _shown ? 1 : 0
            scale: _shown ? 1.0 : 0.88
            transformOrigin: (Config.options?.material?.bar?.bottom ?? false) ? Item.Bottom : Item.Top

            Behavior on opacity {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
            }
            Behavior on scale {
                enabled: Appearance.animationsEnabled
                NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Appearance.animation.elementMoveFast.type; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve }
            }
            anchors {
                fill: parent
                leftMargin: Appearance.sizes.elevationMargin + root.popupBackgroundMargin * (!popupWindow.anchors.left)
                rightMargin: Appearance.sizes.elevationMargin + root.popupBackgroundMargin * (!popupWindow.anchors.right)
                topMargin: Appearance.sizes.elevationMargin + root.popupBackgroundMargin * (!popupWindow.anchors.top)
                bottomMargin: Appearance.sizes.elevationMargin + root.popupBackgroundMargin * (!popupWindow.anchors.bottom)
            }
            implicitWidth: contentLoader.implicitWidth + margin * 2
            implicitHeight: contentLoader.implicitHeight + margin * 2
            readonly property color surfaceColor: Appearance.regaliaEverywhere ? Appearance.regalia.bg2
                : Appearance.angelEverywhere ? Appearance.angel.colGlassPopup
                : Appearance.inirEverywhere ? Appearance.inir.colLayer2
                : Appearance.colors.colSurfaceContainer
            color: Appearance.glassTint(surfaceColor, popupWindow.nativeBlurActive)
            radius: Appearance.regaliaEverywhere ? Appearance.regalia.roundNormal
                : Appearance.angelEverywhere ? Appearance.angel.roundingNormal
                : Appearance.inirEverywhere ? Appearance.inir.roundingNormal : Appearance.rounding.small
            Loader {
                id: contentLoader
                anchors.centerIn: parent
                sourceComponent: root.content
            }

            border.width: Appearance.regaliaEverywhere ? 0 : 1
            border.color: Appearance.angelEverywhere ? Appearance.angel.colBorder
                : Appearance.inirEverywhere ? Appearance.inir.colBorder 
                : Appearance.glassBorder(Appearance.colors.colLayer0Border, popupWindow.nativeBlurActive)
        }

        
    }
}
