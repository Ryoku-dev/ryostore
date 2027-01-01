pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// One note, open: its sheet to write on, over it what can be done with it,
// and under the brush how it looks: colour, paper, letters.
Item {
    id: root

    property var note: ({})
    property bool dressing: false
    signal shut

    readonly property real px: root.note.size ?? 15
    // From line to line, as the letters have it: the paper's lines follow.
    readonly property real row: area.lineCount > 0 && area.contentHeight > 0 ? area.contentHeight / area.lineCount : root.px * 1.4
    function set(what) {
        Notes.change(root.note.id, what);
    }
    Component.onCompleted: {
        TagFonts.need(root.note.font);
        area.text = root.note.text;
        area.cursorPosition = area.length;
        area.forceActiveFocus();
    }
    Keys.onEscapePressed: root.shut()
    HoverHandler {
        onHoveredChanged: Notes.under = hovered
    }
    Component.onDestruction: Notes.under = false

    // ── Over it
    Row {
        height: 32
        GlyphBtn {
            icon: "chevronLeft"
            label: I18n.t("close")
            onClicked: root.shut()
        }
        GlyphBtn {
            icon: "pin"
            iconSize: 17
            label: I18n.t("mePin")
            active: root.note.pin ?? false
            iconColor: active ? Theme.accent : hovered ? Theme.select : Theme.text2
            onClicked: root.set({
                pin: !root.note.pin
            })
        }
        GlyphBtn {
            icon: "copy"
            iconSize: 17
            label: I18n.t("ghCopy")
            onClicked: Notes.copy(root.note.id)
        }
    }
    Row {
        height: 32
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2
        GlyphBtn {
            icon: "tick"
            iconSize: 17
            label: I18n.t("meTodo")
            onClicked: area.box()
        }
        GlyphBtn {
            icon: "minus"
            iconSize: 16
            label: I18n.t("meSmaller")
            onClicked: root.set({
                size: root.px - 1
            })
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            horizontalAlignment: Text.AlignHCenter
            text: Math.round(root.px)
            font.pixelSize: 14
        }
        GlyphBtn {
            icon: "plus"
            iconSize: 16
            label: I18n.t("meLarger")
            onClicked: root.set({
                size: root.px + 1
            })
        }
        GlyphBtn {
            icon: ["alignLeft", "alignCenter", "alignRight"][root.note.align ?? 0]
            iconSize: 17
            label: I18n.t("meAlign")
            onClicked: root.set({
                align: ((root.note.align ?? 0) + 1) % 3
            })
        }
    }
    Row {
        height: 32
        anchors.right: parent.right
        GlyphBtn {
            icon: "contrast"
            iconSize: 17
            label: I18n.t("meBright")
            active: root.note.bright ?? false
            onClicked: root.set({
                bright: !root.note.bright
            })
        }
        GlyphBtn {
            icon: "brush"
            iconSize: 17
            label: I18n.t("meLook")
            active: root.dressing
            onClicked: root.dressing = !root.dressing
        }
        GlyphBtn {
            icon: "trash"
            iconSize: 17
            label: I18n.t("remove")
            onClicked: Notes.drop(root.note.id)
        }
    }

    // ── The sheet
    NoteSheet {
        id: sheet
        y: 38
        width: parent.width
        height: parent.height - 38 - (root.dressing ? 146 : 0)
        note: root.note
        live: true
        pitch: root.row
        first: 16 + root.row * 0.90 - paper.contentY
        seed: Math.abs(Math.sin((root.note.made ?? 1) % 100000)) % 1
        Behavior on height {
            enabled: Theme.k > 0
            NumberAnimation {
                duration: Theme.t200
                easing.type: Easing.OutCubic
            }
        }
        Flickable {
            id: paper
            x: 20
            y: 16
            width: parent.width - 40
            height: parent.height - 32
            contentHeight: Math.max(height, area.implicitHeight)
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            interactive: false
            function see(r) {
                if (r.y < paper.contentY)
                    paper.contentY = r.y;
                else if (r.y + r.height > paper.contentY + paper.height)
                    paper.contentY = r.y + r.height - paper.height;
            }
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: w => paper.contentY = Math.max(0, Math.min(paper.contentHeight - paper.height, paper.contentY - w.angleDelta.y / 120 * 2 * root.row))
            }
            TextEdit {
                id: area
                width: paper.width
                height: Math.max(implicitHeight, paper.height)
                textFormat: TextEdit.PlainText
                wrapMode: TextEdit.Wrap
                font.family: TagFonts.family(root.note.font)
                font.pixelSize: Math.round(root.px * TagFonts.fit(root.note.font))
                color: sheet.words
                selectionColor: Theme.alpha(sheet.tint, 0.45)
                selectedTextColor: sheet.words
                selectByMouse: true
                persistentSelection: true
                horizontalAlignment: [TextEdit.AlignLeft, TextEdit.AlignHCenter, TextEdit.AlignRight][root.note.align ?? 0]
                Accessible.role: Accessible.EditableText
                Accessible.name: I18n.t("me_notes")
                onTextChanged: {
                    // Too much: what was just put in is cut, not what was there.
                    const over = area.length - Notes.longest;
                    if (over > 0) {
                        const to = area.cursorPosition >= over ? area.cursorPosition : area.length;
                        Notes.tell("meLong");
                        area.remove(to - over, to);
                        return;
                    }
                    if (root.note.id && area.text !== root.note.text)
                        root.set({
                            text: area.text
                        });
                }
                onCursorRectangleChanged: paper.see(area.cursorRectangle)

                function start(at) {
                    return at > 0 ? area.text.lastIndexOf("\n", at - 1) + 1 : 0;
                }
                // The line becomes something to do, or no longer is.
                function box() {
                    const at = area.start(area.cursorPosition), c = area.text.charAt(at);
                    if (c === "□" || c === "■")
                        area.remove(at, at + (area.text.charAt(at + 1) === " " ? 2 : 1));
                    else
                        area.insert(at, "□ ");
                    area.forceActiveFocus();
                }
                // The next line of a list is one too; an empty one ends it.
                Keys.onReturnPressed: event => area.enter(event)
                Keys.onEnterPressed: event => area.enter(event)
                function enter(event) {
                    const at = area.start(area.cursorPosition), line = area.text.slice(at).split("\n")[0];
                    if (!/^[□■]/.test(line) || area.selectedText !== "") {
                        event.accepted = false;
                        return;
                    }
                    if (line.slice(1).trim() === "")
                        area.remove(at, at + line.length);
                    else if (area.cursorPosition < at + 2)
                        // Before its words: a new line above, this one stays.
                        area.insert(at, "□ \n");
                    else
                        area.insert(area.cursorPosition, "\n□ ");
                }
                MouseArea {
                    // On a box: ticked, not a cursor put there.
                    anchors.fill: parent
                    cursorShape: Qt.IBeamCursor
                    function hit(m) {
                        const at = area.start(Math.min(area.length, area.positionAt(m.x, m.y))), c = area.text.charAt(at);
                        if (c !== "□" && c !== "■")
                            return -1;
                        const a = area.positionToRectangle(at), b = area.positionToRectangle(at + 1);
                        return m.y >= a.y && m.y <= a.y + a.height && m.x >= a.x - 6 && m.x <= b.x + 4 ? at : -1;
                    }
                    onPressed: m => {
                        const at = hit(m);
                        if (at < 0) {
                            m.accepted = false;
                            return;
                        }
                        const c = area.text.charAt(at), was = area.cursorPosition;
                        area.remove(at, at + 1);
                        area.insert(at, c === "□" ? "■" : "□");
                        area.cursorPosition = was;
                    }
                }
            }
            Text {
                visible: area.text === ""
                width: paper.width
                text: I18n.t("meWrite")
                font: area.font
                horizontalAlignment: area.horizontalAlignment
                color: sheet.faint
            }
        }
    }

    // ── How it looks
    Loader {
        active: root.dressing
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        sourceComponent: NoteLook {
            note: root.note
            onPicked: what => root.set(what)
        }
    }
}
