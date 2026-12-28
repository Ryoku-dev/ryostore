import QtQuick
import inir.services

// A line to type in, a tile of its own. `value` is what is kept: `edited` follows each key, `committed` is Enter or
// leaving the field. Escape puts the kept value back, and so does a line `accepts` turns down.
Rectangle {
    id: root

    property string value: ""
    property string placeholder: ""
    property string glyph: ""
    property bool mono: false
    property bool clearable: false
    property var accepts: null
    // A search field that leads a surface sets its own size.
    property real textSize: 0
    property real glyphSize: NihilStyle.s(18)
    property int textWeight: Font.Medium
    // A line whose keys come from elsewhere (the overview's, through the sheet) shows its caret all the same.
    property bool live: false
    readonly property alias text: input.text
    readonly property bool typing: input.activeFocus
    property alias echoMode: input.echoMode
    // For keys the line hears before it is written in (Keys.forwardTo).
    property alias input: input
    signal edited(string text)
    signal committed(string text)
    // Enter, and the arrows for a list the field steers (the clipboard's, a search's).
    signal entered()
    signal stepped(int by)
    // Left and right, while nothing is written: the grid under the field walks sideways.
    signal walked(int by)
    // Tab and Shift+Tab, for a field that turns the choices beside it (`rotates`) and keeps the keys meanwhile.
    property bool rotates: false
    signal rotated(int by)

    function take(): void { input.forceActiveFocus(); input.selectAll() }
    // Takes the keys with what is written kept, the cursor after it: typing goes on from there.
    function resume(): void { input.forceActiveFocus(); input.cursorPosition = input.length }
    function clear(): void { input.text = ""; root.edited("") }
    // Keys on the screen write where the cursor is.
    function put(words: string): void {
        if (input.selectedText.length > 0) input.remove(input.selectionStart, input.selectionEnd)
        input.insert(input.cursorPosition, words)
        root.edited(input.text)
    }

    onValueChanged: if (!input.activeFocus) input.text = root.value
    // The tile given the keys (`focus: true` in its scope) hands them to the line inside it.
    onActiveFocusChanged: if (root.activeFocus) input.forceActiveFocus()
    Component.onCompleted: input.text = root.value

    implicitWidth: NihilStyle.s(230)
    implicitHeight: NihilStyle.s(40)
    radius: height / 2
    color: NihilStyle.fillHover
    border.width: input.activeFocus ? Math.max(1, NihilStyle.s(1.5)) : 0
    border.color: NihilStyle.accent

    NIcon {
        id: mark
        visible: root.glyph.length > 0
        anchors.left: parent.left
        anchors.leftMargin: NihilStyle.s(13)
        anchors.verticalCenter: parent.verticalCenter
        text: root.glyph
        size: root.glyphSize
        color: NihilStyle.textSecondary
    }

    TextInput {
        id: input
        anchors.left: mark.visible ? mark.right : parent.left
        anchors.leftMargin: NihilStyle.s(mark.visible ? 8 : 15)
        anchors.right: wipe.visible ? wipe.left : parent.right
        anchors.rightMargin: NihilStyle.s(wipe.visible ? 4 : 15)
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        selectByMouse: true
        color: NihilStyle.text
        selectionColor: NihilStyle.accent
        selectedTextColor: NihilStyle.accentText
        font.family: NihilStyle.fontFamily
        font.features: root.mono ? { "tnum": 1 } : ({})
        font.pixelSize: root.textSize > 0 ? root.textSize : Math.max(NihilStyle.textBody, Math.round(root.height * 0.3))
        font.weight: root.textWeight
        Accessible.role: Accessible.EditableText
        Accessible.name: root.placeholder
        onTextEdited: root.edited(input.text)
        onAccepted: root.entered()
        passwordCharacter: "\u25CF"
        Keys.onUpPressed: root.stepped(-1)
        Keys.onDownPressed: root.stepped(1)
        Keys.onLeftPressed: event => { event.accepted = input.length === 0; if (event.accepted) root.walked(-1) }
        Keys.onRightPressed: event => { event.accepted = input.length === 0; if (event.accepted) root.walked(1) }
        Keys.onTabPressed: event => { event.accepted = root.rotates; if (root.rotates) root.rotated(1) }
        Keys.onBacktabPressed: event => { event.accepted = root.rotates; if (root.rotates) root.rotated(-1) }
        function keep(): void {
            if (input.text === root.value) return
            if (root.accepts && !root.accepts(input.text)) { input.text = root.value; return }
            root.committed(input.text)
        }
        onEditingFinished: input.keep()
        Binding on cursorVisible { value: true; when: root.live }
        Keys.onEscapePressed: event => {
            event.accepted = input.text !== root.value
            input.text = root.value
            root.edited(root.value)
        }
    }
    NText {
        anchors.fill: input
        visible: input.text.length === 0 && !input.inputMethodComposing
        text: root.placeholder
        color: NihilStyle.textSecondary
        font.family: input.font.family
        font.pixelSize: input.font.pixelSize
        font.weight: root.textWeight
    }

    NButton {
        id: wipe
        visible: root.clearable && input.text.length > 0
        anchors.right: parent.right
        anchors.rightMargin: NihilStyle.s(6)
        anchors.verticalCenter: parent.verticalCenter
        width: NihilStyle.s(28)
        height: NihilStyle.s(28)
        tone: "transparent"
        icon: "close"
        iconSize: NihilStyle.s(16)
        Accessible.name: Translation.tr("Clear")
        onClicked: { root.clear(); input.forceActiveFocus() }
    }
}
