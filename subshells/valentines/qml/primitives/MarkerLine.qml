/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property color ink: ValenPalette.primary
    property real strokeWidth: 3.0
    property bool animate: true
    property real dripPosition: 0.26

    implicitWidth: 160
    implicitHeight: 16

    property real _line: 1.0
    property real _drip: 1.0

    function draw() {
        if (Motion.reducedMotion) {
            _line = 1.0;
            _drip = 1.0;
            canvas.requestPaint();
            return;
        }
        seq.restart();
    }

    Component.onCompleted: {
        if (animate && !Motion.reducedMotion) {
            _line = 0.0;
            _drip = 0.0;
            seq.restart();
        } else {
            canvas.requestPaint();
        }
    }

    SequentialAnimation {
        id: seq
        PropertyAction { target: root; property: "_line"; value: 0.0 }
        PropertyAction { target: root; property: "_drip"; value: 0.0 }
        NumberAnimation {
            target: root
            property: "_line"
            from: 0.0
            to: 1.0
            duration: Motion.markerMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
        NumberAnimation {
            target: root
            property: "_drip"
            from: 0.0
            to: 1.0
            duration: Motion.dripMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        property real l: root._line
        property real d: root._drip
        property color c: root.ink

        onLChanged: requestPaint()
        onDChanged: requestPaint()
        onCChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (width < 8 || root._line <= 0.005) return;

            var col = root.ink;
            var css = "rgba(" + Math.round(col.r * 255) + "," + Math.round(col.g * 255) + "," + Math.round(col.b * 255) + ",1.0)";
            var steps = 28;
            var maxStep = Math.max(1, Math.floor(steps * root._line));

            function pointAt(t) {
                var x = 2 + (width - 4) * t;
                var arch = Math.sin(t * Math.PI) * 2.4 - (t * 1.8);
                var y = 5.5 + arch;
                return { x: x, y: y };
            }

            ctx.strokeStyle = css;
            ctx.lineWidth = root.strokeWidth;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            var p0 = pointAt(0);
            ctx.moveTo(p0.x, p0.y);
            for (var i = 1; i <= maxStep; ++i) {
                var pt = pointAt(i / steps);
                ctx.lineTo(pt.x, pt.y);
            }
            ctx.stroke();

            ctx.fillStyle = "rgba(" + Math.round(col.r * 255) + "," + Math.round(col.g * 255) + "," + Math.round(col.b * 255) + ",0.32)";
            var spOffsets = [[-2, 4, 0.9], [7, 5.5, 0.7], [18, 2.5, 0.8], [32, 6, 0.65]];
            for (var k = 0; k < spOffsets.length; ++k) {
                if (spOffsets[k][0] < width * root._line) {
                    ctx.beginPath();
                    ctx.arc(p0.x + spOffsets[k][0], p0.y + spOffsets[k][1], spOffsets[k][2], 0, 6.28318);
                    ctx.fill();
                }
            }

            if (root._drip > 0.01) {
                var dp = pointAt(root.dripPosition);
                var dLen = (height - dp.y - 1.5) * root._drip;
                var dW = root.strokeWidth * 0.42;
                ctx.fillStyle = css;
                ctx.beginPath();
                ctx.moveTo(dp.x - dW * 0.7, dp.y);
                ctx.quadraticCurveTo(dp.x - dW * 0.25, dp.y + dLen * 0.55, dp.x - dW, dp.y + dLen - dW);
                ctx.arc(dp.x, dp.y + dLen - dW, dW, Math.PI, 0, true);
                ctx.quadraticCurveTo(dp.x + dW * 0.25, dp.y + dLen * 0.55, dp.x + dW * 0.7, dp.y);
                ctx.closePath();
                ctx.fill();
            }
        }
    }
}
