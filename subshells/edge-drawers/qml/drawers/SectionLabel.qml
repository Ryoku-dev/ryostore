import QtQuick
import "kit"

// The name of a group of rows. Where the style is ruled or etched, a line runs from it
// to the end of what it is in; an etched one ends on a pad.
PlainLabel {
    id: label
    readonly property bool own: Theme.follows
    property bool dark: false        // on a row that is solid
    property bool quiet: false       // only Ryoku's own style makes it stand out
    fs: label.cfg.fontSize - (Theme.trim.ruled ? 3 : label.quiet ? 1 : 2)
    strong: label.quiet ? label.own && !label.cut : !label.cut
    engraved: true
    color: label.dark ? Theme.accentInk : label.own ? Theme.trim.head : label.quiet ? Theme.dim : Theme.accent
    font.capitalization: label.cut || (label.look.shout && !label.quiet) ? Font.AllUppercase : Font.MixedCase
    font.letterSpacing: label.cut ? 1.2 : label.look.shout && !label.quiet ? 1 : 0
    readonly property bool etched: Theme.trim.etched && !label.quiet
    Rectangle {
        id: run
        visible: Theme.trim.ruled || label.etched
        x: label.leftPadding + label.contentWidth + 10
        y: label.topPadding + label.contentHeight / 2
        width: Math.max(0, (label.parent ? label.parent.width - 2 * label.x : 0) - x - label.leftPadding)
        height: 1
        color: label.dark ? Qt.rgba(Theme.accentInk.r, Theme.accentInk.g, Theme.accentInk.b, 0.35) : Theme.hair
        Rectangle {
            visible: label.etched && run.width > 8
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            width: 5; height: 5; radius: 2.5
            color: label.dark ? Theme.accentInk : Theme.accent
        }
    }
}
