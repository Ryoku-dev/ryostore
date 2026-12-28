import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.widgets

// A pane of NiHiL glass. `region` is its shape for the compositor's blur; with `followPointer` the light follows the pointer.
// `activeGlow` raises the glow from its bottom edge (what is active); `material` overrides the material for one pane.
// `blurred` lets the owner hold the blur back while the pane fades: the compositor cannot fade a blur.
Item {
    id: root

    property real radius: NihilStyle.radiusPanel
    property color tint: NihilStyle.glassTint
    property real edgeLight: NihilStyle.glassEdgeLight
    property real edgeGlow: NihilStyle.glassEdgeGlow
    property real grain: NihilStyle.glassGrain
    property int material: NihilStyle.materialIndex
    property real shadow: 1
    property real activeGlow: 0
    property bool followPointer: false
    property point lightPosition: Qt.point(root.width * 0.5, -root.height * 0.4)
    property bool blurred: true
    // Set on a pane that carries its own blur under it (a desktop widget): the compositor's blur is not what holds it.
    property bool frosted: false
    // Where the compositor draws no blur behind the pane (its overview), the pane takes the body it needs.
    property string blurArea: "panels"
    readonly property bool bareShell: (root.blurArea === "bar" || root.blurArea === "dock")
        && (NihilStyle.panel?.transparent ?? false)
    property real frostAmount: root.material === 4 ? NihilStyle.wallpaperFrost : 1
    property real lensAmount: 1
    readonly property string backend: !root.bareShell && root.blurred && !root.frosted ? NihilStyle.materialBackend(root.blurArea, root.material) : "off"
    readonly property bool lensed: root.material === 5 && root.backend === "wallpaper"
    readonly property real unblurred: root.frosted || !root.blurred ? 0
        : root.backend === "off" ? 1 : root.backend === "compositor" ? NihilStyle.bare : 0
    readonly property color shownTint: Qt.alpha(root.tint, root.tint.a + Math.max(0, NihilStyle.bareGlass - root.tint.a) * root.unblurred)
    readonly property real effectiveRadius: Math.max(0, Math.min(root.radius, root.width / 2, root.height / 2))
    readonly property real pad: root.shadow * NihilStyle.glassShadow > 0 ? NihilStyle.s(30) : 3
    // The compositor blurs whole pixels with no soft edge. A region on the pane's own outline stepped past the curve this
    // draws and showed as a saw on every corner, so the blur stops a pixel inside, under the lit rim (iRiS does the same).
    // The region follows the pane's every move and scale, and is empty while the pane is hidden or held back.
    readonly property Region region: Region {
        item: root.backend === "compositor" && root.visible && root.width > 2 && root.height > 2 ? blurShape : null
        radius: Math.max(0, Math.floor(root.effectiveRadius - 1))
    }
    Item {
        id: blurShape
        anchors.fill: parent
        // A square pane has no curve to step past, and an attached bar keeps its blur to the screen's edge.
        anchors.margins: root.effectiveRadius > 0 ? 1 : 0
    }

    Behavior on activeGlow { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutCubic } }

    HoverHandler {
        enabled: !root.bareShell && root.followPointer && root.visible && root.edgeGlow > 0
        onPointChanged: if (hovered) root.lightPosition = point.position
    }

    Loader {
        anchors.fill: parent
        active: root.visible && root.opacity > 0 && root.backend === "wallpaper" && root.width > 0 && root.height > 0
        sourceComponent: GlassBackground {
            radius: root.effectiveRadius
            blurArea: root.blurArea
            followWindow: true
            forceBackdrop: true
            forceNeutralMaterial: true
            liquid: root.lensed
            liquidLight: root.tint.hslLightness > 0.5
            liquidReadable: true
            liquidBlur: LiquidStyle.blur * root.lensAmount
            liquidRimStrength: LiquidStyle.rim * 0.5
            blurStrength: root.frostAmount
            saturationStrength: 0
            contrastStrength: 0
            brightnessStrength: 0
            fallbackColor: Qt.alpha(root.tint, 1)
            inirColor: fallbackColor
            overlayColor: root.lensed ? Qt.alpha(root.tint, 1) : "transparent"
            auroraTransparency: root.lensed ? 1 - root.tint.a : 1
        }
    }

    ShaderEffect {
        x: -root.pad
        y: -root.pad
        width: root.width + root.pad * 2
        height: root.height + root.pad * 2
        visible: !root.bareShell && root.width > 0 && root.height > 0 && root.opacity > 0
        fragmentShader: Qt.resolvedUrl("glass.frag.qsb")

        readonly property size box: Qt.size(root.width, root.height)
        readonly property point lightPosition: root.lightPosition
        readonly property real pad: root.pad
        readonly property real radius: root.effectiveRadius
        readonly property real edgeLight: root.edgeLight
        readonly property real edgeGlow: root.edgeGlow
        readonly property real grain: root.grain
        readonly property real activeGlow: root.activeGlow
        readonly property real shadow: root.shadow * NihilStyle.glassShadow
        readonly property real material: root.material <= 3 ? root.material : 0
        readonly property real ribWidth: NihilStyle.ribWidth
        readonly property color tint: root.lensed ? Qt.alpha(root.shownTint, 0) : root.shownTint
        readonly property color highlight: NihilStyle.highlight
        readonly property color highlightTint: NihilStyle.highlightTint
    }
}
