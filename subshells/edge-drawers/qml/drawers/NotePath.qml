pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "notes.js" as Notes

// Asks for a path: of a note to open, or, `placing`, of where to keep this one.
// It lists what fits as you type, and Tab completes it. `key` gets the keys it
// has no use for.
Column {
    id: box

    required property var store          // NoteStore
    required property var cfg
    property bool placing: false
    signal done()
    signal key(var event)

    readonly property real fs: box.cfg.fontSize
    readonly property string typed: Notes.expand(field.text.trim(), box.store.home)
    property var matches: []
    spacing: 8

    function start(placing) {
        const n = box.store.note;
        box.placing = placing;
        box.store.confirmed = "";
        box.fill(placing && n && n.path ? n.path : box.store.dirOf(box.store.category) + "/");
    }
    function take() { field.take(); }
    function fill(path) { field.text = box.store.short(path); box.suggest(); }
    function suggest() {
        const typed = box.typed;
        if (!typed.startsWith("/")) { box.matches = []; return; }
        const dir = typed.slice(0, typed.lastIndexOf("/") + 1), start = Notes.nameOf(typed).toLowerCase();
        box.store.files.list(dir, found => {
            if (box.typed !== typed) return;      // typed on meanwhile
            box.matches = found.filter(f => (f.isDir || Notes.isNote(f.name)) && f.name.toLowerCase().startsWith(start)
                    && (start.startsWith(".") || !f.name.startsWith(".")))
                .sort((a, b) => b.isDir - a.isDir || a.name.localeCompare(b.name));
        });
    }
    function pick(match) { box.fill(match.path + (match.isDir ? "/" : "")); box.take(); }
    // as far as every match agrees, or the first one when that adds nothing
    function complete() {
        if (box.matches.length === 0) return;
        let shared = box.matches[0].path;
        for (const m of box.matches) while (!m.path.toLowerCase().startsWith(shared.toLowerCase())) shared = shared.slice(0, -1);
        if (box.matches.length > 1 && shared.length > box.typed.length) box.fill(shared);
        else box.pick(box.matches[0]);
    }
    function accept() {
        const path = box.typed;
        if (box.placing) { if (box.store.saveTo(field.text)) box.done(); return; }
        if (!Notes.isNote(path)) { box.store.say("Notes are .md or .txt files"); return; }
        // asked for here: the matches may not be up to date yet
        box.store.files.list(Notes.dirOf(path), found => {
            const f = found.find(f => f.path === path);
            if (box.visible && box.store.sure(path, f ? f.size : 0) && box.store.open(path)) box.done();
        });
    }

    PlainLabel { cfg: box.cfg; fs: box.fs - 1; text: box.placing ? "Save this note in" : "Open a note"; color: Theme.dim }
    Field {
        id: field
        objectName: "path"
        width: parent.width
        cfg: box.cfg
        onEdited: box.suggest()
        onAccepted: box.accept()
        onKey: event => {
            if (event.key === Qt.Key_Tab && event.modifiers === Qt.NoModifier) { box.complete(); event.accepted = true; }
            else box.key(event);
        }
    }
    ListView {
        width: parent.width
        height: parent.height - y
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: box.matches
        delegate: Item {
            id: match
            required property var modelData
            width: ListView.view.width
            height: Math.round(box.fs * 2.5)
            RowPlate { cfg: box.cfg; hovered: area.containsMouse }
            PlainLabel {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 8
                anchors.verticalCenter: parent.verticalCenter
                cfg: box.cfg
                text: match.modelData.name + (match.modelData.isDir ? "/" : "")
                color: match.modelData.isDir ? Theme.dim : Theme.bright
            }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: box.pick(match.modelData) }
        }
    }
}
