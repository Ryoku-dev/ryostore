import QtQuick

// A line to write on, with its prompt and the terminal's own cursor.
FocusScope {
    id: root

    property string prompt: "> "
    property color promptTone: Tui.accent
    property string placeholder: ""
    property string name: ""        // what it is for, when nothing beside it says so
    property bool raw: false        // the placeholder is an example, not the shell's words
    property alias text: input.text
    property alias input: input
    property bool secret: false
    signal edited(string text)
    signal entered()
    signal stepped(int by)

    implicitHeight: Tui.ch
    height: Tui.ch
    function take(): void { input.forceActiveFocus(); input.selectAll() }
    function clear(): void { input.text = "" }

    TText { id: lead; say: root.prompt; color: root.promptTone; font.bold: true }
    TText {
        x: lead.width + Tui.cw
        width: root.width - x
        visible: input.text.length === 0 && !input.inputMethodComposing
        label: !root.raw
        say: root.placeholder
        color: Tui.dim
    }
    TextInput {
        id: input
        x: lead.width
        y: Tui.lead
        width: root.width - x
        focus: true
        clip: true
        color: Tui.fg
        selectionColor: Tui.accent
        selectedTextColor: Tui.inkOnAccent
        selectByMouse: true
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordCharacter: "*"
        font.family: Tui.fontFamily
        font.pixelSize: Tui.fontSize
        font.letterSpacing: Tui.tracking
        renderType: TextInput.NativeRendering
        onTextEdited: root.edited(text)
        Keys.onReturnPressed: root.entered()
        Keys.onEnterPressed: root.entered()
        Keys.onUpPressed: root.stepped(-1)
        Keys.onDownPressed: root.stepped(1)
        cursorDelegate: TCursor { running: input.activeFocus; visible: input.activeFocus }
        Accessible.role: Accessible.EditableText
        Accessible.name: root.name || Tui.say(root.placeholder || root.prompt)
    }
}
