import QtQuick
import QtQuick.Controls
import "kit"
import "notes.js" as Notes
import "look.js" as Look

// Writing in one note. Each open note has an editor, so each keeps its own undo.
// `key` gets what the editor and vim have no use for.
Flickable {
    id: editor

    required property var store          // NoteStore
    required property string uid
    required property var cfg
    required property var vimShared      // see Vim.qml
    required property bool live          // its drawer is showing, on this monitor
    signal command(string line)          // typed after vim's :
    signal key(var event)

    readonly property alias vim: vim
    readonly property var note: editor.store.byUid(editor.uid)
    readonly property real fs: editor.cfg.fontSize
    function take() { edit.catchUp(); edit.forceActiveFocus(); }
    onLiveChanged: if (editor.live) edit.catchUp()

    contentHeight: edit.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar { policy: editor.contentHeight > editor.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
    function follow() {
        const r = edit.cursorRectangle;
        if (r.y < editor.contentY) editor.contentY = r.y;
        else if (r.y + r.height > editor.contentY + editor.height) editor.contentY = r.y + r.height - editor.height;
    }

    // the cursor stays; typing comes back to it
    function scroll(by) { editor.contentY = Math.max(0, Math.min(editor.contentHeight - editor.height, editor.contentY + by)); }

    Vim {
        id: vim
        edit: edit
        shared: editor.vimShared
        on: editor.cfg.vim
        leaveKeys: editor.cfg.vimEscape
        onCommand: line => editor.command(line)
        // which mode it starts in depends on the text
        onOnChanged: if (edit.behind) { edit.load(); vim.reset(); }
    }
    // the character under the cursor, outside insert mode
    Rectangle {
        objectName: "block"
        visible: vim.on && vim.mode !== "insert"
        readonly property rect at: (void edit.text, void edit.width, edit.positionToRectangle(vim.spot))
        readonly property rect next: (void edit.text, void edit.width, edit.positionToRectangle(Math.min(edit.length, vim.spot + 1)))
        x: at.x
        y: at.y
        width: next.y === at.y && next.x > at.x ? next.x - at.x : editor.fs * 0.55
        height: at.height
        color: edit.activeFocus ? Theme.accent : "transparent"
        border.width: 1
        border.color: Theme.accent
        opacity: 0.55
    }
    Component {
        id: noCursor
        Item {}
    }

    TextEdit {
        id: edit
        objectName: "editor"
        width: editor.width - 8
        height: Math.max(implicitHeight, editor.height)
        cursorDelegate: vim.on && vim.mode !== "insert" ? noCursor : null
        textFormat: TextEdit.PlainText
        selectByMouse: true
        color: Theme.bright
        selectionColor: Theme.accent
        selectedTextColor: Theme.cardTop
        font.family: Look.font(editor.cfg.stripStyle, Theme.font)
        font.pixelSize: editor.fs

        // Text with no breaks in it is wrapped anywhere, as the usual way of
        // wrapping would freeze on it (Notes.solid). That way is never on while
        // such text goes in.
        property bool solid: false
        wrapMode: edit.solid ? TextEdit.WordWrap : TextEdit.Wrap
        function pasteSafely() { edit.solid = true; edit.paste(); edit.solid = Notes.solid(edit.text); }

        // the store's text comes in here, and typing goes back
        readonly property string stored: editor.note ? editor.note.text : ""
        property bool loading: false
        function load() {
            edit.behind = false;
            if (edit.text === edit.stored) return;
            const at = edit.cursorPosition;
            edit.loading = true;
            const solid = Notes.solid(edit.stored);
            if (solid) edit.solid = true;
            edit.text = edit.stored;
            edit.solid = solid;
            edit.loading = false;
            edit.cursorPosition = Math.min(at, edit.length);
        }
        // Every monitor has its own editor for the note, and taking in a long
        // text is slow. So only the one that shows follows each key; the others
        // are behind until their drawer opens.
        property bool behind: false
        function catchUp() { if (edit.behind) edit.load(); }
        // not while it is being built, when how it wraps is not set yet
        property bool built: false
        onStoredChanged: {
            if (!edit.built) return;
            if (editor.live) edit.load(); else edit.behind = true;
        }
        Component.onCompleted: { edit.built = true; edit.load(); edit.cursorPosition = edit.length; vim.reset(); }
        onTextChanged: {
            if (edit.loading || !editor.note) return;
            // a change to old text would undo what was typed on another monitor
            if (edit.behind) { edit.load(); return; }
            editor.store.deleted = null;
            editor.store.edit(editor.uid, edit.text);
            edit.behind = false;     // the store has it from here
        }
        onCursorRectangleChanged: editor.follow()

        Keys.onPressed: event => {
            edit.catchUp();          // a closing drawer can still get keys
            if (vim.key(event)) event.accepted = true;
            else if (vim.on && event.matches(StandardKey.Undo) && !editor.store.deleted) { vim.undo(1); event.accepted = true; }
            else if (vim.on && event.matches(StandardKey.Redo)) { vim.redo(1); event.accepted = true; }
            else if (event.matches(StandardKey.Paste)) { edit.pasteSafely(); event.accepted = true; }
            else editor.key(event);
        }
        PlainLabel {
            visible: edit.length === 0
            cfg: editor.cfg
            text: "Write a note. Ctrl+S saves it"
            color: Theme.faint
        }
    }
}
