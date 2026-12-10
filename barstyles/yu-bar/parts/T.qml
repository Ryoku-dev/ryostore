import QtQuick

// Body text in the style's family. Always plain: titles and notifications come
// from other programs.
Text {
    property var look

    color: look.text
    font.family: look.family
    font.pixelSize: 13
    font.weight: look.bodyWeight
    textFormat: Text.PlainText
    elide: Text.ElideRight
    maximumLineCount: 1
}
