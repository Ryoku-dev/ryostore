/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Text in one of the three Pyromaniac voices: "display", "label", "mono".
Text {
    id: t
    property string voice: "label"
    property real size: voice === "display" ? 34 : voice === "mono" ? 15 : 15

    color: Pyro.bone
    renderType: Text.NativeRendering
    font.family: voice === "mono" ? Pyro.mono : Pyro.display
    font.pixelSize: size
    font.variableAxes: voice === "display" ? Pyro.axesDisplay : voice === "label" ? Pyro.axesLabel : ({})
    font.capitalization: voice === "display" ? Font.AllUppercase : Font.MixedCase
    font.features: ({ "tnum": 1 })
    font.hintingPreference: voice === "mono" ? Font.PreferFullHinting : Font.PreferDefaultHinting
    elide: Text.ElideRight
    textFormat: Text.PlainText
}
