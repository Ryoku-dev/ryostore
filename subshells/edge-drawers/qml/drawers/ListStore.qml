import QtQuick
import "list.js" as List

// A list kept in one JSON file (JsonFile.qml), with what was deleted from it.
Item {
    id: list

    property bool on: true
    property alias dir: store.dir
    property alias own: store.own
    property alias name: store.name
    property alias what: store.what
    readonly property alias file: store
    required property var clean          // one item as read to one that can be used, or null

    property var items: []
    property string notice: ""           // a problem to show above the list
    function dismissNotice() { list.notice = ""; }

    JsonFile {
        id: store
        on: list.on
        value: list.items
        read: text => {
            const r = List.parse(text, list.clean);
            // keep what is already in memory if the file gives us nothing
            if (!r.unreadable) list.items = r.items;
            return r;
        }
        onProblem: text => list.notice = text
    }

    // every edit returns whether it was saved, so a view can keep unsaved text
    function commit(next) {
        if (!store.save(next)) return false;
        list.items = next;
        return true;
    }
    property var undoable: []            // what was deleted, the last one last
    function take(drop) {
        const r = List.take(list.items, drop);
        if (r.taken.length === 0 || !list.commit(r.kept)) return false;
        list.undoable = list.undoable.concat([r.taken]).slice(-20);
        return true;
    }
    // brings back the last ones deleted, each as `fix` makes it, and returns them
    function putBack(fix) {
        const stack = list.undoable;
        if (stack.length === 0) return null;
        const back = stack[stack.length - 1].map(e => Object.assign({}, e, { item: fix(e.item) }));
        if (!list.commit(List.putBack(list.items, back))) return null;
        list.undoable = stack.slice(0, -1);
        return back.map(e => e.item);
    }
}
