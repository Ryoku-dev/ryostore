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
}
