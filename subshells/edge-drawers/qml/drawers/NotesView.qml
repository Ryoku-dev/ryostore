pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "notes.js" as Notes
import "keys.js" as Keymap

// The notes drawer's page: the categories once there are any (CategoryRow.qml),
// the open notes of the one shown as tabs, and below them the note, the list of all
// notes, or the box that asks for a path (NotePath.qml). NoteStore holds the
// notes and decides what is saved when.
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
            .concat([{ name: "Delete", run: () => root.store.trash.removeEntry(e) }]), at.x, at.y);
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
    readonly property var bin: ({
        twice: () => { const e = root.chosen().e; return e ? root.keyOf(e) : ""; },
        run: () => root.store.trash.removeEntry(root.chosen().e)
    })
    function onPage(...pages) { return () => pages.indexOf(root.page) >= 0; }
    readonly property var keys: [
        ["Notes", [
            { keys: "Ctrl+S", does: "save; a dot on the tab means unsaved", run: () => root.store.save() },
            { keys: "Ctrl+Shift+S", does: "save in another place; the note moves there", run: () => root.askPath(true) },
            { keys: "Ctrl+N", does: "new note, in the category shown", run: () => root.create() },
            { keys: "F2", also: "double click its tab", does: "name it; until then it goes by its first line", when: root.onPage("note", "list"), run: () => root.rename(root.chosen().e) },
            { keys: "Ctrl+M", also: "right click", does: "its menu: move it to a category, and more", when: root.onPage("note", "list"), run: () => {
                const c = root.chosen();
                if (c.e && c.item) root.askNote(c.e, c.item, 10, c.item.height);
            } },
            { keys: "Ctrl+O", does: "open a .md or .txt file", run: () => root.askPath(false) },
            { keys: "Ctrl+I", does: "all notes, or back", run: () => root.toggleList() },
            { keys: "Ctrl+D", does: "delete this note, to the trash", when: root.onPage("note", "list"), twice: root.bin.twice, run: root.bin.run },
            { keys: "Ctrl+Z", does: "undo; right after deleting, bring it back", when: () => !!root.store.trash.deleted, run: () => root.store.trash.undoDelete() },
            { keys: "Ctrl+U", does: "read it as Markdown, or write", when: root.onPage("note", "list"), run: () => root.toggleReading() },
            { keys: "Escape", does: "back to the note, from the list or a path", when: root.onPage("list", "path"), run: () => root.show("note") }
        ]],
        ["Tabs", [
            { keys: "Ctrl+L / Ctrl+H", does: "the next open note, or the one before", when: root.onPage("note"), run: at => root.store.step(at ? -1 : 1) },
            { keys: "Ctrl+J / Ctrl+K", does: "scroll the note down, or up", when: root.onPage("note"), run: at => { const p = root.reading ? reader : root.editor; if (p) p.scroll(at ? -40 : 40); } },
            { keys: "Ctrl+W", also: "middle click", does: "close the tab; the note stays", run: () => root.store.closeTab(root.store.current) }
        ]],
        ["In the list of all notes", [
            { keys: "Up / Down, Ctrl+K / Ctrl+J", does: "select a note", when: () => listView.activeFocus, run: at => { if (at) listView.incrementCurrentIndex(); else listView.decrementCurrentIndex(); } },
            { keys: "Enter", does: "open it", when: () => listView.activeFocus, run: () => root.openEntry(listView.current) },
            { keys: "Delete", does: "delete it, as Ctrl+D does", when: () => listView.activeFocus, twice: root.bin.twice, run: root.bin.run },
            { keys: "Right / Left", does: "the next category, or the one before", when: () => listView.activeFocus, run: at => categories.step(at ? -1 : 1) },
            { keys: "Ctrl+L / Ctrl+H", does: "the same", when: root.onPage("list"), run: at => categories.step(at ? -1 : 1) }
        ]],
        ["While reading", [
            { keys: "Down / Up", does: "scroll", when: () => reader.activeFocus, run: at => reader.scroll(at ? -40 : 40) },
            { keys: "Page Down / Page Up, Space", does: "scroll by a screenful", when: () => reader.activeFocus, run: at => reader.scroll(reader.height * (at ? -0.9 : 0.9)) },
            { keys: "Right / Left", does: "the next open note, or the one before", when: () => reader.activeFocus, run: at => root.store.step(at ? -1 : 1) }
        ]],
        categories.keys,
        ["Vim keys, when on", [
            { also: "h j k l  w b e  0 ^ $  gg G", does: "move" },
            { also: "f F t T  ; ,", does: "find in the line" },
            { also: "i a I A o O", does: "type" },
            { also: "d c y, x D C, dd cc yy", does: "delete, change, copy" },
            { also: "iw aw i\" a( ...", does: "inside, around, as in ciw" },
            { also: "v V  p P  u U", does: "select, paste, undo and redo" },
            { also: ":w :q :wq", does: "save, close the tab, both" }
        ]]
    ]
    Keys.onPressed: event => Keymap.handle(event, root.keys, sure)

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
        fs: root.fs
        store: root.store
        kind: "notes"
        onFinished: root.refocus()
        onAsked: (rows, tab) => root.askTab(rows, tab)
    }

    NoteTabs {
        id: tabRow
        view: root
        anchors.top: categories.bottom
        anchors.topMargin: 6
        width: parent.width
        height: root.rowH
    }
    Rectangle { id: rule; visible: !Theme.trim.sheets; anchors.top: tabRow.bottom; anchors.topMargin: 6; width: parent.width; height: 1; color: Theme.hair }

    Card {
        id: middle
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
                onKey: event => Keymap.handle(event, root.keys, sure)
            }
        }

        // ── reading ──
        Scroller {
            id: reader
            anchors.fill: parent
            visible: root.page === "note" && root.reading
            contentHeight: rendered.implicitHeight
            Text {
                id: rendered
                objectName: "rendered"
                width: reader.width - 8
                textFormat: Text.MarkdownText
                wrapMode: Notes.solid(rendered.text) ? Text.WordWrap : Text.Wrap
                text: reader.visible && root.note ? Notes.readable(root.note.text) : ""
                color: Theme.bright
                linkColor: Theme.accent
                font.family: Theme.words
                font.pixelSize: root.fs
                onLinkActivated: link => { if (/^(https?|mailto):/i.test(link)) Qt.openUrlExternally(link); }
                HoverHandler { cursorShape: rendered.hoveredLink ? Qt.PointingHandCursor : Qt.ArrowCursor }
            }
        }

        NoteList {
            id: listView
            view: root
            anchors.fill: parent
            visible: root.page === "list"
        }

        NotePath {
            id: pathBox
            objectName: "path-box"
            anchors.fill: parent
            visible: root.page === "path"
            store: root.store
            fs: root.fs
            onDone: root.show("note")
            onKey: event => Keymap.handle(event, root.keys, sure)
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
        component Hint: PlainLabel { anchors.verticalCenter: parent.verticalCenter; fs: root.fs - 2; color: Theme.faint }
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
                fs: root.fs - 2
                visible: footer.writing && root.note !== null && root.note.unsaved && root.note.path !== "" && !root.note.lost
                text: "Revert"
                onClicked: root.store.revert()
            }
            Press { objectName: "vim"; fs: root.fs - 2; visible: footer.writing; text: "Vim"; on: root.cfg.vim; onClicked: root.toggleVim() }
        }
    }

    PickMenu { id: menu; fs: root.fs; onClosed: root.refocus() }
}
