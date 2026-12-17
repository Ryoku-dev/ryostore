pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common.widgets
import inir.services
import inir.modules.iris.field
import inir.modules.iris.style

Item {
    id: root

    property point sceneOffset: Qt.point(0, 0)
    property point windowOffset: Qt.point(0, 0)
    property var corners: ({ tl: 0, tr: 0, bl: 0, br: 0 })
    property color tint: IrisStyle.placeSurface
    property bool live: true
    readonly property var screen: root.QsWindow.window?.screen ?? null
    readonly property real screenWidth: root.screen?.width ?? 1920
    readonly property real screenHeight: root.screen?.height ?? 1080
    // In the chassis window the chassis field's blurred wallpaper is already there to cut from; elsewhere the pane
    // blurs its own copy, the same one (graded with the desktop's texture), decoded once for this window.
    readonly property Item shared: IrisGlassBackdrops.find(root.QsWindow.contentItem ?? null, null)
    readonly property Item backdrop: root.shared ?? ownLoader.item
    readonly property bool ready: root.backdrop?.ready ?? false

    Loader {
        anchors.fill: parent
        active: IrisStyle.liquidGlass && root.ready
        sourceComponent: LiquidGlass {
            topLeftRadius: root.corners.tl
            topRightRadius: root.corners.tr
            bottomLeftRadius: root.corners.bl
            bottomRightRadius: root.corners.br
            backdrop: root.backdrop?.texture ?? null
            blur: 0
            screenX: root.sceneOffset.x + root.windowOffset.x
            screenY: root.sceneOffset.y + root.windowOffset.y
            screenWidth: root.screenWidth
            screenHeight: root.screenHeight
            light: IrisStyle.light
            tint: Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 1)
            tintOpacity: root.tint.a
            readable: false
            rimStrength: 0
        }
    }

    ShaderEffect {
        x: -(root.sceneOffset.x + root.windowOffset.x)
        y: -(root.sceneOffset.y + root.windowOffset.y)
        width: root.screenWidth
        height: root.screenHeight
        visible: root.ready && !IrisStyle.liquidGlass
        property variant source: root.ready ? root.backdrop.texture : null
    }

    Loader {
        id: ownLoader
        active: root.shared === null
        sourceComponent: IrisGlassSource {
            screen: root.screen
            live: root.live
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: !(IrisStyle.liquidGlass && root.ready)
        color: root.ready ? root.tint : IrisStyle.surfaceOpaque
    }
}
