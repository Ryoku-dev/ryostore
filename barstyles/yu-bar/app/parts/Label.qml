import QtQuick

// Body text of the active style.
Text {
    property var look
    color: look.text
    textFormat: Text.PlainText
    font.family: look.family
    font.weight: look.bodyWeight
    font.pixelSize: 14
}
