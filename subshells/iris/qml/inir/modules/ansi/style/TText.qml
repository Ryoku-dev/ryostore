import QtQuick

// A line of the terminal: one weight of one face, every letter in its cell.
Text {
    id: root

    // What the shell says itself follows the chosen case; what people and apps wrote does not.
    property bool label: false
    property string say: ""
    readonly property int lines: Math.max(1, root.lineCount)

    text: root.label ? Tui.say(root.say) : root.say
    font.family: Tui.fontFamily
    font.pixelSize: Tui.fontSize
    font.letterSpacing: Tui.tracking
    font.hintingPreference: Font.PreferFullHinting
    font.features: ({ "calt": 0, "liga": 0 })
    color: Tui.fg
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
    // Always this one: a value that follows the width changes while Qt lays the text out, and that crashes it.
    elide: Text.ElideRight
    topPadding: Tui.lead
    lineHeightMode: Text.FixedHeight
    lineHeight: Tui.ch
    // One line is one cell tall; wrapped text is as tall as its lines, which only an unset height lets grow.
    bottomPadding: -Tui.lead
    height: root.wrapMode === Text.NoWrap ? Tui.ch : undefined
    verticalAlignment: Text.AlignTop
}
