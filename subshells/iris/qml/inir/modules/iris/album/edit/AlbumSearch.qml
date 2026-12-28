import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// Edit Mode's find field, as a line on the page: the glass, the words, a cross to clear them, and the hairline they stand
// on, which takes the ink's full weight while it is typed in.
Item {
    id: root

    property string placeholder: ""
    property string text: ""
    readonly property bool typing: input.activeFocus
    readonly property real d: IrisStyle.density
    // Enter, and the arrow down out of the field.
    signal accepted()
    signal descended()
    function focusInput(): void { input.forceActiveFocus() }
    function type(what: string): void { input.forceActiveFocus(); input.insert(input.length, what) }
    function clear(): void { root.text = ""; input.focus = false }

    implicitHeight: Math.round(40 * root.d)
    MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: root.focusInput() }

    RowLayout {
        anchors.fill: parent
        spacing: Math.round(8 * root.d)

        MaterialSymbol {
            text: "search"
            iconSize: Math.round(19 * root.d)
            font.weight: IrisStyle.weight(Font.DemiBold)
            color: input.activeFocus ? IrisTone.ink : IrisTone.ink2
        }
        TextInput {
            id: input
            Layout.fillWidth: true
            color: IrisTone.ink
            selectionColor: IrisTone.solid
            selectedTextColor: IrisTone.solidInk
            font.family: IrisStyle.fontMain
            font.pixelSize: IrisStyle.typeBody
            clip: true
            text: root.text
            Accessible.name: root.placeholder
            onTextChanged: root.text = text
            onAccepted: root.accepted()
            Keys.onDownPressed: root.descended()
            Keys.onEscapePressed: event => {
                if (input.text.length === 0) { event.accepted = false; return }
                root.clear()
                event.accepted = true
            }

            IrisText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                elide: Text.ElideRight
                text: root.placeholder
                color: IrisTone.ink2
                font.pixelSize: IrisStyle.typeBody
                visible: input.text.length === 0 && !input.inputMethodComposing
            }
        }
        IrisIconButton {
            visible: root.text.length > 0
            implicitWidth: Math.round(26 * root.d)
            implicitHeight: implicitWidth
            buttonRadius: width / 2
            buttonRadiusPressed: buttonRadius
            materialIcon: "close"
            iconSize: Math.round(15 * root.d)
            foreground: IrisTone.ink2
            Accessible.name: Translation.tr("Clear")
            onClicked: root.clear()
        }
    }
    Rectangle {
        readonly property real thick: input.activeFocus ? 2 : 1
        width: parent.width
        height: thick
        y: parent.height - thick
        color: input.activeFocus ? IrisTone.ink : IrisTone.ink3
        opacity: input.activeFocus ? 1 : 0.5
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    }
}
