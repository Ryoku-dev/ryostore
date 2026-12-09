import QtQuick

// The search line. It holds the keyboard for the whole launcher.
Item {
    id: root

    property var look
    property var session
    // grid layouts take the left and right arrows for the selection
    property bool gridKeys: false
    property bool centred: false
    property bool closeMark: true
    property real textSize: 18

    signal dismiss()
    signal playPause()
    // -1 smaller, 1 larger, 0 back to medium
    signal resize(int step)

    function focusInput() { input.forceActiveFocus(); }

    Surface {
        anchors.fill: parent
        visible: !root.look.ink
        radius: root.look.style.radius
        chamfer: root.look.galdr ? root.look.style.chamferSize : 0
        cuts: [false, true, false, root.centred]
        fill: root.look.galdr ? root.look.text : root.look.raised
    }
    Rectangle {
        visible: root.look.brutal
        width: 4; height: parent.height
        color: root.look.accent
    }
    Rectangle {
        visible: root.look.ink
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: root.look.alpha(root.look.text, 0.4)
    }

    TextInput {
        id: input
        anchors {
            left: parent.left; leftMargin: root.look.ink ? 12 : 24
            right: esc.visible ? esc.left : parent.right; rightMargin: 16
            verticalCenter: parent.verticalCenter
        }
        clip: true
        focus: true
        horizontalAlignment: root.centred && root.look.ink ? TextInput.AlignHCenter : TextInput.AlignLeft
        color: root.look.galdr ? root.look.surface : root.look.text
        selectionColor: root.look.accent
        selectedTextColor: root.look.accentInk
        font.family: root.look.family
        font.weight: root.look.bodyWeight
        font.pixelSize: root.textSize
        text: root.session.query
        onTextEdited: root.session.query = text
        cursorDelegate: Rectangle {
            id: caret
            width: root.look.ink ? 1 : 2
            color: root.look.galdr ? root.look.surface : root.look.ink ? root.look.text : root.look.accent
            visible: input.cursorVisible && !(root.centred && root.look.ink && input.text.length === 0)
        }

        Keys.onPressed: event => {
            const s = root.session;
            event.accepted = true;
            switch (event.key) {
            case Qt.Key_Escape: root.dismiss(); break;
            case Qt.Key_Return:
            case Qt.Key_Enter: s.activate(s.selected); break;
            case Qt.Key_Down: s.move(0, 1); break;
            case Qt.Key_Up: s.move(0, -1); break;
            case Qt.Key_Tab: s.cycleCategory(1); break;
            case Qt.Key_Backtab: s.cycleCategory(-1); break;
            case Qt.Key_Left:
                if (root.gridKeys) s.move(-1, 0); else event.accepted = false;
                break;
            case Qt.Key_Right:
                if (root.gridKeys) s.move(1, 0); else event.accepted = false;
                break;
            case Qt.Key_Plus:
            case Qt.Key_Equal:
                if (event.modifiers & Qt.ControlModifier) root.resize(1); else event.accepted = false;
                break;
            case Qt.Key_Minus:
                if (event.modifiers & Qt.ControlModifier) root.resize(-1); else event.accepted = false;
                break;
            case Qt.Key_0:
                if (event.modifiers & Qt.ControlModifier) root.resize(0); else event.accepted = false;
                break;
            case Qt.Key_P:
                if (event.modifiers & Qt.ControlModifier) root.playPause(); else event.accepted = false;
                break;
            default: event.accepted = false;
            }
        }

        Text {
            anchors.fill: parent
            visible: input.text.length === 0
            horizontalAlignment: input.horizontalAlignment
            verticalAlignment: Text.AlignVCenter
            leftPadding: root.centred && root.look.ink ? 0 : 10
            elide: Text.ElideRight
            text: root.look.ink ? root.look.t("what are you looking for?") : root.look.t("Search apps and files…")
            color: root.look.galdr ? root.look.mix(root.look.surface, root.look.text, 0.45) : root.look.muted
            font: input.font
        }
    }

    Meta {
        id: esc
        visible: !root.look.ink && root.closeMark
        anchors { right: parent.right; rightMargin: 22; verticalCenter: parent.verticalCenter }
        look: root.look
        text: root.look.t("ESC")
        font.pixelSize: 12
        color: root.look.galdr ? root.look.surface : root.look.muted
        MouseArea { anchors.fill: parent; anchors.margins: -10; cursorShape: Qt.PointingHandCursor; onClicked: root.dismiss() }
    }
}
