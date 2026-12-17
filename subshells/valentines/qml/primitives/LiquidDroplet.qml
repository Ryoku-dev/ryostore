/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property real targetX: 0
    property real targetY: 0
    property real targetWidth: 40
    property real targetHeight: 32
    property bool vertical: false
    property real dropletOpacity: 1.0
    property color tint: ValenPalette.glassLens
    property bool ready: true

    property real _startTarget: vertical ? targetY : targetX
    property real _endTarget: vertical ? (targetY + targetHeight) : (targetX + targetWidth)
    property bool _movingForward: true
    property real _prevStart: 0
    property bool _initialized: false

    function snapNow() {
        startSpring.snapTo(_startTarget);
        endSpring.snapTo(_endTarget);
        _prevStart = _startTarget;
        _initialized = true;
    }

    on_StartTargetChanged: {
        if (!_initialized) {
            if (targetWidth > 0 && targetHeight > 0) snapNow();
            return;
        }
        _movingForward = _startTarget >= _prevStart;
        _prevStart = _startTarget;
        if (!Motion.reducedMotion) {
            landSquash.impulse(0.65, 0.0, 0.0);
        }
    }

    ValenSpring {
        id: startSpring
        target: root._startTarget
        stiffness: root._movingForward ? Motion.springLiquidTrail.stiffness : Motion.springLiquidLead.stiffness
        dampingRatio: root._movingForward ? Motion.springLiquidTrail.dampingRatio : Motion.springLiquidLead.dampingRatio
        Component.onCompleted: snapTo(root._startTarget)
    }

    ValenSpring {
        id: endSpring
        target: root._endTarget
        stiffness: root._movingForward ? Motion.springLiquidLead.stiffness : Motion.springLiquidTrail.stiffness
        dampingRatio: root._movingForward ? Motion.springLiquidLead.dampingRatio : Motion.springLiquidTrail.dampingRatio
        Component.onCompleted: snapTo(root._endTarget)
    }

    ValenSpring {
        id: landSquash
        stiffness: Motion.springJelly.stiffness
        dampingRatio: Motion.springJelly.dampingRatio
        value: 0
        target: 0
    }

    readonly property real curStart: Math.min(startSpring.value, endSpring.value)
    readonly property real curSpan: Math.max(8, Math.abs(endSpring.value - startSpring.value))
    readonly property real restSpan: Math.max(8, vertical ? targetHeight : targetWidth)
    readonly property real stretchRatio: Math.max(0, (curSpan - restSpan) / restSpan)
    readonly property real pinchAmount: Math.min(Motion.dropletPinchMax, stretchRatio * 0.30)

    Canvas {
        id: canvas
        anchors.fill: parent
        opacity: root.dropletOpacity

        property real s: root.curStart
        property real span: root.curSpan
        property real p: root.pinchAmount
        property real sq: landSquash.value
        property color c: root.tint
        property color pri: ValenPalette.primary
        property real ox: root.targetX
        property real oy: root.targetY
        property real ow: root.targetWidth
        property real oh: root.targetHeight

        onSChanged: requestPaint()
        onSpanChanged: requestPaint()
        onPChanged: requestPaint()
        onSqChanged: requestPaint()
        onCChanged: requestPaint()
        onPriChanged: requestPaint()
        onOxChanged: requestPaint()
        onOyChanged: requestPaint()
        onOwChanged: requestPaint()
        onOhChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (width <= 0 || height <= 0) return;

            var sqX = 1.0 + (root.vertical ? -0.05 : 0.06) * landSquash.value;
            var sqY = 1.0 + (root.vertical ? 0.06 : -0.05) * landSquash.value;

            var rawX = root.vertical ? root.targetX : root.curStart;
            var rawY = root.vertical ? root.curStart : root.targetY;
            var rawW = root.vertical ? root.targetWidth : root.curSpan;
            var rawH = root.vertical ? root.curSpan : root.targetHeight;
            if (rawW <= 2 || rawH <= 2) return;

            var w = rawW * sqX;
            var h = rawH * sqY;
            var x = rawX + (rawW - w) * 0.5;
            var y = rawY + (rawH - h) * 0.5;

            var r = Math.min(w, h) * 0.5;
            var inset = (root.vertical ? w : h) * 0.5 * root.pinchAmount;

            ctx.save();
            ctx.beginPath();
            if (root.vertical && inset > 0.3 && h > r * 2.2) {
                var cy = y + h * 0.5;
                ctx.moveTo(x + r, y);
                ctx.lineTo(x + w - r, y);
                ctx.arcTo(x + w, y, x + w, y + r, r);
                ctx.bezierCurveTo(x + w, y + r + (cy - y - r) * 0.45, x + w - inset, cy - (cy - y - r) * 0.45, x + w - inset, cy);
                ctx.bezierCurveTo(x + w - inset, cy + (y + h - r - cy) * 0.45, x + w, y + h - r - (y + h - r - cy) * 0.45, x + w, y + h - r);
                ctx.arcTo(x + w, y + h, x + w - r, y + h, r);
                ctx.lineTo(x + r, y + h);
                ctx.arcTo(x, y + h, x, y + h - r, r);
                ctx.bezierCurveTo(x, y + h - r - (y + h - r - cy) * 0.45, x + inset, cy + (y + h - r - cy) * 0.45, x + inset, cy);
                ctx.bezierCurveTo(x + inset, cy - (cy - y - r) * 0.45, x, y + r + (cy - y - r) * 0.45, x, y + r);
                ctx.arcTo(x, y, x + r, y, r);
                ctx.closePath();
            } else if (!root.vertical && inset > 0.3 && w > r * 2.2) {
                var cx = x + w * 0.5;
                ctx.moveTo(x + r, y);
                ctx.bezierCurveTo(x + r + (cx - x - r) * 0.45, y, cx - (cx - x - r) * 0.45, y + inset, cx, y + inset);
                ctx.bezierCurveTo(cx + (x + w - r - cx) * 0.45, y + inset, x + w - r - (x + w - r - cx) * 0.45, y, x + w - r, y);
                ctx.arcTo(x + w, y, x + w, y + r, r);
                ctx.lineTo(x + w, y + h - r);
                ctx.arcTo(x + w, y + h, x + w - r, y + h, r);
                ctx.bezierCurveTo(x + w - r - (x + w - r - cx) * 0.45, y + h, cx + (x + w - r - cx) * 0.45, y + h - inset, cx, y + h - inset);
                ctx.bezierCurveTo(cx - (cx - x - r) * 0.45, y + h - inset, x + r + (cx - x - r) * 0.45, y + h, x + r, y + h);
                ctx.arcTo(x, y + h, x, y + h - r, r);
                ctx.lineTo(x, y + r);
                ctx.arcTo(x, y, x + r, y, r);
                ctx.closePath();
            } else {
                ctx.roundedRect(x, y, w, h, r, r);
            }

            ctx.fillStyle = root.tint;
            ctx.fill();

            var pr = Math.round(ValenPalette.primary.r * 255);
            var pg = Math.round(ValenPalette.primary.g * 255);
            var pb = Math.round(ValenPalette.primary.b * 255);
            var dome = ctx.createLinearGradient(x, y, x, y + h);
            dome.addColorStop(0.0, "rgba(255,255,255,0.28)");
            dome.addColorStop(0.42, "rgba(255,255,255,0.03)");
            dome.addColorStop(0.80, "rgba(255,255,255,0.0)");
            dome.addColorStop(1.0, "rgba(" + pr + "," + pg + "," + pb + ",0.22)");
            ctx.fillStyle = dome;
            ctx.fill();

            var rim = ctx.createLinearGradient(x, y, x, y + h);
            rim.addColorStop(0.0, "rgba(255,255,255,0.42)");
            rim.addColorStop(0.5, "rgba(255,255,255,0.12)");
            rim.addColorStop(1.0, "rgba(" + pr + "," + pg + "," + pb + ",0.35)");
            ctx.strokeStyle = rim;
            ctx.lineWidth = 1.1;
            ctx.stroke();
            ctx.restore();
        }
    }
}
