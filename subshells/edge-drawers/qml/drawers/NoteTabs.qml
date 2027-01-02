pragma ComponentBehavior: Bound
import QtQuick
import "kit"

// The open notes of the category shown, as tabs. `view` is the NotesView.
ListView {
    id: tabRow
    required property var view
    orientation: ListView.Horizontal
    clip: true
    spacing: 4
    boundsBehavior: Flickable.StopAtBounds
    model: tabRow.view.store.shownTabs
    currentIndex: tabRow.view.store.shownTabs.indexOf(tabRow.view.store.current)
    highlightMoveDuration: 120
    // as at the end of the categories
    footer: Item {
        width: tabRow.height
        height: tabRow.height
        IconButton { objectName: "add-note"; anchors.centerIn: parent; fs: tabRow.view.fs - 2; text: "add"; onClicked: tabRow.view.create() }
    }
    delegate: Item {
        id: tab
        required property string modelData
        readonly property string uid: tab.modelData
        readonly property var note: tabRow.view.store.byUid(tab.uid)
        readonly property var entry: ({ uid: tab.uid, path: tab.note ? tab.note.path : "" })
        readonly property bool editing: tabRow.view.naming === tab.uid && tabRow.view.page !== "list"
        onEditingChanged: if (tab.editing) edit.start(tabRow.view.store.titleOf(tab.note))
        readonly property bool here: tab.uid === tabRow.view.store.current
        objectName: "tab-" + tab.uid
        width: tab.editing ? 170 : Math.min(150, name.implicitWidth + 34)
        height: tabRow.height
        HoverHandler { id: tabHover }
        RowPlate { id: back; editing: tab.editing; selected: tab.here; hovered: tabHover.hovered }
        PlainLabel {
            id: name
            visible: !tab.editing
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: end.left
            anchors.rightMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            fs: tabRow.view.fs - 1
            text: tab.note ? tabRow.view.store.titleOf(tab.note) : ""
            color: back.on(tab.here ? Theme.bright : Theme.dim)
        }
        MouseArea {
            anchors.fill: parent
            enabled: !tab.editing
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onDoubleClicked: mouse => { if (mouse.button === Qt.LeftButton) tabRow.view.rename(tab.entry); }
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) tabRow.view.askNote(tab.entry, tab, mouse.x, tab.height);
                else if (mouse.button === Qt.MiddleButton) tabRow.view.store.closeTab(tab.uid);
                else { tabRow.view.store.show(tab.uid); tabRow.view.show("note"); }
            }
        }
        NameEdit {
            id: edit
            visible: tab.editing
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: end.left
            anchors.rightMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            fs: tabRow.view.fs - 1
            onDone: text => tabRow.view.named(tab.entry, text)
            onCancelled: if (tab.editing) tabRow.view.stopNaming()
        }
        // a dot while unsaved, a cross under the pointer
        Item {
            id: end
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            Rectangle {
                objectName: "unsaved"
                anchors.centerIn: parent
                visible: !tabHover.hovered && tab.note !== null && tab.note.unsaved
                width: 6
                height: 6
                radius: Math.min(3, Theme.look.inner)
                color: back.on(Theme.accent)
            }
            IconButton { anchors.centerIn: parent; dark: back.lit; visible: tabHover.hovered; fs: tabRow.view.fs - 4; text: "close"; onClicked: tabRow.view.store.closeTab(tab.uid) }
        }
    }
}
