import QtQuick
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.style

// Words typed into a well; Enter or leaving it writes them.
Item {
    id: root
    property string text: ""
    property string placeholder: ""
    property string glyph: ""
    property int textSize: PrismTheme.small
    property bool outlined: false
    property bool searchMode: false
    property bool secret: false
    // On a page of words: no well, the text on a hairline that takes the ink while it is typed in.
    property bool bare: false
    readonly property real edge: root.bare ? 0 : PrismTheme.dp(14)
    property alias input: input
    signal committed(string text)
    signal edited(string text)
    // Enter, before the field lets go of focus: a search takes its first hit.
    signal entered(string text)

    implicitWidth: PrismTheme.dp(200)
    implicitHeight: PrismTheme.dp(32)
    onTextChanged: if (!input.activeFocus) { input.text = root.text; input.cursorPosition = 0 }
    Accessible.name: root.placeholder
    // A long value reads from its beginning at rest. Editing keeps Qt's cursor scrolling; passwords never enter a label.
    readonly property bool elided: !input.activeFocus && !root.secret && input.text.length > 0 && input.contentWidth > input.width

    function clearSearch(): void {
        input.text = ""
        root.edited("")
        input.forceActiveFocus(Qt.ShortcutFocusReason)
    }

    // Prism's spectrum is light caught at the well's lower edge, not an outline around the words.
    // It also identifies focus with Glyph off: this belongs to the control's material, not the picture effect.
    PrismWell {
        id: pill
        visible: !root.bare
        anchors.fill: parent
        hovered: area.containsMouse || input.activeFocus
        border.width: PrismTheme.tones && input.activeFocus ? PrismTheme.dp(2) : root.outlined ? 1 : 0
        border.color: PrismTheme.tones && input.activeFocus ? PrismTheme.accent : PrismTheme.fillHover
    }
    Rectangle {
        // A palette of its own has one accent: there the field's edge says the focus.
        visible: !PrismTheme.tones
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: (parent.width - parent.height) * (input.activeFocus ? 1 : area.containsMouse ? 0.72 : 0.35)
        height: Math.max(1, PrismTheme.dp(2))
        opacity: input.activeFocus ? 0.95 : area.containsMouse ? 0.45 : root.searchMode ? 0.22 : 0
        Behavior on width { NumberAnimation { duration: PrismTheme.ms(200); easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 0.2; color: IrisStyle.prismStops[6] }
            GradientStop { position: 0.4; color: IrisStyle.prismStops[5] }
            GradientStop { position: 0.6; color: IrisStyle.prismStops[3] }
            GradientStop { position: 0.8; color: IrisStyle.prismStops[1] }
            GradientStop { position: 1; color: "transparent" }
        }
    }
    Rectangle {
        visible: root.bare
        anchors.bottom: parent.bottom
        width: parent.width
        height: input.activeFocus ? 2 : 1
        color: input.activeFocus ? PrismTheme.ink : PrismTheme.ink3
        opacity: input.activeFocus ? 1 : area.containsMouse ? 0.9 : 0.5
    }
    PrismGlyph {
        id: icon
        visible: root.glyph.length > 0
        x: root.bare ? 0 : PrismTheme.dp(10)
        anchors.verticalCenter: parent.verticalCenter
        text: root.glyph
        iconSize: PrismTheme.dp(16)
        color: input.activeFocus ? PrismTheme.ink : PrismTheme.ink2
    }
    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: root.glyph.length > 0 ? PrismTheme.dp(root.bare ? 24 : 32) : root.edge
        anchors.rightMargin: root.searchMode ? root.height : root.edge
        verticalAlignment: TextInput.AlignVCenter
        renderType: TextInput.NativeRendering
        color: root.elided ? "transparent" : PrismTheme.ink
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordMaskDelay: 0
        selectByMouse: true
        Accessible.name: root.Accessible.name
        Accessible.searchEdit: root.searchMode
        selectionColor: PrismTheme.accent
        selectedTextColor: PrismTheme.inkAccent
        font.family: PrismTheme.fontMain
        font.pixelSize: root.textSize
        clip: true
        activeFocusOnTab: root.enabled && root.visible
        text: root.text
        onAccepted: {
            const value = text
            // Commit through focus loss once, before a search result can unload this field.
            focus = false
            root.entered(value)
        }
        onActiveFocusChanged: if (!activeFocus) {
            if (!root.searchMode && text !== root.text) root.committed(text)
            cursorPosition = 0
        }
        onTextEdited: root.edited(text)
        Keys.onEscapePressed: event => {
            if (root.searchMode) {
                if (text.length === 0) { event.accepted = false; return }
                root.clearSearch()
            } else {
                // Escape cancels an edit. It must never erase and persist an existing setting.
                text = root.text
                focus = false
            }
        }
    }
    PrismText {
        anchors.left: input.left
        anchors.right: input.right
        anchors.verticalCenter: parent.verticalCenter
        visible: root.elided || (input.text.length === 0 && !input.inputMethodComposing)
        text: root.elided ? input.text : root.placeholder
        color: root.elided ? PrismTheme.ink : PrismTheme.ink2
        font.pixelSize: root.textSize
        elide: root.elided && /^~?\//.test(text) ? Text.ElideMiddle : Text.ElideRight
        Accessible.ignored: true
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.IBeamCursor
    }
    PrismRound {
        visible: root.searchMode && input.text.length > 0
        anchors.right: parent.right
        anchors.rightMargin: PrismTheme.dp(3)
        anchors.verticalCenter: parent.verticalCenter
        width: root.height - PrismTheme.dp(6)
        height: width
        ghost: true
        glyph: "close"
        glyphSize: PrismTheme.dp(14)
        Accessible.name: Translation.tr("Clear search")
        onClicked: root.clearSearch()
    }
}
