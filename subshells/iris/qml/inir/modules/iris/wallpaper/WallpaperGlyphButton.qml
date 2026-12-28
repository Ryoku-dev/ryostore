pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

IrisButton {
    id: root
    property string glyph: ""
    property bool filled: true
    readonly property real d: IrisStyle.density
    quiet: true
    implicitWidth: Math.round(34 * root.d)
    implicitHeight: implicitWidth
    buttonRadius: IrisDesign.album ? Math.round(height * 0.28) : IrisStyle.capsule(height) // iris-literal: a tile's corner in Album
    buttonRadiusPressed: root.buttonRadius
    colBackground: IrisStyle.fillQuiet
    colBackgroundHover: IrisStyle.fillHover
    MaterialSymbol {
        anchors.centerIn: parent
        text: root.glyph
        fill: root.filled ? 1 : 0
        iconSize: Math.round(17 * root.d)
        color: !root.enabled ? IrisStyle.muted : root.selected ? (IrisDesign.album ? IrisTone.solidInk : IrisStyle.accent) : IrisStyle.text
    }
}
