/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Exact 4-pane pixel Windose 20 Start emblem (#D94CB4, #83C669, #52FFFF, #F4DA61)
Item {
    id: logo
    implicitWidth: 22
    implicitHeight: 20

    Canvas {
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            // Black crisp pixel outer shadow/outline
            ctx.fillStyle = "#160A3C";
            ctx.fillRect(0, 2, 22, 16);
            ctx.fillRect(2, 0, 18, 20);
            // Top-left magenta pane
            ctx.fillStyle = WindosePalette.startMagenta;
            ctx.fillRect(2, 2, 8, 7);
            // Top-right green pane
            ctx.fillStyle = WindosePalette.startGreen;
            ctx.fillRect(12, 2, 8, 7);
            // Bottom-left cyan pane
            ctx.fillStyle = WindosePalette.startCyan;
            ctx.fillRect(2, 11, 8, 7);
            // Bottom-right yellow pane
            ctx.fillStyle = WindosePalette.startYellow;
            ctx.fillRect(12, 11, 8, 7);
            // Inner crisp pixel highlight specks
            ctx.fillStyle = "#FFFFFF";
            ctx.fillRect(3, 3, 2, 2);
            ctx.fillRect(13, 3, 2, 2);
        }
    }
}
