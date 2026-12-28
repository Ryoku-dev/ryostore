import QtQuick
import inir.services

Item {
    id: root

    property string value: ""
    property string placeholder: ""
    property string glyph: ""
    property bool rounded: false
    property bool clearable: false
    property bool secret: false
    property bool monospace: false
    property bool navigates: false
    readonly property bool typing: input.activeFocus
    signal stepped(int by)
    property alias input: input
    signal edited(string value)
    signal entered()
    signal escaped()

    readonly property bool hovered: pointer.hovered

    function take(): void { input.forceActiveFocus() }
    function clear(): void { input.text = ""; root.edited("") }

    implicitWidth: Lattice.s(240)
    implicitHeight: Lattice.controlHeight
    activeFocusOnTab: false
    Accessible.role: Accessible.EditableText
    Accessible.name: root.placeholder

    onValueChanged: if (input.text !== root.value) input.text = root.value

    Rectangle {
        anchors.fill: parent
        radius: root.rounded ? height / 2 : Lattice.radiusControl
        color: !root.enabled ? Lattice.fillDisabled : input.activeFocus && !root.rounded ? Lattice.input : root.hovered ? Lattice.fillHover : Lattice.fill
        border.width: root.rounded && !input.activeFocus ? 0 : 1
        border.color: root.rounded && input.activeFocus ? Lattice.accent : Lattice.strokeControl
        clip: true

        Rectangle {
            visible: !root.rounded
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: input.activeFocus ? 2 : 1
            color: input.activeFocus ? Lattice.accent : Lattice.strong
            opacity: input.activeFocus ? 1 : 0.6
        }
    }

    LGlyph {
        id: lead
        visible: root.glyph.length > 0
        x: Lattice.space4
        anchors.verticalCenter: parent.verticalCenter
        text: root.glyph
        color: Lattice.textSecondary
    }

    TextInput {
        id: input
        anchors.left: lead.visible ? lead.right : parent.left
        anchors.leftMargin: lead.visible ? Lattice.space3 : root.rounded ? Lattice.s(18) : Lattice.space4
        anchors.right: wipe.visible ? wipe.left : parent.right
        anchors.rightMargin: wipe.visible ? Lattice.space2 : root.rounded ? Lattice.s(18) : Lattice.space4
        anchors.verticalCenter: parent.verticalCenter
        text: root.value
        color: Lattice.text
        selectionColor: Lattice.accent
        selectedTextColor: Lattice.accentInk
        font.family: root.monospace ? Lattice.mono : Lattice.font
        font.pixelSize: Lattice.body
        renderType: Text.NativeRendering
        clip: true
        selectByMouse: true
        activeFocusOnTab: root.enabled
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        onTextEdited: root.edited(input.text)
        onAccepted: root.entered()
        Keys.onUpPressed: event => {
            if (root.navigates) root.stepped(-1)
            event.accepted = root.navigates
        }
        Keys.onDownPressed: event => {
            if (root.navigates) root.stepped(1)
            event.accepted = root.navigates
        }
        Keys.onEscapePressed: event => {
            if (input.text.length > 0 && root.clearable) { root.clear(); event.accepted = true }
            else { root.escaped(); event.accepted = root.navigates }
        }

        LText {
            anchors.fill: parent
            visible: input.text.length === 0 && !input.preeditText
            text: root.placeholder
            color: Lattice.textTertiary
            font.family: input.font.family
        }
    }

    LButton {
        id: wipe
        kind: "subtle"
        visible: root.clearable && input.text.length > 0
        anchors.right: parent.right
        anchors.rightMargin: Lattice.space1 + 1
        anchors.verticalCenter: parent.verticalCenter
        width: Lattice.s(28)
        height: Lattice.s(24)
        radius: Lattice.radiusSmall
        icon: "dismiss"
        iconSize: Lattice.s(12)
        activeFocusOnTab: false
        tip: Translation.tr("Clear")
        onClicked: { root.clear(); input.forceActiveFocus() }
    }

    LPointer {
        id: pointer
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.IBeamCursor
    }
}
