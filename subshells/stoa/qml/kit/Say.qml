import QtQuick

// Text in one of the posters' voices.
Text {
    property string voice: "body"
    property real size: ({ gothic: 40, wide: 18, narrow: 18, serif: 26, body: 13, micro: 10.5, kanji: 22 })[voice]
    property real weight: ({ wide: 850, narrow: 850, body: 460, micro: 520 })[voice] ?? 460
    property real stretch: ({ wide: 125, narrow: 62, body: 100, micro: 112 })[voice] ?? 100
    color: voice === "micro" ? Look.ash : Look.paper
    font.family: ({ gothic: Look.f0.name, serif: Look.f2.name, kanji: Look.f3.name })[voice] || Look.f1.name
    font.variableAxes: voice === "gothic" ? ({ "wdth": 100 }) : voice === "serif" ? ({ "wght": 420 }) : voice === "kanji" ? ({}) : ({ "wdth": stretch, "wght": weight })
    font.pixelSize: Math.max(1, Look.px(size))
    font.capitalization: voice === "micro" || voice === "gothic" || voice === "wide" || voice === "narrow" ? Font.AllUppercase : Font.MixedCase
    font.letterSpacing: voice === "micro" ? Look.px(size) * 0.07 : voice === "wide" ? -Look.px(size) * 0.01 : 0
    renderType: Text.QtRendering
    textFormat: Text.PlainText
    elide: Text.ElideRight
}
