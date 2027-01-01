pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Your notes: the board, in two columns, and the one that is open over it.
Item {
    id: root

    property string open: ""
    readonly property var note: Notes.get(root.open)
    // Thrown away while open: back to the board, once the change is through.
    onNoteChanged: if (!root.note && root.open !== "")
        Qt.callLater(root.gone)
    function gone() {
        if (!root.note)
            root.open = "";
    }
    function make() {
        const id = Notes.add();
        if (id !== "")
            root.open = id;
    }
    // An empty one is not kept.
    function shut() {
        const n = root.note;
        root.open = "";
        if (n && n.text.trim() === "")
            Notes.drop(n.id);
    }
    Component.onDestruction: {
        const n = Notes.get(root.open);
        if (n && n.text.trim() === "")
            Notes.drop(n.id);
    }
    // Streaming: nobody reads them.
    Txt {
        visible: Privacy.on
        anchors.centerIn: parent
        text: I18n.t("meHidden")
        color: Theme.text2
    }

    Item {
        id: board
        anchors.fill: parent
        visible: !Privacy.on && opacity > 0
        opacity: root.open === "" ? 1 : 0
        enabled: root.open === ""
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
        // To the shorter column, by how long each will be.
        // Only while it is seen: a letter typed over it moves nothing here.
        property var split: [[], []]
        Binding {
            when: root.open === ""
            target: board
            property: "split"
            value: root.open === "" ? board.columns() : board.split
            restoreMode: Binding.RestoreNone
        }
        function columns() {
            const cols = [[], []], tall = [58, 0];
            for (const n of Notes.sorted) {
                const px = Math.min(17, n.size), row = px * 1.55, wide = 210 / (px * 0.52);
                const h = Math.max(74, Math.min(236, 46 + n.text.replace(/\s+$/, "").split("\n").slice(0, 9).reduce((s, l) => s + row * Math.min(4, Math.max(1, Math.ceil(l.length / wide))), 0)));
                const at = tall[0] <= tall[1] ? 0 : 1;
                cols[at].push(n.id);
                tall[at] += h + 10;
            }
            return cols;
        }
        Flickable {
            id: view
            width: parent.width - (slide.useful ? 24 : 0)
            height: parent.height
            contentHeight: Math.max(left.height, right.height)
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: w => slide.wheel(w)
            }
            component Tiles: Column {
                id: tiles
                property int col: 0
                width: (view.width - 10) / 2
                spacing: 10
                Item {
                    visible: tiles.col === 0
                    width: parent.width
                    height: 48
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: I18n.t("meNew")
                    Keys.onReturnPressed: root.make()
                    Rectangle {
                        anchors.fill: parent
                        color: Theme.alpha(Theme.deepest, fresh.containsMouse ? 0.75 : 0.45)
                        border.width: 1
                        border.color: fresh.containsMouse || parent.activeFocus ? Theme.select : Theme.hairlineStrong
                    }
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "plus"
                            size: 16
                            color: Theme.accent
                        }
                        Txt {
                            text: I18n.t("meNew")
                            font.pixelSize: 14
                            weight: Font.Medium
                            color: fresh.containsMouse ? Theme.select : Theme.text1
                        }
                    }
                    MouseArea {
                        id: fresh
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.make()
                    }
                }
                Repeater {
                    model: board.split[tiles.col]
                    delegate: NoteTile {
                        id: tile
                        required property string modelData
                        width: tiles.width
                        note: Notes.get(tile.modelData) ?? tile.last
                        // Taken away, it is still what it was until it goes.
                        property var last: ({})
                        onNoteChanged: if (note.id)
                            tile.last = note
                        onOpened: root.open = tile.modelData
                    }
                }
            }
            Tiles {
                id: left
            }
            Tiles {
                id: right
                x: width + 10
                col: 1
            }
        }
        CardSlide {
            id: slide
            list: view
            row: 60
            x: parent.width - width + 5
            height: parent.height
        }
        Txt {
            visible: Notes.loaded && Notes.all.length === 0
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 20
            width: parent.width - 90
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: I18n.t(Notes.sealed ? "meSealed" : "meNotesHint")
            color: Theme.text2
        }
        // Thrown away by mistake?
        Rectangle {
            visible: Notes.gone !== null
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            width: undo.width + 32
            height: 44
            color: Theme.deepest
            border.width: 1
            border.color: Theme.hairlineStrong
            Row {
                id: undo
                anchors.centerIn: parent
                spacing: 14
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("meGone")
                }
                Btn {
                    ends: false
                    size: 28
                    text: I18n.t("meBack")
                    onClicked: Notes.back()
                }
            }
        }
    }

    Loader {
        id: writer
        anchors.fill: parent
        active: root.note !== null && !Privacy.on
        sourceComponent: NoteEditor {
            note: root.note ?? ({})
            onShut: root.shut()
        }
        opacity: writer.active ? 1 : 0
        scale: writer.active ? 1 : 0.95
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
    }
    PageSay {}
}
