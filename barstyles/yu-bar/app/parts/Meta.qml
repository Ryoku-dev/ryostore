import QtQuick

// The small tracked capitals line: eyebrows, side menu groups, links.
Text {
    property var look
    color: look.muted
    textFormat: Text.PlainText
    font.family: look.meta
    font.weight: look.bodyWeight
    font.pixelSize: 10
    font.letterSpacing: look.track
    font.capitalization: Font.AllUppercase
}
