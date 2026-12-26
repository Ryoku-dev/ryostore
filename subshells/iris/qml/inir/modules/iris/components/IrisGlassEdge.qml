pragma ComponentBehavior: Bound

import QtQuick
import shell.barkit as PlatformShape
import inir.modules.common.functions
import inir.modules.iris.style

// The glass edge: a line all round and a light that fades smoothly down from the top, both antialiased along the
// curve. One shader draws both; a masked layer per edge cost two offscreen textures and a MultiEffect each.
ShaderEffect {
    id: root
    property real radius: 0
    readonly property real lineWidth: IrisStyle.edgeWidth * IrisStyle.devicePx
    readonly property bool shown: IrisStyle.glassEdgeLight > 0 || IrisStyle.glassEdgeLine > 0
    visible: root.shown

    PlatformShape.StyleRect {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        antialiasing: true
        border.width: IrisStyle.glassEdgeLine > 0 ? root.lineWidth : 0
        border.color: ColorUtils.applyAlpha(IrisStyle.glassEdgeColour, IrisStyle.glassEdgeLine)
    }

    PlatformShape.StyleRect {
        anchors.fill: parent
        visible: IrisStyle.glassEdgeLight > IrisStyle.glassEdgeLine
        radius: root.radius
        color: "transparent"
        antialiasing: true
        border.width: root.lineWidth
        border.color: ColorUtils.applyAlpha(IrisStyle.glassEdgeColour, IrisStyle.glassEdgeLight)
        layer.enabled: true
        layer.smooth: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: litFade
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
    }
    Rectangle {
        id: litFade
        anchors.fill: parent
        visible: false
        layer.enabled: true
        gradient: Gradient {
            GradientStop { position: 0; color: "white" }
            GradientStop { position: 0.55; color: "transparent" }
        }
    }
}
