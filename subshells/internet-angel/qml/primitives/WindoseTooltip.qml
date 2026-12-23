/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Authentic Windose 20 Pien / tooltip pink speech balloon (#F0D1F1 + #4D23CF border)
Item {
    id: tip

    property string text: ""
    property int maxWidth: 280
    property bool showTail: true

    implicitWidth: Math.min(maxWidth, txt.implicitWidth + 20)
    implicitHeight: txt.implicitHeight + 16 + (showTail ? 10 : 0)

    Rectangle {
        id: box
        x: 0
        y: 0
        width: tip.width
        height: tip.height - (tip.showTail ? 10 : 0)
        color: WindosePalette.titleActive
        border.width: 2
        border.color: WindosePalette.ink

        Text {
            id: txt
            anchors.fill: parent
            anchors.margins: 8
            text: tip.text
            color: WindosePalette.ink
            font.family: Typography.pixel
            font.pixelSize: Typography.sm
            renderType: Text.NativeRendering
            wrapMode: Text.WordWrap
        }
    }

    // Pixel speech tail pointing down-right
    Canvas {
        visible: tip.showTail
        anchors.right: box.right
        anchors.rightMargin: 18
        anchors.top: box.bottom
        anchors.topMargin: -2
        width: 14
        height: 12
        property color fillCol: WindosePalette.titleActive
        property color borderCol: WindosePalette.ink
        onFillColChanged: requestPaint()
        onBorderColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = borderCol;
            ctx.fillRect(0, 0, 12, 2);
            ctx.fillRect(2, 2, 10, 2);
            ctx.fillRect(4, 4, 8, 2);
            ctx.fillRect(6, 6, 6, 2);
            ctx.fillRect(8, 8, 4, 2);
            ctx.fillRect(10, 10, 2, 2);
            ctx.fillStyle = fillCol;
            ctx.fillRect(2, 0, 8, 2);
            ctx.fillRect(4, 2, 6, 2);
            ctx.fillRect(6, 4, 4, 2);
            ctx.fillRect(8, 6, 2, 2);
        }
    }
}
