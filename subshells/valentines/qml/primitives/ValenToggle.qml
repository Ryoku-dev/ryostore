/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property bool checked: false
    property bool enabled: true
    signal toggled(bool value)

    implicitWidth: 52
    implicitHeight: 32

    readonly property real pad: 4
    readonly property real knobD: height - pad * 2
    readonly property real leftX: pad
    readonly property real rightX: width - pad - knobD

    property real _leadTarget: checked ? rightX : leftX
    property real _trailTarget: checked ? rightX : leftX

    ValenSpring {
        id: leadSpring
        target: root._leadTarget
        stiffness: root.checked ? Motion.springLiquidLead.stiffness : Motion.springLiquidTrail.stiffness
        dampingRatio: root.checked ? Motion.springLiquidLead.dampingRatio : Motion.springLiquidTrail.dampingRatio
        Component.onCompleted: snapTo(root.checked ? root.rightX : root.leftX)
    }

    ValenSpring {
        id: trailSpring
        target: root._trailTarget
        stiffness: root.checked ? Motion.springLiquidTrail.stiffness : Motion.springLiquidLead.stiffness
        dampingRatio: root.checked ? Motion.springLiquidTrail.dampingRatio : Motion.springLiquidLead.dampingRatio
        Component.onCompleted: snapTo(root.checked ? root.rightX : root.leftX)
    }

    readonly property real dropX: Math.min(leadSpring.value, trailSpring.value)
    readonly property real dropW: Math.max(knobD, Math.abs(leadSpring.value - trailSpring.value) + knobD)

    Rectangle {
        anchors.fill: parent
        radius: height * 0.5
        color: root.checked ? ValenPalette.primary : ValenPalette.fill
        Behavior on color {
            ColorAnimation {
                duration: Motion.standardMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.curveStandard
            }
        }
    }

    Rectangle {
        x: root.dropX + (pressArea.pressed ? (root.checked ? -3 : 3) : 0)
        y: root.pad
        width: root.dropW
        height: root.knobD
        radius: height * 0.5
        color: root.checked ? ValenPalette.textOnPrimary : ValenPalette.text2
        Behavior on color {
            ColorAnimation { duration: Motion.standardMs }
        }
    }

    MouseArea {
        id: pressArea
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            root.checked = !root.checked;
            root.toggled(root.checked);
        }
    }
}
