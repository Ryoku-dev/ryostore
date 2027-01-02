import QtQuick
import "kit"
import "look.js" as Look

// One line of text in a drawer, in its style. It is shown as it is and cut off
// where it must be.
Text {
    id: label

    required property var cfg
    property real fs: label.cfg.fontSize
    property bool strong: false
    property bool heading: false    // ours, not the user's words: a style may capitalise it

    property bool figure: false     // a number, a time or a count
    property bool engraved: false   // a title or the name of a group: in Lithic, spaced capitals
    readonly property bool cut: label.engraved && Theme.trim.ruled

    readonly property var look: Look.of(label.cfg.stripStyle)
    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: Theme.bright
    font.family: (label.figure || label.cut) && Theme.trim.figures || Look.font(label.cfg.stripStyle, Theme.font)
    font.pixelSize: label.figure ? label.fs * Theme.trim.figureScale : label.fs
    font.weight: label.strong ? Theme.strong : Font.Normal
    font.capitalization: label.cut || (label.heading && label.look.caps) ? Font.AllUppercase : Font.MixedCase
    font.letterSpacing: label.cut ? 1.2 : 0
}
