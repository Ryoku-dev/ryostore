/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Item {
    id: root

    property color ink: ValenPalette.primary
    property bool initialOnly: false
    property bool animate: true
    property bool clickable: true
    readonly property real aspectRatio: initialOnly ? 0.72 : (1.0 / 0.7405)

    signal clicked()

    implicitWidth: initialOnly ? 26 : 132
    implicitHeight: Math.round(implicitWidth / aspectRatio)

    property real _write: (!animate || Motion.reducedMotion) ? 1.0 : 0.0
    property real _drip: (!animate || Motion.reducedMotion) ? 1.0 : 0.0
    property real _hover: tagHover.hovered ? 1.0 : 0.0

    Behavior on _hover {
        NumberAnimation {
            duration: Motion.standardMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveStandard
        }
    }

    function replay() {
        if (Motion.reducedMotion) {
            _write = 1.0;
            _drip = 1.0;
            canvas.requestPaint();
            return;
        }
        writeSeq.restart();
    }

    Component.onCompleted: {
        if (animate && !Motion.reducedMotion) {
            writeSeq.restart();
        } else {
            canvas.requestPaint();
        }
    }

    SequentialAnimation {
        id: writeSeq
        PropertyAction { target: root; property: "_drip"; value: 0.0 }
        PropertyAction { target: root; property: "_write"; value: 0.0 }
        NumberAnimation {
            target: root
            property: "_write"
            from: 0.0
            to: 1.0
            duration: root.initialOnly ? Motion.tagInitialMs : Motion.tagWriteMs
            easing.type: Easing.Linear
        }
        NumberAnimation {
            target: root
            property: "_drip"
            from: 0.0
            to: 1.0
            duration: Motion.dripMs * 2
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.curveEnter
        }
    }

    readonly property var _allStrokes: [
        [0.0220, 0.4431, 0.0459, 0.4930, 0.0539, 0.5010, 0.0758, 0.5090, 0.1297, 0.5768, 0.1577, 0.5868],
        [0.0479, 0.4990, 0.0519, 0.5409, 0.0639, 0.5749],
        [0.0858, 0.4112, 0.1198, 0.4591, 0.1417, 0.4651, 0.1637, 0.4870, 0.2016, 0.5130, 0.2475, 0.5369, 0.2754, 0.5569, 0.2954, 0.5569, 0.3054, 0.5509, 0.3174, 0.5808, 0.3453, 0.6307, 0.3513, 0.6647],
        [0.1178, 0.4611, 0.1198, 0.4890, 0.1537, 0.5569, 0.1577, 0.5828],
        [0.1597, 0.5908, 0.2335, 0.6926, 0.2575, 0.7186],
        [0.2255, 0.3194, 0.2515, 0.3733, 0.2774, 0.3852, 0.2874, 0.3952, 0.3573, 0.4850, 0.3693, 0.4930, 0.3932, 0.4691],
        [0.2495, 0.3772, 0.2595, 0.4291, 0.2954, 0.5289, 0.3034, 0.5389, 0.3034, 0.5489],
        [0.2555, 0.6547, 0.3014, 0.6547, 0.3214, 0.6607, 0.3473, 0.6627],
        [0.2954, 0.2415, 0.3234, 0.2794, 0.3393, 0.3134, 0.3433, 0.3313, 0.3373, 0.3373, 0.3373, 0.3473],
        [0.3054, 0.5369, 0.3214, 0.5329, 0.3473, 0.5190, 0.3673, 0.4990, 0.3673, 0.4950],
        [0.3473, 0.3313, 0.3653, 0.3393, 0.4511, 0.4611, 0.4970, 0.5110, 0.5190, 0.5170, 0.5449, 0.5090, 0.6228, 0.4511, 0.6267, 0.4271, 0.6188, 0.4212, 0.6168, 0.4132, 0.6168, 0.3832, 0.6267, 0.3433, 0.6447, 0.3014, 0.6427, 0.2974, 0.6068, 0.2974, 0.5828, 0.2834, 0.5709, 0.2715, 0.5709, 0.2435, 0.5868, 0.2275, 0.6208, 0.2076, 0.6367, 0.2016, 0.6707, 0.1976, 0.6826, 0.1896, 0.6747, 0.1557, 0.6647, 0.1457],
        [0.3713, 0.5010, 0.4311, 0.5549, 0.4910, 0.5948],
        [0.4770, 0.1557, 0.4890, 0.1737, 0.4950, 0.1936, 0.4970, 0.2635],
        [0.6307, 0.4251, 0.6427, 0.4212, 0.6627, 0.4032, 0.7405, 0.3533, 0.7764, 0.3393, 0.8343, 0.3034, 0.8363, 0.2954, 0.8263, 0.2794, 0.7705, 0.2495],
        [0.7705, 0.1158, 0.8224, 0.1437, 0.8283, 0.1497, 0.8343, 0.1677, 0.8982, 0.2255, 0.9381, 0.2794, 0.9441, 0.2954, 0.9421, 0.3214, 0.9281, 0.3313, 0.8723, 0.3473],
        [0.8283, 0.1457, 0.8583, 0.1497, 0.9261, 0.1756, 0.9561, 0.1756, 0.9741, 0.1876],
        [0.8383, 0.0200, 0.8703, 0.0479, 0.8743, 0.0679, 0.9481, 0.1557, 0.9541, 0.1737],
        [0.8703, 0.0439, 0.8962, 0.0479, 0.9461, 0.0758]
    ]

    Canvas {
        id: canvas
        anchors.fill: parent

        property real wProg: root._write
        property real dProg: root._drip
        property real hProg: root._hover
        property color inkCol: root.ink

        onWProgChanged: requestPaint()
        onDProgChanged: requestPaint()
        onHProgChanged: requestPaint()
        onInkColChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        function _seeded(seed) {
            var x = Math.sin(seed * 12.9898 + 78.233) * 43758.5453;
            return x - Math.floor(x);
        }

        function _drawSmoothPolyline(ctx, pts, ox, oy, scale, budgetRef) {
            var count = pts.length / 2;
            if (count < 2 || budgetRef.rem <= 0) return;

            var x0 = ox + pts[0] * scale;
            var y0 = oy + pts[1] * scale;
            ctx.beginPath();
            ctx.moveTo(x0, y0);

            var prevX = x0, prevY = y0;
            for (var i = 1; i < count && budgetRef.rem > 0; ++i) {
                var cx = ox + pts[i * 2] * scale;
                var cy = oy + pts[i * 2 + 1] * scale;
                var seg = Math.sqrt((cx - prevX) * (cx - prevX) + (cy - prevY) * (cy - prevY));
                if (budgetRef.rem >= seg) {
                    if (i < count - 1) {
                        var nx = ox + pts[(i + 1) * 2] * scale;
                        var ny = oy + pts[(i + 1) * 2 + 1] * scale;
                        ctx.quadraticCurveTo(cx, cy, (cx + nx) * 0.5, (cy + ny) * 0.5);
                    } else {
                        ctx.lineTo(cx, cy);
                    }
                    budgetRef.rem -= seg;
                    prevX = cx;
                    prevY = cy;
                } else {
                    var u = seg > 0.001 ? budgetRef.rem / seg : 1.0;
                    ctx.lineTo(prevX + (cx - prevX) * u, prevY + (cy - prevY) * u);
                    budgetRef.rem = 0;
                }
            }
            ctx.stroke();
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (width < 4 || height < 4) return;

            var strokes = root.initialOnly ? root._allStrokes.slice(0, 5) : root._allStrokes;
            var minX = 1e9, minY = 1e9, maxX = -1e9, maxY = -1e9;
            for (var s = 0; s < strokes.length; ++s) {
                var arr = strokes[s];
                for (var j = 0; j < arr.length; j += 2) {
                    if (arr[j] < minX) minX = arr[j];
                    if (arr[j] > maxX) maxX = arr[j];
                    if (arr[j + 1] < minY) minY = arr[j + 1];
                    if (arr[j + 1] > maxY) maxY = arr[j + 1];
                }
            }

            var padNib = 0.0293;
            minX -= padNib;
            maxX += padNib;
            minY -= padNib;
            maxY += padNib * 4.5;

            var bw = Math.max(0.01, maxX - minX);
            var bh = Math.max(0.01, maxY - minY);
            var scale = Math.min(width / bw, height / bh);
            var ox = (width - bw * scale) * 0.5 - minX * scale;
            var oy = (height - bh * scale) * 0.5 - minY * scale;

            var nib = Math.max(2.1, 0.0293 * scale);

            var lengths = [];
            var totalLen = 0;
            var endPts = [];
            for (var i = 0; i < strokes.length; ++i) {
                var st = strokes[i];
                var len = 0;
                for (var k = 2; k < st.length; k += 2) {
                    var dx = (st[k] - st[k - 2]) * scale;
                    var dy = (st[k + 1] - st[k - 1]) * scale;
                    len += Math.sqrt(dx * dx + dy * dy);
                }
                lengths.push(len);
                totalLen += len;
                endPts.push({
                    x: ox + st[st.length - 2] * scale,
                    y: oy + st[st.length - 1] * scale
                });
            }
            if (totalLen <= 0.1) return;

            var budget = totalLen * root._write;
            var mistAlpha = 0.36 * (0.65 + 0.35 * root._hover);
            var c = root.ink;
            var r255 = Math.round(c.r * 255);
            var g255 = Math.round(c.g * 255);
            var b255 = Math.round(c.b * 255);
            var inkCss = "rgba(" + r255 + "," + g255 + "," + b255 + ",1.0)";
            var mistCss = "rgba(" + r255 + "," + g255 + "," + b255 + "," + mistAlpha.toFixed(3) + ")";

            ctx.fillStyle = mistCss;
            var buckets = [nib * 0.13, nib * 0.21, nib * 0.29];
            var speckBudget = budget;
            for (var si = 0; si < strokes.length && speckBudget > 0; ++si) {
                var sArr = strokes[si];
                var sLen = lengths[si];
                var sTake = Math.min(speckBudget, sLen);
                speckBudget -= sTake;
                var frac = sLen > 0 ? sTake / sLen : 1.0;
                var count = Math.min(48, Math.max(6, Math.floor(sLen / nib * 1.3)));
                for (var m = 0; m < count; ++m) {
                    var along = _seeded(si * 131 + m * 7.3);
                    if (along > frac) continue;
                    var segIdx = Math.min(sArr.length / 2 - 2, Math.floor(along * (sArr.length / 2 - 1))) * 2;
                    var t = (along * (sArr.length / 2 - 1)) % 1.0;
                    var px = ox + (sArr[segIdx] + (sArr[segIdx + 2] - sArr[segIdx]) * t) * scale;
                    var py = oy + (sArr[segIdx + 1] + (sArr[segIdx + 3] - sArr[segIdx + 1]) * t) * scale;
                    var ang = _seeded(si * 53 + m * 19.1) * 6.28318;
                    var sp = nib * (0.9 + _seeded(si * 97 + m * 31.7) * 2.5);
                    var bIdx = Math.floor(_seeded(si * 17 + m * 11.3) * 3) % 3;
                    ctx.beginPath();
                    ctx.arc(px + Math.cos(ang) * sp, py + Math.sin(ang) * sp, buckets[bIdx], 0, 6.28318);
                    ctx.fill();
                }
            }

            ctx.strokeStyle = inkCss;
            ctx.lineWidth = nib;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            var budgetRef = { rem: budget };
            for (var pi = 0; pi < strokes.length && budgetRef.rem > 0; ++pi) {
                _drawSmoothPolyline(ctx, strokes[pi], ox, oy, scale, budgetRef);
            }

            if (root._drip > 0.01) {
                endPts.sort(function(a, b) { return b.y - a.y; });
                ctx.fillStyle = inkCss;
                for (var d = 0; d < Math.min(2, endPts.length); ++d) {
                    var dp = endPts[d];
                    var dLen = nib * (d === 0 ? 3.2 : 2.1) * (root._drip + 0.4 * root._hover);
                    var dW = nib * 0.45;
                    ctx.beginPath();
                    ctx.moveTo(dp.x - dW * 0.7, dp.y);
                    ctx.quadraticCurveTo(dp.x - dW * 0.22, dp.y + dLen * 0.55, dp.x - dW, dp.y + dLen - dW);
                    ctx.arc(dp.x, dp.y + dLen - dW, dW, Math.PI, 0, true);
                    ctx.quadraticCurveTo(dp.x + dW * 0.22, dp.y + dLen * 0.55, dp.x + dW * 0.7, dp.y);
                    ctx.closePath();
                    ctx.fill();
                }
            }
        }
    }

    HoverHandler {
        id: tagHover
        enabled: root.clickable
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.clickable
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.replay();
            root.clicked();
        }
    }
}
