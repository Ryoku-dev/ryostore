/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property real reach: Dimens.radiusCard
    property color fillColor: "transparent"
    property color borderColor: "transparent"
    property real borderWidth: 0
    property bool clipContent: true

    default property alias contentData: contentHost.data

    readonly property real effectiveRadius: Math.min(reach, Math.min(width, height) * 0.5)

    Item {
        id: maskedHost
        anchors.fill: parent
        layer.enabled: root.clipContent && root.width > 1 && root.height > 1 && root.reach > 16
        layer.smooth: true
        layer.effect: ShaderEffect {
            property vector2d uSize: Qt.vector2d(root.width, root.height)
            property real uReach: root.reach
            fragmentShader: Qt.resolvedUrl("../shaders/squircle_mask.frag.qsb")
        }

        Rectangle {
            anchors.fill: parent
            radius: root.reach <= 16 ? root.effectiveRadius * 0.78 : root.effectiveRadius * 0.85
            color: root.fillColor
            border.color: root.borderColor
            border.width: root.borderWidth
            clip: root.clipContent && root.reach <= 16

            Item {
                id: contentHost
                anchors.fill: parent
            }
        }
    }
}
