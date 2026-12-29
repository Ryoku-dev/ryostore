import QtQuick
import inir.modules.common.widgets

// A glyph as a drawing of the widget: ink, thin, never on a disc. At the head of a widget (`flush`) it is set by its own
// drawing, not by the empty box of its font: a note or a plug starts where the words under it start.
MaterialSymbol {
    id: root
    required property var leaf
    property real size: 24
    property bool flush: false
    iconSize: leaf.face.px(size)
    fill: 0
    font.weight: 300
    color: leaf.ink
    TextMetrics { id: drawn; font: root.font; text: root.text }
    transform: Translate {
        x: root.flush ? -Math.round((root.iconSize - drawn.advanceWidth) / 2 + drawn.tightBoundingRect.x) : 0
        y: root.flush ? -Math.round(root.iconSize * 0.1) : 0 // iris-literal: the air every glyph carries over it
    }
}
