import QtQuick

// Something to press, as a terminal writes it: [ word ]. `on` and the keys turn it to reverse.
THand {
    id: root

    property string label: ""
    property bool raw: false        // the words are not the shell's own
    property bool plain: false      // no brackets
    property bool on: false
    property bool underline: false
    property bool danger: false
    property bool focusable: true
    property string hot: ""         // the key that presses it
    property string name: root.label
    readonly property bool lit: root.on || root.activeFocus || root.pressed
    readonly property color tone: root.danger ? Tui.red : Tui.accent

    implicitWidth: Math.ceil(face.implicitWidth / Tui.cw - 0.2) * Tui.cw
    implicitHeight: Tui.ch
    height: Tui.ch
    activeFocusOnTab: activeFocus || root.focusable && root.enabled
    opacity: root.enabled ? 1 : 0.45
    Keys.onSpacePressed: root.clicked(null)
    Keys.onReturnPressed: root.clicked(null)
    Accessible.role: Accessible.Button
    Accessible.name: root.name
    Accessible.onPressAction: root.clicked(null)

    Rectangle {
        anchors.fill: parent
        color: root.lit ? root.tone : root.over ? Tui.hover : "transparent"
    }
    TText {
        id: face
        width: parent.width
        readonly property string words: root.raw ? root.label : Tui.say(root.label)
        say: root.plain ? " " + words + " " : root.hot.length > 0 ? "[" + root.hot + "] " + words + " " : "[ " + words + " ]"
        color: root.lit ? Tui.inkOn(root.tone) : root.danger ? Tui.red : root.over ? Tui.fg : Tui.soft
        font.bold: root.lit
        font.underline: root.underline
    }
}
