import QtQuick

// Text in one of Eridu's voices: title, act (italic, something you can do), body, micro, stamp, digits.
Text {
    property string voice: "body"
    property real size: ({ title: 30, act: 19, body: 15, micro: 12, stamp: 34, digits: 20, anton: 60 })[voice]
    color: voice === "micro" ? Look.mute : Look.paper
    font.family: ({ micro: "Barlow Condensed", stamp: "Barlow Condensed", digits: "Share Tech Mono", anton: "Anton" })[voice] || "Poppins"
    font.weight: ({ title: Font.Bold, act: Font.ExtraBold, body: Font.DemiBold, micro: Font.ExtraBold, stamp: Font.Black, digits: Font.Normal, anton: Font.Normal })[voice]
    font.italic: voice === "act" || voice === "stamp"
    font.pixelSize: Look.px(size)
    font.capitalization: voice === "micro" ? Font.AllUppercase : Font.MixedCase
    font.letterSpacing: voice === "micro" ? Look.px(0.6) : 0
    renderType: Text.QtRendering
    textFormat: Text.PlainText
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
