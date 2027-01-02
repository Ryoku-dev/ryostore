pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "categories.js" as Categories

// The categories of a drawer as a row of tabs: all, each of them, and one to add
// another. It takes no space until there is one. `store` is what categories.js
// describes. `finished` when a name was typed or not after all, and the keyboard may
// go back.
Item {
    id: root

    required property var cfg
    required property var store
    required property string kind        // what is in them, such as "tasks"
    property var extra: []               // more for the menu of the one shown
    signal finished()
    signal emptied(bool ok)              // one was deleted with what was in it
    signal asked(var rows, Item tab)     // a question for the drawer's menu, about this tab

    readonly property real fs: root.cfg.fontSize
    readonly property var names: root.store ? root.store.categories : []
    readonly property bool shown: root.names.length > 0 || root.adding
    readonly property bool busy: root.adding || root.renaming !== ""
    property bool adding: false
    property var then: null              // once the new one is there
    property string renaming: ""
    property string problem: ""
    width: parent ? parent.width : 0
    height: root.shown ? Math.round(root.fs * 2.5) : 0
    visible: root.shown

    function add(then) {
        root.renaming = "";
        root.problem = "";
        root.then = then || null;
        root.adding = true;
        fresh.start("");
        Qt.callLater(root.reveal, fresh);
    }
    // Enter on nothing is the same as not wanting one
    function _add(text) {
        if (text.trim() === "") { root.stop(); return; }
        root.problem = root.store.addCategory(text, name => {
            const then = root.then;
            if (then) then(name); else root.store.showCategory(name);
        });
        if (root.problem === "") root.stop();
    }
    function _rename(name, text) {
        if (text.trim() === "") { root.stop(); return; }
        root.problem = root.store.renameCategory(name, text);
        if (root.problem === "") root.stop();
    }
    function stop() {
        if (!root.busy) return;
        root.adding = false;
        root.renaming = "";
        root.problem = "";
        root.finished();
    }
    // Asked in the menu, which opens under the tab: a second click in the same place
    // is beside it, and closes it. Enter at once keeps the category.
    function dropRows(name) {
        const some = root.store.holds(name);
        return [{ heading: "Delete \"" + name + "\"?" }, { heading: some ? "Its " + root.kind + " go under All, or are deleted" : "It has no " + root.kind },
            { name: "Keep it", run: () => {} }, { name: "Delete category", run: () => root.store.dropCategory(name) }]
            .concat(some ? [{ name: "Delete category and its " + root.kind, run: () => root.emptied(root.store.dropContents(name) === true) }] : []);
    }

    // the menu of a tab, under it: what a double click, a drag and its cross do
    function askAbout(tab) {
        const name = tab.name, at = root.names.indexOf(name);
        const more = { name: "New category…", run: () => root.add() };
        const to = place => () => root.store.orderCategories(Categories.moved(root.names, name, place));
        const extra = tab.here ? root.extra : [];     // never first, where Enter is
        root.asked(name === "" ? [more].concat(extra) : [{ heading: name }, { name: "Rename", run: () => root.rename(name) }]
            .concat(at > 0 ? [{ name: "Move left", run: to(at - 1) }] : [])
            .concat(at < root.names.length - 1 ? [{ name: "Move right", run: to(at + 2) }] : [])
            .concat([more]).concat(extra).concat([{ name: "Delete…", run: () => root.asked(root.dropRows(name), tab) }]), tab);
    }
    function rename(name) { root.adding = false; root.problem = ""; root.renaming = name; }

    function tabShown() { return tabs.itemAt(root.names.indexOf(root.store.category)) || all; }

    // Ctrl+Shift+N: a new one. Ctrl+Shift+M: the menu of the one shown. Ctrl+Shift+D: delete
    // it, which asks. Ctrl+Shift+H/L, Ctrl+Tab, Ctrl+PgUp/PgDn, and Ctrl+1-9 as the tabs stand, so 1 is all
    function handleKey(event) {
        const k = event.key, both = event.modifiers === (Qt.ControlModifier | Qt.ShiftModifier);
        if (both && k === Qt.Key_M) {
            if (root.names.length > 0) root.askAbout(root.tabShown());
            else if (root.extra.length > 0) root.asked(root.extra, root);
            return true;
        }
        if (both && k === Qt.Key_D) {
            const name = root.store.category;
            if (name !== "") root.asked(root.dropRows(name), root.tabShown());
            return true;
        }
        if (both && (k === Qt.Key_L || k === Qt.Key_H)) { root.step(k === Qt.Key_L ? 1 : -1); return true; }
        if (both && k === Qt.Key_N) { if (!root.adding) root.add(); return true; }
        // taken without categories too, or a note would get a tab
        if (both && (k === Qt.Key_Backtab || k === Qt.Key_Tab)) { root.step(-1); return true; }
        if (event.modifiers === Qt.ControlModifier && k === Qt.Key_Tab) { root.step(1); return true; }
        if (!root.shown || event.modifiers !== Qt.ControlModifier) return false;
        if (k === Qt.Key_PageDown || k === Qt.Key_PageUp) root.step(k === Qt.Key_PageDown ? 1 : -1);
        else if (k >= Qt.Key_1 && k <= Qt.Key_9) { if (k - Qt.Key_1 <= root.names.length) root.store.showCategory(["", ...root.names][k - Qt.Key_1]); }
        else return false;
        return true;
    }
    // the next one, or the one before, round and round
    function step(d) {
        if (!root.shown) return;
        const all = ["", ...root.names];
        root.store.showCategory(all[(all.indexOf(root.store.category) + d + all.length) % all.length]);
    }
    // the menu that puts something in a category; `run` gets the name, "" for none
    function menuRows(now, run) {
        return [{ heading: "Move to" }, { name: "No category", on: now === "", run: () => run("") }]
            .concat(root.names.map(n => ({ name: n, on: n === now, run: () => run(n) })))
            .concat([{ name: "New category…", run: () => root.add(run) }]);
    }

    function reveal(item) {
        const x = item.mapToItem(row, 0, 0).x;
        flick.contentX = Math.max(0, Math.min(x, Math.max(x + item.width - flick.width, flick.contentX)));
    }

    component Tab: Item {
        id: tab
        property string name: ""         // "" is all
        readonly property bool here: root.store !== null && root.store.category === tab.name
        readonly property bool editing: tab.name !== "" && root.renaming === tab.name
        objectName: "category-" + tab.name
        width: tab.editing ? 130 : Math.min(150, text.implicitWidth + (tab.name === "" ? 20 : 34))
        height: root.height
        onHereChanged: if (tab.here) Qt.callLater(root.reveal, tab)
        onEditingChanged: if (tab.editing) edit.start(tab.name)
        HoverHandler { id: hover }
        RowPlate { id: back; cfg: root.cfg; editing: tab.editing; selected: tab.here; hovered: hover.hovered }
        PlainLabel {
            id: text
            visible: !tab.editing
            x: 10
            width: parent.width - x - (tab.name === "" ? 8 : 22)
            anchors.verticalCenter: parent.verticalCenter
            cfg: root.cfg
            fs: root.fs - 1
            text: tab.name || "All"
            color: back.on(tab.here ? Theme.bright : Theme.dim)
        }
        MouseArea {
            id: area
            anchors.fill: parent
            enabled: !tab.editing
            preventStealing: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            property real from: 0
            property bool dragged: false
            onPressed: mouse => { area.from = mouse.x; area.dragged = false; }
            onPositionChanged: mouse => {
                if (tab.name === "" || !(mouse.buttons & Qt.LeftButton) || (!area.dragged && Math.abs(mouse.x - area.from) < 8)) return;
                area.dragged = true;
                row.aim(area.mapToItem(row, mouse.x, 0).x);
            }
            onReleased: mouse => {
                if (mouse.button === Qt.RightButton) { root.askAbout(tab); return; }
                const at = row.dropAt;
                row.dropAt = -1;
                if (area.dragged) root.store.orderCategories(Categories.moved(root.names, tab.name, at));
                else root.store.showCategory(tab.name);
            }
            onCanceled: row.dropAt = -1
            onDoubleClicked: mouse => { if (tab.name !== "" && mouse.button === Qt.LeftButton) root.rename(tab.name); }
        }
        NameEdit {
            id: edit
            objectName: "rename-" + tab.name
            visible: tab.editing
            x: 10
            width: parent.width - 16
            anchors.verticalCenter: parent.verticalCenter
            cfg: root.cfg
            fs: root.fs - 1
            maximumLength: Categories.MAX
            onDone: text => root._rename(tab.name, text)
            onCancelled: if (tab.editing) root.stop()
        }
        IconButton {
            objectName: "drop-" + tab.name
            dark: back.lit
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            visible: tab.name !== "" && !tab.editing && hover.hovered
            fs: root.fs - 4
            text: "close"
            onClicked: root.asked(root.dropRows(tab.name), tab)
        }
    }

    Flickable {
        id: flick
        anchors.left: parent.left
        anchors.right: note.left
        anchors.rightMargin: note.visible ? 8 : 0
        height: parent.height
        contentWidth: row.width
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Row {
            id: row
            spacing: 4
            // where a dragged tab would go: before the one with this number
            property int dropAt: -1
            function aim(x) {
                let n = 0;
                for (let i = 0; i < tabs.count; i++) { const t = tabs.itemAt(i); if (x > t.x + t.width / 2) n = i + 1; }
                row.dropAt = n;
            }
            Tab { id: all }
            Repeater {
                id: tabs
                model: root.names
                Tab {
                    id: named
                    required property string modelData
                    required property int index
                    name: named.modelData
                    Rectangle {
                        readonly property bool last: row.dropAt === tabs.count && named.index === tabs.count - 1
                        visible: row.dropAt === named.index || last
                        x: last ? parent.width : -3
                        width: 2
                        height: parent.height
                        color: Theme.accent
                    }
                }
            }
            Item {
                visible: root.adding
                width: 130
                height: root.height
                RowPlate { cfg: root.cfg; editing: true; selected: true }
                NameEdit {
                    id: fresh
                    objectName: "new-category"
                    x: 10
                    width: parent.width - 16
                    anchors.verticalCenter: parent.verticalCenter
                    cfg: root.cfg
                    fs: root.fs - 1
                    maximumLength: Categories.MAX
                    placeholderText: "Name"
                    placeholderTextColor: Theme.faint
                    onDone: text => root._add(text)
                    onCancelled: if (root.adding) root.stop()
                }
            }
            Item {
                visible: !root.adding
                width: root.height
                height: root.height
                IconButton { objectName: "add-category"; anchors.centerIn: parent; fs: root.fs - 2; text: "add"; onClicked: root.add() }
            }
        }
    }
    PlainLabel {
        id: note
        objectName: "category-problem"
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideNone
        visible: text !== ""
        cfg: root.cfg
        fs: root.fs - 2
        text: root.problem
        color: Theme.accent
    }
}
