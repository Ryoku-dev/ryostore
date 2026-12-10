import QtQuick

// Titles and big numbers in the display type.
Text {
    property var look
    color: look.text
    font.family: look.display
    font.weight: look.displayWeight
}
