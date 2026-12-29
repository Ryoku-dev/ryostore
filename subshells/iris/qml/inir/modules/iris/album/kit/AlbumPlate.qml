import QtQuick
import Quickshell.Widgets
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// The picture every row of Album opens with: a cover where the subject has one, or the subject's glyph on a plate of the
// page's colour. One corner, one size a row, so a column of them reads as a list and never as a pile of icons.
Item {
    id: root

    property string source: ""
    property string glyph: "music_note"
    property bool filled: true
    // Full voice for what is live; the page's wash for the rest. A tint of the subject's own (a warning) replaces both.
    property bool live: false
    property color tint: "transparent"
    readonly property bool tinted: root.tint.a > 0
    property real share: 0.2
    readonly property bool painted: root.source.length > 0 && !cover.bare

    implicitWidth: Math.round(34 * IrisStyle.density)
    implicitHeight: implicitWidth

    Rectangle {
        anchors.fill: parent
        visible: !root.painted
        radius: Math.round(root.width * root.share)
        color: root.tinted ? root.tint : root.live ? IrisStyle.accentFill : IrisStyle.surfaceHighest
        MaterialSymbol {
            anchors.centerIn: parent
            text: root.glyph
            fill: root.filled ? 1 : 0
            iconSize: Math.round(root.width * 0.56)
            color: root.tinted || root.live ? IrisStyle.inkOnAccentFill : IrisStyle.text
        }
    }
    IrisArtwork {
        id: cover
        anchors.fill: parent
        visible: root.painted
        source: root.source
        radius: Math.round(root.width * root.share)
        decodeSize: Math.ceil(root.width * 2)
    }
}
