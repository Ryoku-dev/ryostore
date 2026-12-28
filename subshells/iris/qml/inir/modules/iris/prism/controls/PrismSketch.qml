import QtQuick
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.style

// A Settings design drawn small, as its panes stand: blocks in the box's own units (0..1), each a tone of ink, the
// accent or the spectrum. Cards draw it on the night, in paper ink; `on` marks a block that lies on an accent one.
Item {
    id: root
    property var shapes: []
    property color ink: PrismTheme.paper

    Repeater {
        model: root.shapes
        delegate: Rectangle {
            id: block
            required property var modelData
            x: Math.round(block.modelData.x * root.width)
            y: Math.round(block.modelData.y * root.height)
            width: Math.max(1, Math.round(block.modelData.w * root.width))
            height: Math.max(1, Math.round(block.modelData.h * root.height))
            radius: Math.min(Math.min(width, height) / 2, (block.modelData.r ?? 0) * root.width)
            readonly property string tone: String(block.modelData.tone ?? "")
            color: block.tone === "accent" ? Qt.alpha(PrismTheme.glow, block.modelData.a ?? 1)
                : block.tone === "spectrum" ? "transparent"
                : Qt.alpha(block.modelData.on ? PrismTheme.night : root.ink, block.modelData.a ?? 0.2)
            gradient: block.tone === "spectrum" ? spectrum : null
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic } }
        }
    }
    // The beam broken into colour, as Prism's hero holds it.
    Gradient {
        id: spectrum
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: IrisStyle.prismStops[6] }
        GradientStop { position: 0.3; color: IrisStyle.prismStops[5] }
        GradientStop { position: 0.55; color: IrisStyle.prismStops[3] }
        GradientStop { position: 0.8; color: IrisStyle.prismStops[1] }
        GradientStop { position: 1; color: IrisStyle.prismStops[0] }
    }
}
