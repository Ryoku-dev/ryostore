/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

ValenTap {
    id: root

    property bool forward: true
    property int iconSize: 22
    property color iconColor: ValenPalette.text

    implicitWidth: Dimens.hitTarget
    implicitHeight: Dimens.hitTarget
    radius: Dimens.radiusPill

    ValenSpring {
        id: kickSpring
        stiffness: Motion.springSquish.stiffness
        dampingRatio: Motion.springSquish.dampingRatio
        value: 0
        target: 0
    }

    onClicked: {
        if (!Motion.reducedMotion) {
            kickSpring.impulse(1.0, 0.0, 0.0);
        }
    }

    MaterialIcon {
        anchors.centerIn: parent
        icon: root.forward ? "skip_next" : "skip_previous"
        filled: true
        size: root.iconSize
        color: root.iconColor
        transform: [
            Scale {
                origin.x: width * 0.5
                origin.y: height * 0.5
                xScale: 1.0 - 0.10 * Math.abs(kickSpring.value)
                yScale: 1.0
            },
            Translate {
                x: (root.forward ? 1 : -1) * Motion.kickDistance * kickSpring.value
            }
        ]
    }
}
