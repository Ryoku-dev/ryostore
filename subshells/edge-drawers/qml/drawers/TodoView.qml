pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "list.js" as List
import "keys.js" as Keymap

// The task list: header (settings, pin, close), the categories once there are
// any (CategoryRow.qml), the add field, the tasks and a
// footer. The field keeps the keyboard: Enter adds what is typed, or ticks the
// selected task when the field is empty. Up/Down or Ctrl+K/J select, Ctrl+E
// edits, Ctrl+D deletes, Ctrl+Z undoes a delete or clear. Escape clears the
// field, then closes the drawer.
Item {
    id: root

    required property var ctl
    required property var todos
    property bool live: false

    readonly property var cfg: root.ctl.cfg
    readonly property real fs: root.cfg.fontSize
    readonly property real rowH: Math.round(root.fs * 2.5)
    readonly property bool busy: field.text.length > 0 || root.editingId !== "" || categories.busy || menu.visible
    property int tick: 0

    function focusInput() { field.take(); }
    // the menu that puts a task in a category, at a point of `item`
    function askCategory(task, item, x, y) {
        const p = item.mapToItem(root, x, y);
        menu.open([{ name: "Edit", run: () => { root.selectedId = task.id; root.editSelected(); } }]
            .concat(categories.menuRows(task.category || "", name => root.todos.place(task.id, name)))
            .concat([{ name: "Delete", run: () => root.removed(root.todos.remove(task.id)) }]), p.x, p.y);
    }

    // a question of the tabs, just under the one it is about
    function askTab(rows, tab) { const at = tab.visible ? tab : field, p = at.mapToItem(root, 0, at.height + 4); menu.open(rows, p.x, p.y); }

    // ── selection ──
    // by id, so it stays on its task when the list changes elsewhere
    property alias selectedId: listView.chosen
    readonly property alias selectedIndex: listView.at
    onLiveChanged: if (!root.live) { root.selectedId = ""; hint.undo = false; }
    function select(index) { listView.choose(index); }
    function move(delta) { root.select(List.step(root.selectedIndex, delta, root.ordered.length)); }
    // acts on the selected task, then selects whatever now sits in its row
    function act(change) {
        const at = root.selectedIndex;
        if (at < 0 || !change(root.selectedId)) return false;
        root.select(Math.min(at, root.ordered.length - 1));
        return true;
    }
    function removed(ok) { if (ok) hint.removed(); }
    // ── changing one ──
    property string editingId: ""
    readonly property int editingAt: root.editingId === "" ? -1 : root.ordered.findIndex(t => t.id === root.editingId)
    onEditingAtChanged: if (root.editingAt < 0) root.stopEdit()
    function startEdit(task) { root.editingId = task.id; edit.start(task.text); }
    function stopEdit() { if (root.editingId !== "") { root.editingId = ""; root.focusInput(); } }
    function editSelected() { const row = listView.row(); if (row) root.startEdit(row.modelData); }
    // clears done tasks; with confirmClear on, the first call only asks
    function clearDone() {
        if ((root.todos ? root.todos.doneCount : 0) === 0) return;
        if (root.cfg.confirmClear && !footer.armed) { footer.armed = true; disarm.restart(); return; }
        footer.armed = false;
        root.removed(root.todos.clearDone());
    }
    // the same from the menu, where asking is another menu
    function askClear() {
        const clear = () => root.removed(root.todos.clearDone());
        if (!root.cfg.confirmClear) { clear(); return; }
        root.askTab([{ heading: "Clear the done tasks?" }, { name: "Keep them", run: () => {} }, { name: "Clear them", run: clear }], field);
    }
    readonly property var keys: [
        ["Tasks", [
            { keys: "Up / Down, Ctrl+K / Ctrl+J", does: "select a task", run: at => root.move(at ? 1 : -1) },
            { also: "Enter", does: "add what you typed, or tick the selected task" },
            { keys: "Ctrl+N", does: "type a new one, in the category shown", run: () => { root.select(-1); root.focusInput(); } },
            { keys: "Ctrl+E", does: "edit the selected task", run: () => root.editSelected() },
            { keys: "Ctrl+M", also: "right click", does: "its menu: move it to a category, and more", run: () => {
                const row = listView.row();
                if (row) root.askCategory(row.modelData, row, 30, row.height);
            } },
            { keys: "Ctrl+D", does: "delete the selected task", twice: () => root.selectedIndex >= 0 ? root.selectedId : "", run: () => root.removed(root.act(id => root.todos.remove(id))) },
            { keys: "Ctrl+Z", does: "undo the last delete or clear", when: () => field.text.length === 0, run: () => { if (root.todos.undo()) hint.undo = false; } },
            { keys: "Escape", does: "clear what you typed", when: () => field.text.length > 0, run: () => field.text = "" },
            { keys: "Ctrl+L / Ctrl+H", does: "the next category, or the one before", run: at => categories.step(at ? -1 : 1) },
            { keys: "Right / Left", does: "the same, while the field is empty", when: () => field.text.length === 0, run: at => categories.step(at ? -1 : 1) }
        ]],
        categories.keys
    ]

    readonly property var ordered: {
        let list = (root.todos ? root.todos.shown : []).slice();
        if (root.cfg.hideDone) list = list.filter(t => !t.done);
        const byNew = (a, b) => (b.created || 0) - (a.created || 0);
        const byOld = (a, b) => (a.created || 0) - (b.created || 0);
        if (root.cfg.sort === "newest") list.sort(byNew);
        else if (root.cfg.sort === "oldest") list.sort(byOld);
        else list = list.filter(t => !t.done).concat(list.filter(t => t.done));
        return list;
    }

    function fmtDate(ms) {
        if (!ms) return "";
        const d = new Date(ms);
        if (root.cfg.dateFormat === "relative") {
            const s = (Date.now() - ms) / 1000;
            if (s < 60) return "now";
            if (s < 3600) return Math.floor(s / 60) + "m";
            if (s < 86400) return Math.floor(s / 3600) + "h";
            if (s < 7 * 86400) return Math.floor(s / 86400) + "d";
            return Qt.formatDate(d, "d MMM");
        }
        return Qt.formatDate(d, root.cfg.dateFormat);
    }
    Timer { interval: 60000; repeat: true; running: root.live && root.cfg.showDates; onTriggered: root.tick++ }

    implicitHeight: root.around + root.noticeH + Math.max(1, Math.min(root.ordered.length, root.cfg.maxRows)) * root.rowH
    readonly property real noticeH: notice.visible ? notice.height + 8 : 0
    readonly property real restHeight: root.implicitHeight
    // all but the notice and the tasks
    readonly property real around: header.height + 8 + (categories.shown ? categories.height + 8 : 0) + field.height + 8 + 6 + footer.height
    readonly property real maxHeight: root.around + root.cfg.maxRows * root.rowH
    readonly property real minHeight: root.around + 2 * root.rowH

    Column {
        anchors.fill: parent
        spacing: 8

        DrawerHeader {
            id: header
            ctl: root.ctl
            title: "Todo"
            icon: "checklist"
            PlainLabel {
                anchors.verticalCenter: parent.verticalCenter
                text: (root.todos ? root.todos.openCount : 0) + " open"
                figure: true
                color: Theme.dim
                fs: root.fs - 1
            }
            IconButton { objectName: "first-category"; fs: root.fs; text: "new_label"; visible: !categories.shown; onClicked: categories.add() }
        }

        CategoryRow {
            id: categories
            fs: root.fs
            store: root.todos
            kind: "tasks"
            extra: root.todos && root.todos.doneCount > 0 ? [{ name: "Clear done (" + root.todos.doneCount + ")", run: root.askClear }] : []
            onFinished: root.focusInput()
            onAsked: (rows, tab) => root.askTab(rows, tab)
            onEmptied: ok => root.removed(ok)
        }

        Notice {
            id: notice
            fs: root.fs
            text: root.todos ? root.todos.notice : ""
            onDismissed: root.todos.dismissNotice()
        }

        Field {
            id: field
            width: parent.width
            fs: root.fs
            icon: "add"
            placeholder: "Add a task and press Enter"
            onAccepted: {
                if (field.text.trim().length > 0) { if (root.todos.add(field.text)) field.text = ""; }
                else root.act(id => root.todos.toggle(id));
            }
            onKey: event => Keymap.handle(event, root.keys, hint.sure)
        }

        Card {
            width: parent.width
            height: root.cfg.height > 0 ? Math.max(root.rowH, root.height - root.around - root.noticeH)
                : Math.max(1, Math.min(root.ordered.length, root.cfg.maxRows)) * root.rowH
            ItemList {
                id: listView
                fs: root.fs
                anchors.fill: parent
                model: root.ordered
                empty: (root.todos ? root.todos.shown : []).length === 0 ? "Nothing to do" : "All done"
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool selected: row.modelData.id === root.selectedId
                    readonly property bool editing: row.modelData.id === root.editingId
                    width: listView.width
                    height: root.rowH

                    objectName: "task-" + row.modelData.id
                    HoverHandler { id: hover }
                    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: mouse => root.askCategory(row.modelData, row, mouse.x, mouse.y) }

                    RowPlate { id: back; editing: row.editing; listed: true; last: row.index === listView.count - 1; hovered: hover.hovered; selected: row.selected }

                    Text {
                        id: check
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: Theme.trim.ticks[row.modelData.done ? 1 : 0]
                        color: back.on(row.modelData.done ? Theme.accent : Theme.dim)
                        font.family: Theme.icons
                        font.pixelSize: root.fs + 5
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.todos.toggle(row.modelData.id)
                        }
                    }

                    PlainLabel {
                        id: when
                        objectName: "age"
                        anchors.right: del.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !row.editing && text.length > 0
                        // under all, also where it belongs
                        text: [root.todos.category === "" ? row.modelData.category : "", root.cfg.showDates ? (void root.tick, root.fmtDate(row.modelData.created)) : ""].filter(s => s).join("  ")
                        color: back.softOn(Theme.faint)
                        figure: true
                        fs: root.fs - 2
                    }

                    PlainLabel {
                        id: label
                        fs: root.fs
                        visible: !row.editing
                        anchors.left: check.right
                        anchors.leftMargin: 8
                        anchors.right: when.visible ? when.left : del.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.text
                        color: row.modelData.done ? back.softOn(Theme.faint) : back.on(Theme.bright)
                        font.strikeout: row.modelData.done
                        MouseArea {
                            anchors.fill: parent
                            onDoubleClicked: root.startEdit(row.modelData)
                        }
                    }

                    IconButton {
                        id: del
                        dark: back.lit
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: hover.hovered ? 1 : 0
                        fs: root.fs - 2
                        text: "close"
                        onClicked: root.removed(root.todos.remove(row.modelData.id))
                    }
                }
            }
            // over its row, not in the list: that makes its rows anew whenever it changes, and
            // what is being typed would go with them
            Item {
                anchors.fill: listView
                clip: true
                NameEdit {
                    id: edit
                    fs: root.fs
                    visible: root.editingAt >= 0
                    x: 6 + root.fs + 5 + 4
                    y: listView.originY - listView.contentY + Math.max(0, root.editingAt) * root.rowH + Math.round((root.rowH - height) / 2)
                    width: parent.width - x - (root.fs + 3) - 12
                    onDone: next => {
                        const id = root.editingId;
                        root.stopEdit();
                        const ok = root.todos.rename(id, next);
                        if (next.trim() === "") root.removed(ok);
                    }
                    onCancelled: root.stopEdit()
                }
            }
        }

        Item {
            id: footer
            width: parent.width
            height: root.fs * 1.6
            property bool armed: false
            Timer { id: disarm; interval: 2500; onTriggered: footer.armed = false }
            Hint {
                id: hint
                anchors.left: parent.left
                anchors.right: clearLabel.visible ? clearLabel.left : parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                fs: root.fs - 2
                usual: root.selectedIndex >= 0 ? "Enter tick, Ctrl+E edit, Ctrl+D delete, Ctrl+M more"
                    : "Up and Down to select, F1 for keys"
            }
            Press {
                id: clearLabel
                readonly property int done: root.todos ? root.todos.doneCount : 0
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: clearLabel.done > 0
                fs: root.fs - 2
                text: footer.armed ? "Again to clear" : "Clear done (" + clearLabel.done + ")"
                color: footer.armed ? Theme.danger : clearLabel.hovered ? Theme.accent : Theme.dim
                onClicked: root.clearDone()
            }
        }
    }

    PickMenu { id: menu; fs: root.fs; onClosed: root.focusInput() }
}
