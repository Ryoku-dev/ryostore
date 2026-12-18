/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Canvas {
    id: root

    property real radius: Dimens.radiusPill
    property bool hovered: false
    property point pointerPos: Qt.point(-1000, -1000)
    property real sweepProgress: 1.0
    property real orbitPhase: 0.0
    property real orbitStrength: 0.0
    property bool subtleBase: false

    property real _glintAlpha: hovered ? 1.0 : 0.0
    Behavior on _glintAlpha {
        NumberAnimation {
            duration: Motion.standardMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveStandard
        }
    }

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onRadiusChanged: requestPaint()
    onSubtleBaseChanged: requestPaint()
    on_GlintAlphaChanged: requestPaint()
    onPointerPosChanged: if (_glintAlpha > 0.01) requestPaint()
    onSweepProgressChanged: requestPaint()
    onOrbitPhaseChanged: if (orbitStrength > 0.01) requestPaint()
    onOrbitStrengthChanged: requestPaint()

    function _traceShape(ctx, w, h, r) {
        var cr = Math.min(r, Math.min(w, h) * 0.5);
        var x = 0.5, y = 0.5, rw = w - 1, rh = h - 1;
        ctx.beginPath();
        ctx.roundedRect(x, y, rw, rh, cr, cr);
    }

    function _perimeterPoint(w, h, t) {
        var perim = 2 * (w + h);
        var d = ((t % 1.0) + 1.0) % 1.0 * perim;
        if (d < w) return { x: d, y: 0 };
        d -= w;
        if (d < h) return { x: w, y: d };
        d -= h;
        if (d < w) return { x: w - d, y: h };
        d -= w;
        return { x: 0, y: h - d };
    }

    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        if (width < 2 || height < 2) return;

        var r = Math.min(radius, Math.min(width, height) * 0.5);
        var baseMul = subtleBase ? 0.35 : 1.0;

        ctx.save();
        _traceShape(ctx, width, height, r);
        ctx.clip();

        var sheenDepth = Math.min(height * 0.55, 120);
        var sheenGrad = ctx.createLinearGradient(0, 0, 0, sheenDepth);
        sheenGrad.addColorStop(0.0, "rgba(255,255,255," + (0.09 * baseMul).toFixed(4) + ")");
        sheenGrad.addColorStop(1.0, "rgba(255,255,255,0.0)");
        ctx.fillStyle = sheenGrad;
        ctx.fillRect(0, 0, width, sheenDepth);

        if (_glintAlpha > 0.01) {
            var gr = Dimens.glassGlintReach * 0.85;
            var pg = ctx.createRadialGradient(pointerPos.x, pointerPos.y, 0, pointerPos.x, pointerPos.y, gr);
            pg.addColorStop(0.0, "rgba(255,255,255," + (0.10 * _glintAlpha).toFixed(4) + ")");
            pg.addColorStop(1.0, "rgba(255,255,255,0)");
            ctx.fillStyle = pg;
            ctx.fillRect(0, 0, width, height);
        }

        if (sweepProgress < 0.999) {
            var band = Math.max(width * 0.24, 130);
            var sx = -band + (width + band * 2.0) * sweepProgress;
            var fade = sweepProgress < 0.15 ? sweepProgress / 0.15
                : (sweepProgress > 0.85 ? (1.0 - sweepProgress) / 0.15 : 1.0);
            var sg = ctx.createLinearGradient(sx - band, 0, sx + band * 0.6, height);
            sg.addColorStop(0.0, "rgba(255,255,255,0)");
            sg.addColorStop(0.5, "rgba(255,255,255," + (0.20 * fade).toFixed(4) + ")");
            sg.addColorStop(1.0, "rgba(255,255,255,0)");
            ctx.fillStyle = sg;
            ctx.fillRect(0, 0, width, height);
        }

        _traceShape(ctx, width, height, r);
        ctx.strokeStyle = "rgba(255,255,255," + (0.14 * baseMul).toFixed(4) + ")";
        ctx.lineWidth = 1.2;
        ctx.stroke();

        if (!subtleBase) {
            var reach = Math.max(0.08, Math.min(0.5, 64.0 / height));
            var rimGrad = ctx.createLinearGradient(0, 0, 0, height);
            rimGrad.addColorStop(0.0, "rgba(255,255,255,0.36)");
            rimGrad.addColorStop(reach, "rgba(255,255,255,0.0)");
            rimGrad.addColorStop(1.0 - reach, "rgba(255,255,255,0.0)");
            rimGrad.addColorStop(1.0, "rgba(255,255,255,0.12)");
            _traceShape(ctx, width, height, r);
            ctx.strokeStyle = rimGrad;
            ctx.lineWidth = 2.0;
            ctx.stroke();
        }

        if (_glintAlpha > 0.01) {
            var rimGlint = ctx.createRadialGradient(
                pointerPos.x, pointerPos.y, 0,
                pointerPos.x, pointerPos.y, Dimens.glassGlintReach
            );
            rimGlint.addColorStop(0.0, "rgba(255,255,255," + (0.46 * _glintAlpha).toFixed(4) + ")");
            rimGlint.addColorStop(1.0, "rgba(255,255,255,0)");
            _traceShape(ctx, width, height, r);
            ctx.strokeStyle = rimGlint;
            ctx.lineWidth = 2.2;
            ctx.stroke();
        }

        if (orbitStrength > 0.01) {
            var oReach = Math.min(height * 1.7, 150);
            var pts = [
                { p: _perimeterPoint(width, height, orbitPhase), power: 1.0 },
                { p: _perimeterPoint(width, height, orbitPhase + 0.5), power: 0.45 }
            ];
            for (var i = 0; i < pts.length; ++i) {
                var op = pts[i].p;
                var oa = 0.48 * orbitStrength * pts[i].power;
                var og = ctx.createRadialGradient(op.x, op.y, 0, op.x, op.y, oReach);
                og.addColorStop(0.0, "rgba(255,255,255," + oa.toFixed(4) + ")");
                og.addColorStop(0.5, "rgba(255,255,255," + (oa * 0.28).toFixed(4) + ")");
                og.addColorStop(1.0, "rgba(255,255,255,0)");
                _traceShape(ctx, width, height, r);
                ctx.strokeStyle = og;
                ctx.lineWidth = 2.6;
                ctx.stroke();
            }
        }

        ctx.restore();
    }
}
