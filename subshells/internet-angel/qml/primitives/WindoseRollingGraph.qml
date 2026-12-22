/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Exact NSO Task Manager pastel pink/blue rolling pixel graph
Rectangle {
    id: graph

    property var samples: []
    property real currentValue: 0
    property color bgColor: WindosePalette.graphTrack
    property color fillColor: WindosePalette.graphFill
    property color ridgeColor: WindosePalette.ink
    property bool showBorder: false

    implicitWidth: 108
    implicitHeight: 36
    color: bgColor
    border.width: showBorder ? 2 : 0
    border.color: WindosePalette.ink

    onSamplesChanged: canvas.requestPaint()
    onCurrentValueChanged: canvas.requestPaint()
    onFillColorChanged: canvas.requestPaint()
    onBgColorChanged: canvas.requestPaint()
    onRidgeColorChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        anchors.margins: graph.showBorder ? 2 : 0

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            // Subtle retro pixel gridlines
            ctx.fillStyle = "#264D23CF";
            for (var gy = Math.floor(height / 3); gy < height; gy += Math.floor(height / 3)) {
                ctx.fillRect(0, gy, width, 1);
            }
            for (var gx = 16; gx < width; gx += 16) {
                ctx.fillRect(gx, 0, 1, height);
            }

            var arr = graph.samples || [];
            if (arr.length === 0) {
                var h0 = Math.max(4, Math.round(height * Math.max(0, Math.min(1, graph.currentValue))));
                ctx.fillStyle = graph.fillColor;
                ctx.fillRect(0, height - h0, width, h0);
                return;
            }
            var step = Math.max(2, Math.floor(width / Math.max(1, arr.length)));
            var totalW = step * arr.length;
            var startX = Math.max(0, width - totalW);
            for (var i = 0; i < arr.length; ++i) {
                var v = Math.max(0, Math.min(1, Number(arr[i]) || 0));
                var bh = Math.max(4, Math.round(v * height));
                bh = Math.round(bh / 2) * 2;
                ctx.fillStyle = graph.fillColor;
                ctx.fillRect(startX + i * step, height - bh, step, bh);
                // Crisp 2px top waveform ridge
                ctx.fillStyle = graph.ridgeColor;
                ctx.fillRect(startX + i * step, height - bh, step, 2);
            }
        }
    }
}
