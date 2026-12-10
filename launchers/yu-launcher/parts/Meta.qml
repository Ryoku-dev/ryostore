import QtQuick

// The small tracked line: labels, categories, hints.
Text {
    property var look
    color: look.muted
    font.family: look.ink ? look.family : look.mono
    font.weight: look.bodyWeight
    font.pixelSize: 11
    font.letterSpacing: look.track
}
