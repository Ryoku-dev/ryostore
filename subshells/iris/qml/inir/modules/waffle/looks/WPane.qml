pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.looks

Item {
    id: root
    property Item contentItem
    property color fill: Lattice.panel
    property real radius: Lattice.radiusPanel
    property alias border: borderRect
    property alias borderColor: borderRect.border.color
    property alias borderWidth: borderRect.border.width
    property bool followWindow: true
    property real screenX: 0
    property real screenY: 0
    property real screenWidth: Quickshell.screens[0]?.width ?? 1920
    property real screenHeight: Quickshell.screens[0]?.height ?? 1080
    property bool nativeBackdrop: false
    /// The light it holds (LBloom).
    property bool lit: true
    property point lightFrom: Qt.point(0.92, -0.06)
    readonly property bool glassActive: Lattice.glass
    readonly property bool nativeBlur: nativeBackdrop && Lattice.blurs
    readonly property SurfaceBlurRegion blurRegion: SurfaceBlurRegion {
        plate: borderRect
        active: root.nativeBlur && root.visible
    }

    implicitWidth: (contentItem?.implicitWidth ?? 0) + 2
    implicitHeight: (contentItem?.implicitHeight ?? 0) + 2

    WRectangularShadow {
        target: borderRect
        visible: root.visible && Looks.effectsEnabled
    }

    Rectangle {
        id: borderRect
        anchors.fill: parent
        radius: Math.min(root.radius, width / 2, height / 2)
        color: root.glassActive ? "transparent" : root.fill
        border.width: 1
        border.color: Lattice.strokeSurface

        GlassBackground {
            liquid: Lattice.liquid
            forceNeutralMaterial: !Lattice.inheritedGlass
            anchors.fill: parent
            visible: root.visible && root.glassActive
            radius: parent.radius
            compositorBacked: root.nativeBlur
            forceBackdrop: !root.nativeBlur && Lattice.backdrop !== "off"
            wallpaperBackdropEnabled: Lattice.backdrop !== "off"
            fallbackColor: root.fill
            overlayColor: root.fill
            auroraTransparency: Lattice.veilStrength
            followWindow: root.followWindow
            screenX: root.screenX
            screenY: root.screenY
            screenWidth: root.screenWidth
            screenHeight: root.screenHeight
        }
        LBloom {
            visible: root.lit && root.width > Lattice.s(160) && root.height > Lattice.s(70)
            from: root.lightFrom
            radius: borderRect.radius
        }
        Item {
            id: body
            anchors.fill: parent
            anchors.margins: borderRect.border.width
            children: root.contentItem ? [root.contentItem] : []
            Binding { target: root.contentItem; property: "width"; value: body.width; when: root.contentItem !== null }
            Binding { target: root.contentItem; property: "height"; value: body.height; when: root.contentItem !== null }
        }
    }
}
