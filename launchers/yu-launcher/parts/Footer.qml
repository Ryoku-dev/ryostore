import QtQuick

// Key hints.
Meta {
    property bool grid: false
    text: look.t(look.ink ? look.mark("%1 MOVE     ↵ OPEN     ⇥ CATEGORY     ESC QUIT")
        : look.mark("%1 NAVIGATE    ↵ OPEN    ⇥ CATEGORY    ESC CLOSE"), [grid ? "↑↓←→" : "↑↓"])
    font.pixelSize: look.ink ? 10 : grid ? 13 : 12
}
