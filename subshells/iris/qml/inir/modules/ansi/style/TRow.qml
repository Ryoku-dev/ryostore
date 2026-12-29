import QtQuick

// One row of a TList: a mark for the cursor, the words, and what stands at the far end.
THand {
    id: root

    required property int index
    property var list: ListView.view
    readonly property bool here: root.list !== null && root.list.currentIndex === root.index
    readonly property bool lit: root.here && (root.list?.active ?? false)
    property string words: ""
    property bool label: false
    property string end: ""
    property color tone: Tui.fg
    property color endTone: Tui.dim
    property string lead: ""
    property color leadTone: Tui.dim
    property bool strong: false
    default property alias content: extra.data
    property int indent: 0
    // The letter that presses it, by its place in the words.
    property int hot: -1
    readonly property string said: root.label ? Tui.say(root.words) : root.words
    readonly property color ink: root.lit ? Tui.fg : root.tone

    width: root.list?.width ?? 0
    height: Tui.ch
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onMoved: root.list.currentIndex = root.index
    onClicked: mouse => {
        root.list.currentIndex = root.index
        if (mouse.button === Qt.MiddleButton) root.list.middle(root.index)
        else root.list.used(root.index)
    }
    Accessible.role: Accessible.ListItem
    Accessible.name: root.words

    Rectangle { anchors.fill: parent; color: root.lit ? Tui.cursorRow : root.over ? Tui.hover : "transparent" }
    Rectangle { visible: root.here; width: 2; height: parent.height; color: root.lit ? Tui.accent : Tui.line }
    TText {
        id: mark
        x: Tui.cw * (1 + root.indent)
        visible: root.lead.length > 0
        say: root.lead
        color: root.leadTone
    }
    TText {
        id: face
        x: mark.x + (mark.visible ? mark.implicitWidth + Tui.cw : 0)
        width: Math.max(0, root.width - x - (tail.visible ? tail.width + Tui.cw * 2 : Tui.cw) - extra.width)
        say: root.hot < 0 ? root.said : root.said.slice(0, root.hot) + " " + root.said.slice(root.hot + 1)
        color: root.ink
        font.bold: root.strong
    }
    TText {
        visible: root.hot >= 0 && (root.hot + 1) * Tui.cw < face.width
        x: face.x + root.hot * Tui.cw
        elide: Text.ElideNone
        say: root.said.charAt(root.hot)
        color: Tui.accent
        font.bold: true
        font.underline: true
    }
    Row { id: extra; anchors.right: tail.visible ? tail.left : parent.right; anchors.rightMargin: children.length > 0 ? Tui.cw : 0; height: parent.height }
    TText {
        id: tail
        visible: root.end.length > 0
        anchors.right: parent.right
        anchors.rightMargin: Tui.cw
        width: Math.min(implicitWidth, root.width * 0.5)
        say: root.end
        color: root.lit ? Tui.soft : root.endTone
    }
}
