import QtQuick

// Text in the active style's body type.
Text {
    property var look
    color: look.text
    font.family: look.family
    font.weight: look.bodyWeight
    font.pixelSize: 16
}
