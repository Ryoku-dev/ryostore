pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "notes.js" as Notes

// All notes of the category shown, newest first. `view` is the NotesView.
ItemList {
    id: listView
    objectName: "notes"
    required property var view
    fs: listView.view.fs
    model: listView.view.store.entries
    readonly property var current: listView.view.store.entries[listView.currentIndex]
    // its own would take the arrows before the page's `keys`
    keyNavigationEnabled: false
    empty: "No notes yet"
    delegate: Item {
        id: row
        required property var modelData
        required property int index
        readonly property bool selected: row.index === listView.currentIndex
        readonly property bool editing: listView.view.naming === listView.view.keyOf(row.modelData) && listView.view.page === "list"
        onEditingChanged: if (row.editing) title.start(row.modelData.title)
        width: listView.width
        height: listView.view.rowH
        HoverHandler { id: hover }
        RowPlate { id: under; editing: row.editing; listed: true; last: row.index === listView.count - 1; hovered: hover.hovered; selected: row.selected }
        PlainLabel {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.right: where.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            visible: !row.editing
            fs: listView.view.fs
            text: row.modelData.title
            color: under.on(Theme.bright)
        }
        NameEdit {
            id: title
            z: 1
            visible: row.editing
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.right: where.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            fs: listView.view.fs
            onDone: text => listView.view.named(row.modelData, text)
            onCancelled: if (row.editing) listView.view.stopNaming()
        }
        PlainLabel {
            id: where
            anchors.right: bin.visible ? bin.left : parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, row.width * 0.5)
            elide: Text.ElideLeft
            fs: listView.view.fs - 2
            text: row.modelData.uid ? "unsaved"
                : listView.view.store.category === "" && row.modelData.category ? row.modelData.category
                : !listView.view.store.inside(row.modelData.path) ? listView.view.store.short(Notes.dirOf(row.modelData.path))
                : Qt.formatDate(new Date(row.modelData.touched), "d MMM")
            figure: true
            color: under.softOn(row.modelData.uid ? Theme.accent : Theme.faint)
        }
        MouseArea {
            anchors.fill: parent
            enabled: !row.editing
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton) { listView.view.openEntry(row.modelData); return; }
                listView.currentIndex = row.index;
                listView.view.askNote(row.modelData, row, mouse.x, mouse.y);
            }
        }
        IconButton {
            id: bin
            dark: under.lit
            objectName: "delete-" + row.modelData.title
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            visible: hover.hovered || row.selected
            fs: listView.view.fs - 2
            text: "delete"
            onClicked: listView.view.store.trash.removeEntry(row.modelData)
        }
    }
}
