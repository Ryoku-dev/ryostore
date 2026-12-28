import inir.modules.ii.barM3
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.m3
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    property bool vertical: false
    property int currentIndex: 0
    property int totalCount: 0
    property bool isMaterial: Config.options.material.bar.m3.cornerStyle === 3
    property bool paintMaterialPill: false
    property real padding: (root.isMaterial && !root.paintMaterialPill) ? 0 : 5
    property color bgColor: M3Palette.primaryContainer
    readonly property bool empty: root.vertical
        ? gridLayout.implicitHeight < 1
        : gridLayout.implicitWidth < 1
    readonly property Item spectrumClipItem: background
    // Alone over the desktop, with no bar behind it: it carries the glass itself.
    property string blurBackend: "off"
    readonly property bool glass: root.blurBackend === "compositor"
    readonly property bool wallpaperGlass: root.blurBackend === "wallpaper"
    readonly property color plateColor: !(Config.options?.material?.bar?.m3?.showBackground ?? true)
        ? "transparent"
        : (root.isMaterial && !root.paintMaterialPill)
            ? "transparent"
            : (root.isMaterial && root.paintMaterialPill)
                ? root.bgColor
                : (Config.options?.material?.bar.m3.borderless === "transparent"
                    ? "transparent"
                    : Config.options.material.bar.m3.cornerStyle === 2
                    ? M3Palette.surface
                    : M3Palette.surfaceContainerLow)
    readonly property var spectrumClipRadii: [
        background.topLeftRadius, background.topRightRadius,
        background.bottomRightRadius, background.bottomLeftRadius
    ]

    readonly property real fullRadius: root.vertical ? Math.min(background.width, background.height) / 2 : height / 2
    readonly property real midRadius: Config.options.material.bar.m3.cornerStyle === 2 ? Appearance.rounding.unsharpenmore + 2 : Appearance.rounding.unsharpenmore
    property real startRadius: {
        if (totalCount <= 1) return fullRadius;
        if (currentIndex === 0) return fullRadius;
        return midRadius;
    }
    property real endRadius: {
        if (totalCount <= 1) return fullRadius;
        if (currentIndex === totalCount - 1) return fullRadius;
        return midRadius;
    }

    visible: !root.empty
    implicitWidth: root.empty ? 0
        : vertical ? BarEdge.groupThickness : (gridLayout.implicitWidth + padding * 2)
    implicitHeight: root.empty ? 0
        : vertical
            ? (gridLayout.implicitHeight + padding * 2)
            : Appearance.sizes.baseBarHeight

    default property alias items: gridLayout.children

    Rectangle {
        id: background
        anchors {
            fill: parent
            topMargin: root.vertical ? 0 : 4
            bottomMargin: root.vertical ? 0 : 4
            leftMargin: root.vertical ? 4 : 0
            rightMargin: root.vertical ? 4 : 0
        }
        color: root.wallpaperGlass && root.plateColor.a > 0 ? Qt.alpha(root.plateColor, 0.01) : Appearance.glassTint(root.plateColor, root.glass)
        border.width: (root.glass && root.plateColor.a > 0) || (root.isMaterial && root.paintMaterialPill
            && (Config.options?.material?.bar?.m3?.borderless ?? "pills") === "separated") ? 1 : 0
        border.color: Appearance.glassBorder(M3Palette.outlineVariant, root.glass)

        topLeftRadius: (root.isMaterial && root.paintMaterialPill) ? root.fullRadius : (Config.options?.material?.bar.m3.borderless === "separated" ? root.fullRadius : root.startRadius)
        bottomLeftRadius: (root.isMaterial && root.paintMaterialPill) ? root.fullRadius : (Config.options?.material?.bar.m3.borderless === "separated" ? root.fullRadius : root.vertical ? root.endRadius : root.startRadius)
        topRightRadius: (root.isMaterial && root.paintMaterialPill) ? root.fullRadius : (Config.options?.material?.bar.m3.borderless === "separated" ? root.fullRadius : root.vertical ? root.startRadius : root.endRadius)
        bottomRightRadius: (root.isMaterial && root.paintMaterialPill) ? root.fullRadius : (Config.options?.material?.bar.m3.borderless === "separated" ? root.fullRadius : root.endRadius)

        Loader {
            anchors.fill: parent
            active: root.plateColor.a > 0 && root.visible && (root.wallpaperGlass || (root.glass && Appearance.liquidEverywhere))
            sourceComponent: GlassBackground {
                radius: background.radius
                topLeftRadius: background.topLeftRadius
                topRightRadius: background.topRightRadius
                bottomLeftRadius: background.bottomLeftRadius
                bottomRightRadius: background.bottomRightRadius
                followWindow: true
                blurArea: "bar"
                forceBackdrop: root.wallpaperGlass
                compositorBacked: root.glass
                fallbackColor: root.plateColor
                overlayColor: root.plateColor
                auroraTransparency: root.glass ? 1 : Appearance.liquidEverywhere ? 1 - LiquidStyle.tint : 1 - (Config.options?.material?.glassOpacity ?? 72) / 100
            }
        }

        EditorialPaperStack {
            anchors.fill: parent
            visible: Appearance.editorialEverywhere && Appearance.editorial.paperStack && background.color.a > 0
            faceColor: background.color
            topLeftRadius: background.topLeftRadius
            topRightRadius: background.topRightRadius
            bottomLeftRadius: background.bottomLeftRadius
            bottomRightRadius: background.bottomRightRadius
        }

        Behavior on color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
        }
    }

    GridLayout {
        id: gridLayout
        columns: root.vertical ? 1 : -1
        anchors.centerIn: parent
        columnSpacing: 0
        rowSpacing: 0
    }
}
