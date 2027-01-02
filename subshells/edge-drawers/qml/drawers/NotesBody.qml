import QtQuick
import "notes.js" as Notes

// The notes drawer's content.
DrawerBody {
    id: body

    required property var store    // NoteStore

    view: NotesView {
        anchors.fill: parent
        ctl: body.ctl
        store: body.store
        live: body.live
    }
    settings: [
        { heading: "Notes" },
        { type: "text", key: "folder", label: "Folder for new notes", placeholder: body.store.short(body.store.stateDir + "/notes"),
            check: Notes.folderProblem, note: "Notes you already have stay where they are" },
        { heading: "Vim keys" },
        { type: "toggle", key: "vim", label: "Vim keys" },
        { type: "text", key: "vimEscape", label: "Also leave insert mode with", placeholder: "two keys, such as jk", hidden: !body.ctl.cfg.vim,
            check: Notes.escapeProblem }
    ]
    help: [
        ["Notes", [
            ["Ctrl+S", "save; a dot on the tab means unsaved"],
            ["Ctrl+Shift+S", "save in another place; the note moves there"],
            ["Ctrl+N", "new note, in the category shown"],
            ["F2, double click its tab", "name it; until then it goes by its first line"],
            ["Ctrl+O", "open a .md or .txt file"],
            ["Ctrl+I", "all notes; Up / Down or Ctrl+K / Ctrl+J select"],
            ["Ctrl+D twice", "delete this note, to the trash"],
            ["Ctrl+Z", "undo; right after deleting, bring it back"],
            ["Ctrl+U", "read it as Markdown, or write"]
        ]],
        ["Tabs", [
            ["Ctrl+L / Ctrl+H", "the next open note, or the one before"],
            ["Ctrl+J / Ctrl+K", "scroll the note down, or up"],
            ["Ctrl+W, middle click", "close the tab; the note stays"]
        ]],
        body.categoryHelp,
        ["Vim keys, when on", [
            ["h j k l  w b e  0 ^ $  gg G", "move"],
            ["f F t T  ; ,", "find in the line"],
            ["i a I A o O", "type"],
            ["d c y, x D C, dd cc yy", "delete, change, copy"],
            ["iw aw i\" a( ...", "inside, around, as in ciw"],
            ["v V  p P  u U", "select, paste, undo and redo"],
            [":w :q :wq", "save, close the tab, both"]
        ]]
    ]
}
