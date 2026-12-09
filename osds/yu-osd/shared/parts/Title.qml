import QtQuick

// Big numbers and headings in the display family.
Text {
    property var look

    color: look.text
    font.family: look.display
    font.weight: look.displayWeight
    textFormat: Text.PlainText
}
