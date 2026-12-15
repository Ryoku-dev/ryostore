/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Row {
    id: root

    property bool playing: false
    property color ink: ValenPalette.primary
    property int barWidth: 3
    property int barMaxHeight: 14

    spacing: 2
    height: barMaxHeight

    property int _step: 0
    readonly property var _pattern: [
        [0.45, 0.92, 0.58],
        [0.85, 0.52, 0.96],
        [0.62, 0.98, 0.38],
        [0.95, 0.42, 0.78],
        [0.36, 0.76, 0.88],
        [0.72, 0.88, 0.48]
    ]

    Timer {
        interval: Motion.playingBarsStepMs
        running: root.visible && root.playing && !Motion.reducedMotion
        repeat: true
        onTriggered: root._step = (root._step + 1) % root._pattern.length
    }

    Repeater {
        model: 3

        Rectangle {
            required property int index
            width: root.barWidth
            radius: width * 0.5
            color: root.ink
            anchors.bottom: parent.bottom
            height: {
                if (!root.playing) return Math.max(3, Math.round(root.barMaxHeight * 0.25));
                if (Motion.reducedMotion) return Math.round(root.barMaxHeight * (index === 1 ? 0.85 : 0.55));
                return Math.max(3, Math.round(root.barMaxHeight * root._pattern[root._step][index]));
            }
            Behavior on height {
                NumberAnimation { duration: 95; easing.type: Easing.OutQuad }
            }
        }
    }
}
