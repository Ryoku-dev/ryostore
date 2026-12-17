/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Canvas {
    id: root

    property string kind: "tick"
    property color ink: ValenPalette.primary
    property real strokeWidth: 2.5
    property real progress: 1.0
    property bool active: true

    onActiveChanged: {
        if (active) animateDraw(0);
    }

    implicitWidth: kind === "loop" ? 44 : 20
    implicitHeight: kind === "loop" ? 28 : 20

    onKindChanged: requestPaint()
    onInkChanged: requestPaint()
    onProgressChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function animateDraw(delayMs) {
        if (Motion.reducedMotion) {
            progress = 1.0;
            return;
        }
        drawAnim.stop();
        progress = 0.0;
        drawPause.duration = delayMs !== undefined ? delayMs : 0;
        drawSeq.restart();
    }

    SequentialAnimation {
        id: drawSeq
        PauseAnimation { id: drawPause; duration: 0 }
        NumberAnimation {
            id: drawAnim
            target: root
            property: "progress"
            from: 0.0
            to: 1.0
            duration: root.kind === "loop" ? Motion.markerMs : Motion.tickMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
    }

    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        if (progress <= 0.01 || width < 4 || height < 4) return;

        var c = root.ink;
        ctx.strokeStyle = "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + ",1.0)";
        ctx.lineWidth = root.strokeWidth;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";

        if (kind === "tick") {
            var x0 = width * 0.18, y0 = height * 0.54;
            var x1 = width * 0.42, y1 = height * 0.78;
            var x2 = width * 0.84, y2 = height * 0.24;
            ctx.beginPath();
            ctx.moveTo(x0, y0);
            if (progress <= 0.38) {
                var u = progress / 0.38;
                ctx.lineTo(x0 + (x1 - x0) * u, y0 + (y1 - y0) * u);
            } else {
                ctx.lineTo(x1, y1);
                var v = (progress - 0.38) / 0.62;
                ctx.lineTo(x1 + (x2 - x1) * v, y1 + (y2 - y1) * v);
            }
            ctx.stroke();
        } else if (kind === "loop") {

            var cx = width * 0.5, cy = height * 0.5;
            var rx = width * 0.45, ry = height * 0.42;
            var steps = 40;
            var totalAngle = Math.PI * 2.18;
            var startAngle = -Math.PI * 0.85;
            var maxI = Math.max(1, Math.floor(steps * progress));
            ctx.beginPath();
            for (var i = 0; i <= maxI; ++i) {
                var t = i / steps;
                var a = startAngle + totalAngle * t;
                var wobble = 1.0 + 0.04 * Math.sin(a * 3.0) - 0.03 * t;
                var px = cx + Math.cos(a) * rx * wobble;
                var py = cy + Math.sin(a) * ry * (1.0 + 0.03 * Math.cos(a * 2.0));
                if (i === 0) ctx.moveTo(px, py);
                else ctx.lineTo(px, py);
            }
            ctx.stroke();
        } else if (kind === "underline") {
            var uSteps = 26;
            var uMax = Math.max(1, Math.floor(uSteps * progress));
            ctx.beginPath();
            for (var ui = 0; ui <= uMax; ++ui) {
                var ut = ui / uSteps;
                var ux = 6 + (width - 12) * ut;
                var uy = height - 4.5 + Math.sin(ut * Math.PI) * 1.8 - ut * 1.2;
                if (ui === 0) ctx.moveTo(ux, uy);
                else ctx.lineTo(ux, uy);
            }
            ctx.stroke();
        } else if (kind === "strike") {
            ctx.beginPath();
            ctx.moveTo(2, height * 0.62);
            ctx.lineTo(2 + (width - 4) * progress, height * (0.62 - 0.24 * progress));
            ctx.stroke();
        } else {

            ctx.beginPath();
            ctx.moveTo(2, height * 0.5);
            ctx.lineTo(2 + (width - 4) * progress, height * 0.5);
            ctx.stroke();
        }
    }
}
