pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "kit"
import "list.js" as List
import "look.js" as Look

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
    readonly property bool busy: field.text.length > 0 || editingCount > 0 || categories.busy || menu.visible
    property int editingCount: 0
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
    property string selectedId: ""
    readonly property int selectedIndex: root.ordered.findIndex(t => t.id === root.selectedId)
    onLiveChanged: if (!root.live) { root.selectedId = ""; root.undoHint = false; }
    function select(index) {
        root.selectedId = index >= 0 && index < root.ordered.length ? root.ordered[index].id : "";
        if (root.selectedIndex >= 0) listView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
    }
    function move(delta) { root.select(List.step(root.selectedIndex, delta, root.ordered.length)); }
    // acts on the selected task, then selects whatever now sits in its row
    function act(change) {
        const at = root.selectedIndex;
        if (at < 0 || !change(root.selectedId)) return false;
        root.select(Math.min(at, root.ordered.length - 1));
        return true;
    }
    property bool undoHint: false
    function removed(ok) { if (ok) { root.undoHint = true; undoHintTimer.restart(); } }
    Timer { id: undoHintTimer; interval: 5000; onTriggered: root.undoHint = false }
    function editSelected() {
        const row = root.selectedIndex >= 0 ? listView.itemAtIndex(root.selectedIndex) : null;
        if (row) row.startEdit();
    }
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
    Twice { id: sure }
    function handleKey(event) {
        sure.seen(event);
        const ctrl = (event.modifiers & Qt.ControlModifier) && !(event.modifiers & (Qt.AltModifier | Qt.ShiftModifier));
        if (categories.handleKey(event)) { event.accepted = true; return; }
        if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J)) root.move(1);
        else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K)) root.move(-1);
        else if (ctrl && event.key === Qt.Key_N) { root.select(-1); root.focusInput(); }    // Enter adds again
        else if (ctrl && event.key === Qt.Key_E) root.editSelected();
        else if (ctrl && event.key === Qt.Key_M) {
            const row = root.selectedIndex >= 0 ? listView.itemAtIndex(root.selectedIndex) : null;
            if (row) root.askCategory(row.modelData, row, 30, row.height);
        }
        else if (ctrl && event.key === Qt.Key_D) {
            if (root.selectedIndex >= 0 && sure.press(root.selectedId, event)) root.removed(root.act(id => root.todos.remove(id)));
        }
        else if (ctrl && (event.key === Qt.Key_L || event.key === Qt.Key_H)) categories.step(event.key === Qt.Key_L ? 1 : -1);
        else if (field.text.length === 0 && event.modifiers === Qt.NoModifier && (event.key === Qt.Key_Right || event.key === Qt.Key_Left)) categories.step(event.key === Qt.Key_Right ? 1 : -1);
        else if (ctrl && event.key === Qt.Key_Z && field.text.length === 0) { if (root.todos.undo()) root.undoHint = false; }
        else if (event.key === Qt.Key_Escape && field.text.length > 0) field.text = "";
        else return;
        event.accepted = true;
    }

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
                cfg: root.cfg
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
            cfg: root.cfg
            store: root.todos
            kind: "tasks"
            extra: root.todos && root.todos.doneCount > 0 ? [{ name: "Clear done (" + root.todos.doneCount + ")", run: root.askClear }] : []
            onFinished: root.focusInput()
            onAsked: (rows, tab) => root.askTab(rows, tab)
            onEmptied: ok => root.removed(ok)
        }

        Notice {
            id: notice
            cfg: root.cfg
            text: root.todos ? root.todos.notice : ""
            onDismissed: root.todos.dismissNotice()
        }

        Field {
            id: field
            width: parent.width
            cfg: root.cfg
            icon: "add"
            placeholder: "Add a task and press Enter"
            onAccepted: {
                if (field.text.trim().length > 0) { if (root.todos.add(field.text)) field.text = ""; }
                else root.act(id => root.todos.toggle(id));
            }
            onKey: event => root.handleKey(event)
        }

        Card {
            cfg: root.cfg
            width: parent.width
            height: root.cfg.height > 0 ? Math.max(root.rowH, root.height - root.around - root.noticeH)
                : Math.max(1, Math.min(root.ordered.length, root.cfg.maxRows)) * root.rowH
            ListView {
                id: listView
                anchors.fill: parent
                clip: true
                model: root.ordered
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: listView.contentHeight > listView.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
    
                PlainLabel {
                    cfg: root.cfg
                    anchors.centerIn: parent
                    visible: root.ordered.length === 0
                    text: (root.todos ? root.todos.shown : []).length === 0 ? "Nothing to do" : "All done"
                    color: Theme.faint
                }
    
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool selected: row.modelData.id === root.selectedId
                    property bool editing: false
                    function startEdit() {
                        row.editing = true;
                        edit.start(row.modelData.text);
                    }
                    onEditingChanged: root.editingCount += editing ? 1 : -1
                    Component.onDestruction: if (editing) root.editingCount -= 1
                    width: listView.width
                    height: root.rowH
    
                    objectName: "task-" + row.modelData.id
                    HoverHandler { id: hover }
                    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: mouse => root.askCategory(row.modelData, row, mouse.x, mouse.y) }
    
                    RowPlate { id: back; cfg: root.cfg; editing: row.editing; listed: true; last: row.index === listView.count - 1; hovered: hover.hovered; selected: row.selected }
    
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
                        cfg: root.cfg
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
                        cfg: root.cfg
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
                            onDoubleClicked: row.startEdit()
                        }
                    }
    
                    NameEdit {
                        id: edit
                        cfg: root.cfg
                        visible: row.editing
                        anchors.left: check.right
                        anchors.leftMargin: 4
                        anchors.right: del.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        onDone: next => {
                            // renaming rebuilds the rows, this one included: do it last
                            const id = row.modelData.id, clearing = next.trim().length === 0;
                            row.editing = false;
                            root.focusInput();
                            const ok = root.todos.rename(id, next);
                            if (clearing) root.removed(ok);
                        }
                        onCancelled: {
                            if (!row.editing) return;
                            row.editing = false;
                            root.focusInput();
                        }
                    }
    
                    Text {
                        id: del
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: hover.hovered ? 1 : 0
                        text: "close"
                        color: delMa.containsMouse ? back.on(Theme.accent) : back.softOn(Theme.dim)
                        font.family: Theme.icons
                        font.pixelSize: root.fs + 3
                        MouseArea {
                            id: delMa
                            anchors.fill: parent
                            anchors.margins: -4
                            enabled: hover.hovered
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.removed(root.todos.remove(row.modelData.id))
                        }
                    }
                }
            }
        }

        Item {
            id: footer
            width: parent.width
            height: root.fs * 1.6
            property bool armed: false
            Timer { id: disarm; interval: 2500; onTriggered: footer.armed = false }
            PlainLabel {
                objectName: "hint"
                cfg: root.cfg
                anchors.left: parent.left
                anchors.right: clearLabel.visible ? clearLabel.left : parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: sure.waiting !== "" ? "Press again to delete it" : root.undoHint ? "Ctrl+Z to undo"
                    : root.selectedIndex >= 0 ? "Enter tick, Ctrl+E edit, Ctrl+D delete, Ctrl+M more"
                    : "Up and Down to select, F1 for keys"
                color: sure.waiting !== "" ? Theme.danger : Theme.faint
                fs: root.fs - 2
            }
            PlainLabel {
                id: clearLabel
                cfg: root.cfg
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: (root.todos ? root.todos.doneCount : 0) > 0
                text: footer.armed ? "Again to clear" : "Clear done (" + (root.todos ? root.todos.doneCount : 0) + ")"
                color: footer.armed ? Theme.danger : clearMa.containsMouse ? Theme.accent : Theme.dim
                fs: root.fs - 2
                MouseArea {
                    id: clearMa
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.clearDone()
                }
            }
        }
    }

    PickMenu { id: menu; cfg: root.cfg; onClosed: root.focusInput() }
}
