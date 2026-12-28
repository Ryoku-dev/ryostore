import QtQuick
import inir.modules.common.glyph

// The wallpaper at the head of a page. It has no frame: it comes apart toward the words, which stand on the sheet itself.
Item {
    id: root
    property real way: 180
    property real start: 0.34
    property real end: 1
    property real radius: NihilStyle.radiusPanel

    NWallpaperPreview { id: shown; anchors.fill: parent; keep: 0 }
    GlyphDissolve {
        surface: "settings"
        anchors.fill: parent
        source: shown
        moving: shown.moving
        way: root.way
        start: root.start
        end: root.end
        radius: root.radius
        pitch: Math.max(4, NihilStyle.s(5))
    }
}
