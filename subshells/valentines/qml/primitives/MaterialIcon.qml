/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Text {
    id: root

    property string icon: ""
    property int size: 20
    property bool filled: false
    property int weight: 500

    text: icon
    color: ValenPalette.text
    font.family: Type.iconFamily
    font.pixelSize: size
    font.weight: weight
    font.variableAxes: ({
        "FILL": filled ? 1 : 0,
        "wght": weight,
        "GRAD": 0,
        "opsz": Math.max(20, Math.min(48, size))
    })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
}
