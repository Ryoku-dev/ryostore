pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "kit"
import "notes.js" as Notes
import "look.js" as Look

// The notes drawer's page: the categories once there are any (CategoryRow.qml),
// the open notes of the one shown as tabs, and below them the note, the list of all
// notes, or the box that asks for a path (NotePath.qml). NoteStore holds the
// notes and decides what is saved when. The keys are in NotesBody.qml.
FocusScope {
    id: root

    required property var ctl
    required property var store
    property bool live: false

    readonly property var cfg: root.ctl.cfg
    readonly property real fs: root.cfg.fontSize
    readonly property real rowH: Math.round(root.fs * 2.5)
    // not for the list that came by itself: nobody has done anything yet
    readonly property bool busy: (root.page !== "note" && !root.offered) || root.typing
    implicitHeight: 572
    readonly property real minHeight: 240
    readonly property real restHeight: root.implicitHeight
    readonly property real maxHeight: root.implicitHeight

    property string page: "note"         // note | list | path
    property bool reading: false         // the note as Markdown
    readonly property var note: root.store.note
    readonly property var editor: {
        void root.store.tabs.count;
        const at = root.store.indexOf(root.store.current);
        return at >= 0 && at < editors.count ? editors.itemAt(at) : null;
    }

    onLiveChanged: {
        if (root.live) { root.store.refresh(root.arrive); return; }
        root.page = "note";
        root.store.writeDrafts();
    }
    onNoteChanged: Qt.callLater(root.refocus)
    // not from under the drawer's settings or help
    function refocus() { if (root.live && root.ctl.page === "main" && !root.typing) root.focusInput(); }
    function focusInput() {
        if (root.page === "path") pathBox.take();
        else if (root.page === "list") listView.forceActiveFocus();
        else if (root.reading) reader.forceActiveFocus();
        else if (root.editor) root.editor.take();
        else root.forceActiveFocus();
    }
    function show(page) {
        root.page = page;
        root.offered = false;
        if (page === "list") { root.store.refresh(); listView.currentIndex = 0; }
        Qt.callLater(root.refocus);
    }
    function askPath(placing) { pathBox.start(placing); root.show("path"); }
    function create() { root.reading = false; root.store.create(); root.show("note"); }
    function toggleReading() { root.reading = !root.reading; root.show("note"); }
    function toggleList() { root.show(root.page === "list" ? "note" : "list"); }
    function openEntry(entry) { if (entry && root.store.openEntry(entry)) root.show("note"); }

    // ── categories and names ──
    // a name is being typed, or the menu is open
    readonly property bool typing: categories.busy || menu.visible || root.naming !== ""
    property string naming: ""           // the note being renamed, by keyOf
    function keyOf(e) { return e.uid || e.path; }
    property bool offered: false         // the list came by itself
    // where a category has notes but none open, the list of them
    function arrive() {
        if (root.store.category !== "" && root.store.blank(root.store.note) && root.store.entries.length > 0) {
            if (root.page === "note") { root.show("list"); root.offered = true; }
        } else if (root.page === "list" && root.offered) root.show("note");
        listView.currentIndex = 0;
    }
    Connections {
        target: root.store
        function onCategoryChanged() { Qt.callLater(root.arrive); }
    }
    function rename(e) { if (e) root.naming = root.keyOf(e); }
    function named(e, text) {
        const wrong = root.store.renameNote(e, text);
        if (wrong !== "") root.store.say(wrong); else root.stopNaming();
    }
    function stopNaming() { root.naming = ""; root.refocus(); }
    // what to do with a note, at a point of `item`
    function askNote(e, item, x, y) {
        const at = item.mapToItem(root, x, y), n = root.store.noteOf(e);
        menu.open([{ name: "Rename", run: () => root.rename(e) }]
            .concat(categories.menuRows(n ? root.store.categoryOf(n) : root.store.categoryAt(e.path), name => root.store.place(e, name)))
            .concat([{ name: "Delete", run: () => root.store.removeEntry(e) }]), at.x, at.y);
    }
    // a question of the tabs, just under the one it is about
    function askTab(rows, tab) { const p = tab.mapToItem(root, 0, tab.height + 4); menu.open(rows, p.x, p.y); }
    // the note the keys are about: the one marked in the list, or the one shown
    function chosen() {
        if (root.page === "list") return { e: listView.current, item: listView.currentItem };
        return root.note ? { e: { uid: root.note.uid, path: root.note.path }, item: tabRow.currentItem } : { e: null, item: null };
    }

    // ── vim (Vim.qml) ──
    // what was last copied or deleted, and looked for, whichever the note
    readonly property var vimShared: ({ reg: "", line: false, found: null })
    readonly property var vim: root.editor ? root.editor.vim : null
    function toggleVim() {
        root.ctl.set("vim", !root.cfg.vim);
        root.store.say(root.cfg.vim ? "Vim keys are on" : "Vim keys are off");
        root.focusInput();
    }
    function vimCommand(line) {
        const s = root.store, set = /^set\s+escape=(.*)$/.exec(line);
        if (line === "") return;
        if (line === "w") s.save();
        else if (line === "q") s.closeTab(s.current);
        else if (line === "wq") { if (s.save()) s.closeTab(s.current); }
        else if (set) {
            const problem = Notes.escapeProblem(set[1]);
            if (problem === "") root.ctl.set("vimEscape", set[1]);
            s.say(problem || (set[1] || "Only Escape") + " leaves insert mode");
        }
        else s.say("There is no :" + line);
    }

    Twice { id: sure }
    function bin(event) {
        const e = root.chosen().e;
        if (e && sure.press(root.keyOf(e), event)) root.store.removeEntry(e);
    }
    function handleKey(event) {
        sure.seen(event);
        const mods = event.modifiers & (Qt.ControlModifier | Qt.ShiftModifier | Qt.AltModifier);
        const ctrl = mods === Qt.ControlModifier, both = mods === (Qt.ControlModifier | Qt.ShiftModifier);
        const s = root.store, k = event.key;
        if (categories.handleKey(event)) {}
        else if (root.page !== "path" && k === Qt.Key_F2 && mods === 0) root.rename(root.chosen().e);
        else if (root.page !== "path" && ctrl && k === Qt.Key_M) { const c = root.chosen(); if (c.e && c.item) root.askNote(c.e, c.item, 10, c.item.height); }
        else if (ctrl && k === Qt.Key_S) s.save();
        else if (both && k === Qt.Key_S) root.askPath(true);
        else if (ctrl && k === Qt.Key_O) root.askPath(false);
        else if (ctrl && k === Qt.Key_N) root.create();
        else if (ctrl && k === Qt.Key_I) root.toggleList();
        else if (ctrl && k === Qt.Key_W) s.closeTab(s.current);
        else if (root.page === "list" && ctrl && (k === Qt.Key_L || k === Qt.Key_H)) categories.step(k === Qt.Key_L ? 1 : -1);
        else if (root.page === "note" && ctrl && (k === Qt.Key_L || k === Qt.Key_H)) s.step(k === Qt.Key_L ? 1 : -1);
        else if (root.page === "note" && ctrl && (k === Qt.Key_J || k === Qt.Key_K)) { const p = root.reading ? reader : root.editor; if (p) p.scroll(k === Qt.Key_J ? 40 : -40); }
        else if (root.page !== "path" && ctrl && k === Qt.Key_D) root.bin(event);
        else if (root.page !== "path" && ctrl && k === Qt.Key_U) root.toggleReading();
        else if (ctrl && k === Qt.Key_Z && s.deleted) s.undoDelete();
        else if (k === Qt.Key_Escape && root.page !== "note") root.show("note");
        else return;
        event.accepted = true;
    }
    Keys.onPressed: event => root.handleKey(event)

    DrawerHeader {
        id: header
        ctl: root.ctl
        title: "Notes"
        icon: "sticky_note_2"
        IconButton { objectName: "first-category"; fs: root.fs; text: "new_label"; visible: !categories.shown; onClicked: categories.add() }
        IconButton { fs: root.fs; text: "add"; onClicked: root.create() }
        IconButton { fs: root.fs; text: "menu_book"; on: root.reading; onClicked: root.toggleReading() }
        IconButton { fs: root.fs; text: "list"; on: root.page === "list"; onClicked: root.toggleList() }
    }

    CategoryRow {
        id: categories
        anchors.top: header.bottom
        anchors.topMargin: categories.shown ? 6 : 0
        cfg: root.cfg
        store: root.store
        kind: "notes"
        onFinished: root.refocus()
        onAsked: (rows, tab) => root.askTab(rows, tab)
    }

    // ── tabs ──
    ListView {
        id: tabRow
        anchors.top: categories.bottom
        anchors.topMargin: 6
        width: parent.width
        height: root.rowH
        orientation: ListView.Horizontal
        clip: true
        spacing: 4
        boundsBehavior: Flickable.StopAtBounds
        model: root.store.shownTabs
        currentIndex: root.store.shownTabs.indexOf(root.store.current)
        highlightMoveDuration: 120
        // as at the end of the categories
        footer: Item {
            width: tabRow.height
            height: tabRow.height
            IconButton { objectName: "add-note"; anchors.centerIn: parent; fs: root.fs - 2; text: "add"; onClicked: root.create() }
        }
        delegate: Item {
            id: tab
            required property string modelData
            readonly property string uid: tab.modelData
            readonly property var note: root.store.byUid(tab.uid)
            readonly property var entry: ({ uid: tab.uid, path: tab.note ? tab.note.path : "" })
            readonly property bool editing: root.naming === tab.uid && root.page !== "list"
            onEditingChanged: if (tab.editing) edit.start(root.store.titleOf(tab.note))
            readonly property bool here: tab.uid === root.store.current
            objectName: "tab-" + tab.uid
            width: tab.editing ? 170 : Math.min(150, name.implicitWidth + 34)
            height: tabRow.height
            HoverHandler { id: tabHover }
            RowPlate { id: back; cfg: root.cfg; editing: tab.editing; selected: tab.here; hovered: tabHover.hovered }
            PlainLabel {
                id: name
                visible: !tab.editing
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: end.left
                anchors.rightMargin: 2
                anchors.verticalCenter: parent.verticalCenter
                cfg: root.cfg
                fs: root.fs - 1
                text: tab.note ? root.store.titleOf(tab.note) : ""
                color: back.on(tab.here ? Theme.bright : Theme.dim)
            }
            MouseArea {
                anchors.fill: parent
                enabled: !tab.editing
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onDoubleClicked: mouse => { if (mouse.button === Qt.LeftButton) root.rename(tab.entry); }
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) root.askNote(tab.entry, tab, mouse.x, tab.height);
                    else if (mouse.button === Qt.MiddleButton) root.store.closeTab(tab.uid);
                    else { root.store.show(tab.uid); root.show("note"); }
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
                cfg: root.cfg
                fs: root.fs - 1
                onDone: text => root.named(tab.entry, text)
                onCancelled: if (tab.editing) root.stopNaming()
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
                    radius: Math.min(3, Look.of(root.cfg.stripStyle).inner)
                    color: back.on(Theme.accent)
                }
                IconButton { anchors.centerIn: parent; dark: back.lit; visible: tabHover.hovered; fs: root.fs - 4; text: "close"; onClicked: root.store.closeTab(tab.uid) }
            }
        }
    }
    Rectangle { id: rule; visible: !Theme.trim.sheets; anchors.top: tabRow.bottom; anchors.topMargin: 6; width: parent.width; height: 1; color: Theme.hair }

    Card {
        id: middle
        cfg: root.cfg
        sheet: root.page !== "list"
        pad: 6
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: rule.bottom
        anchors.topMargin: 8
        anchors.bottom: footer.top
        anchors.bottomMargin: 6

        Repeater {
            id: editors
            model: root.store.tabs
            NoteEditor {
                anchors.fill: parent
                visible: root.page === "note" && !root.reading && uid === root.store.current
                store: root.store
                cfg: root.cfg
                vimShared: root.vimShared
                live: root.live
                onCommand: line => root.vimCommand(line)
                onKey: event => root.handleKey(event)
            }
        }

        // ── reading ──
        Flickable {
            id: reader
            anchors.fill: parent
            visible: root.page === "note" && root.reading
            contentHeight: rendered.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: reader.contentHeight > reader.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
            function scroll(by) { reader.contentY = Math.max(0, Math.min(reader.contentHeight - reader.height, reader.contentY + by)); }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Down) reader.scroll(40);
                else if (event.key === Qt.Key_Up) reader.scroll(-40);
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_Left) root.store.step(event.key === Qt.Key_Right ? 1 : -1);
                else if (event.key === Qt.Key_PageDown || event.key === Qt.Key_Space) reader.scroll(reader.height * 0.9);
                else if (event.key === Qt.Key_PageUp) reader.scroll(-reader.height * 0.9);
                else return;
                event.accepted = true;
            }
            Text {
                id: rendered
                objectName: "rendered"
                width: reader.width - 8
                textFormat: Text.MarkdownText
                wrapMode: Notes.solid(rendered.text) ? Text.WordWrap : Text.Wrap
                text: reader.visible && root.note ? Notes.readable(root.note.text) : ""
                color: Theme.bright
                linkColor: Theme.accent
                font.family: Look.font(root.cfg.stripStyle, Theme.font)
                font.pixelSize: root.fs
                onLinkActivated: link => { if (/^(https?|mailto):/i.test(link)) Qt.openUrlExternally(link); }
                HoverHandler { cursorShape: rendered.hoveredLink ? Qt.PointingHandCursor : Qt.ArrowCursor }
            }
        }

        // ── all notes ──
        ListView {
            id: listView
            objectName: "notes"
            anchors.fill: parent
            visible: root.page === "list"
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.store.entries
            readonly property var current: root.store.entries[listView.currentIndex]
            Keys.onPressed: event => {
                const ctrl = event.modifiers === Qt.ControlModifier;
                if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J)) listView.incrementCurrentIndex();
                else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K)) listView.decrementCurrentIndex();
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.openEntry(listView.current);
                else if (event.key === Qt.Key_Delete) root.bin(event);
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_Left) categories.step(event.key === Qt.Key_Right ? 1 : -1);
                else return;
                event.accepted = true;
            }
            PlainLabel {
                anchors.centerIn: parent
                visible: root.store.entries.length === 0
                cfg: root.cfg
                text: "No notes yet"
                color: Theme.faint
            }
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool selected: row.index === listView.currentIndex
                readonly property bool editing: root.naming === root.keyOf(row.modelData) && root.page === "list"
                onEditingChanged: if (row.editing) title.start(row.modelData.title)
                width: listView.width
                height: root.rowH
                HoverHandler { id: hover }
                RowPlate { id: under; cfg: root.cfg; editing: row.editing; listed: true; last: row.index === listView.count - 1; hovered: hover.hovered; selected: row.selected }
                PlainLabel {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: where.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !row.editing
                    cfg: root.cfg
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
                    cfg: root.cfg
                    onDone: text => root.named(row.modelData, text)
                    onCancelled: if (row.editing) root.stopNaming()
                }
                PlainLabel {
                    id: where
                    anchors.right: bin.visible ? bin.left : parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, row.width * 0.5)
                    elide: Text.ElideLeft
                    cfg: root.cfg
                    fs: root.fs - 2
                    text: row.modelData.uid ? "unsaved"
                        : root.store.category === "" && row.modelData.category ? row.modelData.category
                        : !root.store.inside(row.modelData.path) ? root.store.short(Notes.dirOf(row.modelData.path))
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
                        if (mouse.button === Qt.LeftButton) { root.openEntry(row.modelData); return; }
                        listView.currentIndex = row.index;
                        root.askNote(row.modelData, row, mouse.x, mouse.y);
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
                    fs: root.fs - 2
                    text: "delete"
                    onClicked: root.store.removeEntry(row.modelData)
                }
            }
        }

        NotePath {
            id: pathBox
            objectName: "path-box"
            anchors.fill: parent
            visible: root.page === "path"
            store: root.store
            cfg: root.cfg
            onDone: root.show("note")
            onKey: event => root.handleKey(event)
        }
    }

    // ── what just happened, or where the note is ──
    Item {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: root.fs * 1.6
        readonly property bool writing: root.page === "note" && !root.reading
        Timer { id: fade; interval: 6000; onTriggered: root.store.say("") }
        Connections {
            target: root.store
            function onMessageChanged() { if (root.store.message) fade.restart(); }
        }
        component Hint: PlainLabel { anchors.verticalCenter: parent.verticalCenter; cfg: root.cfg; fs: root.fs - 2; color: Theme.faint }
        component Press: Hint {
            id: press
            property bool on: false
            signal clicked()
            color: press.on || area.containsMouse ? Theme.accent : Theme.dim
            MouseArea { id: area; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: press.clicked() }
        }
        Hint {
            id: mode
            objectName: "mode"
            anchors.left: parent.left
            visible: footer.writing && root.cfg.vim && root.vim !== null
            width: visible ? implicitWidth : 0
            text: !root.vim ? "" : root.vim.mode === "command" ? ":" + root.vim.line + "\u2581"
                : ({ insert: "INSERT", normal: "NORMAL", visual: "VISUAL", lines: "VISUAL LINE" })[root.vim.mode] + (root.vim.pending ? "  " + root.vim.pending : "")
            color: Theme.accent
        }
        Hint {
            objectName: "footer"
            anchors.left: mode.right
            anchors.leftMargin: mode.visible ? 8 : 0
            anchors.right: actions.left
            anchors.rightMargin: 8
            readonly property string where: !root.note ? "" : root.note.path ? root.store.short(root.note.path)
                : root.note.unsaved ? "Not saved yet" : "Ctrl+I lists your notes, F1 for keys"
            text: sure.waiting !== "" ? "Press again to delete it" : root.store.message || (root.page === "path" ? "Tab completes, Enter " + (pathBox.placing ? "saves" : "opens")
                : root.page === "list" ? "Enter opens, F2 renames, Ctrl+D deletes, Ctrl+M more" : where)
            elide: root.store.message ? Text.ElideRight : Text.ElideMiddle
            color: sure.waiting !== "" ? Theme.danger : root.store.message ? Theme.bright : Theme.faint
        }
        Row {
            id: actions
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            Press {
                visible: footer.writing && root.note !== null && root.note.unsaved && root.note.path !== "" && !root.note.lost
                text: "Revert"
                onClicked: root.store.revert()
            }
            Press { objectName: "vim"; visible: footer.writing; text: "Vim"; on: root.cfg.vim; onClicked: root.toggleVim() }
        }
    }

    PickMenu { id: menu; cfg: root.cfg; onClosed: root.refocus() }
}
