pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// A note on the board, as it is written; a press opens it, a press on a box
// ticks it.
Item {
    id: root

    property var note: ({})
    property real fine: 2
    signal opened

    readonly property real px: Math.min(17, root.note.size ?? 15)
    readonly property var lines: String(root.note.text ?? "").replace(/\s+$/, "").split("\n")
    readonly property int most: 9
    readonly property bool hot: over.hovered
    height: Math.max(74, Math.min(236, words.height + 46))
    Component.onCompleted: TagFonts.need(root.note.font)
    HoverHandler {
        id: over
    }

    NoteSheet {
        id: sheet
        anchors.fill: parent
        note: root.note
        fine: root.fine
        pitch: root.px * 1.55
        first: 11 + root.px * 1.50
        seed: Math.abs(Math.sin((root.note.made ?? 1) % 100000)) % 1
        hot: root.hot ? 1 : 0
        Behavior on hot {
            NumberAnimation {
                duration: Theme.t200
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        Accessible.role: Accessible.Button
        Accessible.name: root.lines[0]
        onClicked: root.opened()
    }
    Item {
        x: 14
        y: 11
        width: parent.width - 28
        height: Math.min(words.height, root.height - 40)
        clip: true
        Column {
            id: words
            width: parent.width
            Repeater {
                model: root.lines.slice(0, root.most)
                delegate: Item {
                    id: line
                    required property string modelData
                    required property int index
                    readonly property bool box: /^[□■]/.test(line.modelData)
                    readonly property bool done: line.modelData.charAt(0) === "■"
                    width: words.width
                    height: Math.max(root.px * 1.55, text_.height)
                    Rectangle {
                        visible: line.box
                        y: (root.px * 1.55 - height) / 2
                        width: Math.round(root.px * 0.86)
                        height: width
                        color: line.done ? sheet.mark : "transparent"
                        border.width: 1.2
                        border.color: sheet.mark
                        radius: Theme.ryoku ? 0 : 2
                        Icon {
                            visible: line.done
                            anchors.centerIn: parent
                            name: "check"
                            size: parent.width - 2
                            color: sheet.paper
                        }
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -5
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Notes.change(root.note.id, {
                                text: Notes.ticked(root.note.text, root.lines.slice(0, line.index).join("\n").length + (line.index > 0 ? 1 : 0))
                            })
                        }
                    }
                    Txt {
                        id: text_
                        x: line.box ? root.px * 1.35 : 0
                        width: parent.width - x
                        text: line.box ? line.modelData.slice(1).trim() : line.modelData
                        font.family: TagFonts.family(root.note.font)
                        font.pixelSize: Math.round(root.px * TagFonts.fit(root.note.font))
                        font.strikeout: line.done
                        weight: line.index === 0 && root.lines.length > 1 && !line.box ? Font.DemiBold : Font.Normal
                        horizontalAlignment: line.box ? Text.AlignLeft : [Text.AlignLeft, Text.AlignHCenter, Text.AlignRight][root.note.align ?? 0]
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        lineHeight: root.px * 1.55
                        lineHeightMode: Text.FixedHeight
                        color: line.done ? sheet.faint : sheet.words
                    }
                }
            }
        }
    }
    Txt {
        x: 14
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        text: root.lines.length > root.most ? "+" + (root.lines.length - root.most) : GitHub.ago(new Date(root.note.edited ?? 0).toISOString())
        font.pixelSize: 11
        color: sheet.faint
    }
    // Pinned: a star, or the seal.
    Icon {
        visible: root.note.pin && !root.hot
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        name: "pin"
        size: 14
        color: sheet.mark
    }
    Row {
        visible: root.hot
        anchors.right: parent.right
        anchors.rightMargin: 22
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 1
        Repeater {
            model: [["pin", "mePin"], ["copy", "ghCopy"], ["trash", "remove"]]
            delegate: GlyphBtn {
                id: deed
                required property var modelData
                icon: deed.modelData[0]
                iconSize: 14
                label: I18n.t(deed.modelData[1])
                iconColor: deed.hovered || deed.modelData[0] === "pin" && root.note.pin ? sheet.mark : sheet.faint
                onClicked: {
                    if (deed.modelData[0] === "pin")
                        Notes.change(root.note.id, {
                            pin: !root.note.pin
                        });
                    else if (deed.modelData[0] === "copy")
                        Notes.copy(root.note.id);
                    else
                        Notes.drop(root.note.id);
                }
            }
        }
    }
}
