import QtQuick
import Quickshell.Widgets
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// A small square sleeve: a widget's picture whole on the plate it has in the gallery, or a glyph while there is none.
ClippingRectangle {
    id: root

    property string source: ""
    property string glyph: "widgets"

    radius: IrisStyle.radiusChip
    color: IrisTone.key

    IrisImage {
        id: shot
        anchors.fill: parent
        anchors.margins: Math.round(root.width * 0.1)
        source: root.source
        fillMode: Image.PreserveAspectFit
        decodeWidth: Math.round(root.width * 2)
        decodeHeight: Math.round(root.height * 2)
        visible: root.source.length > 0 && shot.painted
    }
    MaterialSymbol {
        anchors.centerIn: parent
        visible: !shot.visible
        text: root.glyph
        fill: 1
        iconSize: Math.round(root.width * 0.5)
        color: IrisTone.ink3
    }
}
