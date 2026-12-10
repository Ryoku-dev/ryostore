import QtQuick
import "../lib/decor.js" as Paths

// Galdr's seal: a rune in a diamond.
Item {
    id: root

    property var look
    property string rune: "ᚷ"
    property bool solid: false

    width: 36
    height: width

    Mark {
        d: Paths.diamond(root.width / 2, root.height / 2, root.width / 2 - 1)
        fill: root.look.alpha(root.look.accent, root.solid ? 0.92 : 0.1)
        stroke: root.look.alpha(root.look.accent, 0.9)
        line: 1.5
    }
    Mark {
        d: Paths.diamond(root.width / 2, root.height / 2, root.width * 0.37)
        stroke: root.look.alpha(root.solid ? root.look.surface : root.look.accent, 0.55)
        line: 0.9
    }
    Text {
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: root.rune
        color: root.solid ? root.look.surface : root.look.accentText
        font.family: root.look.runes
        font.pixelSize: root.width * 0.4
    }
}
