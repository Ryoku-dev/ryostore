/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Canvas {
    id: root

    property color ink: ValenPalette.container
    property real swipeAlpha: 0.72
    property real progress: 1.0

    onInkChanged: requestPaint()
    onSwipeAlphaChanged: requestPaint()
    onProgressChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    Behavior on progress {
        NumberAnimation {
            duration: Motion.enterMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
    }

    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        if (width < 8 || height < 8 || progress <= 0.01) return;

        var c = root.ink;
        var w = width * progress;
        var h = height;
        var tilt = Math.min(3.5, h * 0.06);
        var r = Math.min(18, h * 0.44);

        ctx.save();
        ctx.fillStyle = "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + root.swipeAlpha.toFixed(3) + ")";
        ctx.beginPath();
        ctx.moveTo(r, tilt);
        ctx.quadraticCurveTo(w * 0.52, 0, w - r, tilt * 0.4);
        ctx.quadraticCurveTo(w, tilt * 0.5, w - 1, h * 0.52);
        ctx.quadraticCurveTo(w - 2, h - tilt, w - r, h - tilt * 0.5);
        ctx.quadraticCurveTo(w * 0.48, h, r, h - tilt * 0.9);
        ctx.quadraticCurveTo(1, h - tilt * 1.1, 2, h * 0.48);
        ctx.quadraticCurveTo(2, tilt, r, tilt);
        ctx.closePath();
        ctx.fill();
        ctx.restore();
    }
}
