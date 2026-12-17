/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property bool running: true
    property color ink: ValenPalette.primary
    property real strokeWidth: 3.0

    implicitWidth: 26
    implicitHeight: 26

    property real _targetTurn: 0.0
    property real _reducedAngle: 0.0

    Timer {
        interval: Motion.waitStepMs
        running: root.visible && root.running && !Motion.reducedMotion
        repeat: true
        onTriggered: root._targetTurn += Motion.waitStep
    }

    ValenSpring {
        id: headSpring
        stiffness: Motion.springLiquidLead.stiffness
        dampingRatio: Motion.springLiquidLead.dampingRatio
        target: root._targetTurn
        active: root.visible && root.running && !Motion.reducedMotion
    }

    ValenSpring {
        id: tailSpring
        stiffness: Motion.springLiquidTrail.stiffness
        dampingRatio: Motion.springLiquidTrail.dampingRatio
        target: root._targetTurn
        active: root.visible && root.running && !Motion.reducedMotion
    }

    NumberAnimation {
        target: root
        property: "_reducedAngle"
        from: 0
        to: 1
        duration: 1400
        loops: Animation.Infinite
        running: root.visible && root.running && Motion.reducedMotion
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        property real h: headSpring.value
        property real t: tailSpring.value
        property real ra: root._reducedAngle
        property color c: root.ink

        onHChanged: requestPaint()
        onTChanged: requestPaint()
        onRaChanged: requestPaint()
        onCChanged: requestPaint()
        onWidthChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (!root.running) return;

            var cx = width * 0.5, cy = height * 0.5;
            var r = Math.min(width, height) * 0.5 - root.strokeWidth;
            if (r <= 2) return;

            ctx.strokeStyle = "rgba(255,255,255,0.12)";
            ctx.lineWidth = root.strokeWidth * 0.75;
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, 6.28318);
            ctx.stroke();

            var col = root.ink;
            var css = "rgba(" + Math.round(col.r * 255) + "," + Math.round(col.g * 255) + "," + Math.round(col.b * 255) + ",1.0)";
            ctx.strokeStyle = css;
            ctx.fillStyle = css;
            ctx.lineCap = "round";

            var startA, endA;
            if (Motion.reducedMotion) {
                startA = root._reducedAngle * 6.28318 - Math.PI * 0.5;
                endA = startA + Math.PI * 0.45;
            } else {
                startA = tailSpring.value * 6.28318 - Math.PI * 0.5;
                endA = Math.max(startA + 0.08, headSpring.value * 6.28318 - Math.PI * 0.5);
            }

            ctx.lineWidth = root.strokeWidth * 0.85;
            ctx.beginPath();
            ctx.arc(cx, cy, r, startA, endA);
            ctx.stroke();

            var hx = cx + Math.cos(endA) * r;
            var hy = cy + Math.sin(endA) * r;
            ctx.beginPath();
            ctx.arc(hx, hy, root.strokeWidth * 0.68, 0, 6.28318);
            ctx.fill();
        }
    }
}
