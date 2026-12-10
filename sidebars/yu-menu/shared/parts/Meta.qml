import QtQuick

// A small tracked line in the mono family.
Text {
    property var look
    property string label: ""

    text: look.caps(label)
    color: look.muted
    font.family: look.mono
    font.pixelSize: 9
    font.letterSpacing: look.track
    textFormat: Text.PlainText
    elide: Text.ElideRight
    maximumLineCount: 1
}
