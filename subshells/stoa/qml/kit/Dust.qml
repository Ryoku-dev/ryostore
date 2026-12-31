import QtQuick

// Specks and hairlines of an old print over everything under it. Tiled, never redrawn.
Image {
    source: Look.art("dust")
    fillMode: Image.Tile
    opacity: (Look.dark ? 0.34 : 0.16) * Math.min(1, Prefs.wear * 1.2)
    asynchronous: true
}
