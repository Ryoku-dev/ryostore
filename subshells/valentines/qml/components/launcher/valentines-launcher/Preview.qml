/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../../theme"
import "../../../primitives"

Item {
    id: root
    implicitWidth: 240
    implicitHeight: 156

    Rectangle {
        anchors.fill: parent
        radius: Dimens.radiusCard
        color: ValenPalette.surface
        border.width: 1
        border.color: ValenPalette.hairline
        clip: true

        Item {
            anchors.centerIn: parent
            width: 214
            height: 140

            Image {
                id: bodyImg
                anchors.fill: parent
                source: Qt.resolvedUrl("../../../assets/synth/synth_body.webp")
                sourceSize: Qt.size(428, 280)
                fillMode: Image.PreserveAspectFit
                smooth: true
                visible: false
            }

            ShaderEffectSource {
                id: bodySrc
                sourceItem: bodyImg
                live: false
                hideSource: true
                visible: false
                Component.onCompleted: scheduleUpdate()
            }

            ShaderEffect {
                anchors.fill: parent
                property variant source: bodySrc
                property color tintColor: ValenPalette.primary
                fragmentShader: Qt.resolvedUrl("../../../shaders/tint_modulate.frag.qsb")
            }

            Image {
                anchors.fill: parent
                source: Qt.resolvedUrl("../../../assets/synth/synth_detail.webp")
                sourceSize: Qt.size(428, 280)
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Column {
                x: 68
                y: 38
                width: 78
                spacing: 4

                Rectangle { width: 34; height: 5; radius: 2.5; color: ValenPalette.primary }
                Rectangle { width: 72; height: 8; radius: 4; color: ValenPalette.fill }
                Rectangle { width: 72; height: 9; radius: 4; color: ValenPalette.container }
                Rectangle { width: 58; height: 7; radius: 3.5; color: ValenPalette.fill }
            }
        }
    }
}
