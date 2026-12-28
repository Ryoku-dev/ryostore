import QtQuick
import inir.modules.common.widgets

// A sign on a surface no family draws for itself: the character a terminal would use where there is one, and otherwise
// the shell's own glyph with square corners.
Item {
    id: root

    property string text: ""
    property real size: Tui.fontSize
    property color color: Tui.fg
    readonly property string sign: ({
        check: "✓", done: "✓", close: "x", cancel: "x", add: "+", remove: "-", expand_more: "v", keyboard_arrow_down: "v", arrow_drop_down: "v", arrow_downward: "v",
        expand_less: "^", keyboard_arrow_up: "^", arrow_upward: "^", chevron_right: ">", arrow_forward: ">", navigate_next: ">", chevron_left: "<", arrow_back: "<",
        navigate_before: "<", search: "/", terminal: "$", info: "i", help: "?", question_mark: "?", priority_high: "!", warning: "!", error: "!", more_horiz: "..", more_vert: ":",
        tune: "≡", settings: "*", content_paste: "¶", wallpaper: "▓", keyboard: "⌨", language: "@", speed: "»"
    })[root.text] ?? ""

    implicitWidth: root.size
    implicitHeight: root.size
    width: root.size
    height: root.size
    TText {
        anchors.centerIn: parent
        visible: root.sign.length > 0
        width: undefined
        height: implicitHeight
        topPadding: 0
        bottomPadding: 0
        lineHeightMode: Text.ProportionalHeight
        lineHeight: 1
        elide: Text.ElideNone
        say: root.sign
        color: root.color
        font.pixelSize: Math.max(8, Math.round(root.size * 0.95))
        font.letterSpacing: 0
        font.bold: true
    }
    Loader {
        anchors.centerIn: parent
        active: root.sign.length === 0 && root.text.length > 0
        sourceComponent: MaterialSymbol { nativeFamilyGlyph: false; text: root.text; iconSize: root.size; color: root.color }
    }
}
