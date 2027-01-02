import QtQuick
import "notes.js" as Notes

// The todo drawer's content. The edge drawer (Drawer.qml) shows it, and so does the
// quick view, if the plugin is placed as a popout (content/Widget.qml).
DrawerBody {
    id: body

    required property var todos

    view: TodoView {
        anchors.fill: parent
        ctl: body.ctl
        todos: body.todos
        live: body.live
    }
    // saved at once, as the tasks have moved already
    function keepIn(typed, done) {
        body.todos.moveTo(typed, wrong => {
            if (wrong === "") { body.ctl.set("folder", typed); body.ctl.commit(); }
            done(wrong);
        });
    }
    settings: [
        { heading: "Tasks" },
        { type: "step", key: "maxRows", label: "Visible rows", from: 3, to: 30, step: 1, hidden: body.ctl.cfg.height > 0 },
        { type: "choice", key: "sort", label: "Order", options: [["open-first", "Open first"], ["newest", "Newest"], ["oldest", "Oldest"]] },
        { type: "toggle", key: "hideDone", label: "Hide done tasks" },
        { type: "toggle", key: "showDates", label: "Show when added" },
        { type: "choice", key: "dateFormat", label: "Date format", options: [["relative", "2h"], ["d MMM", "14 Dec"], ["dd/MM", "14/12"], ["ddd d MMM", "Mon 14 Dec"]] },
        { type: "toggle", key: "confirmClear", label: "Confirm before clearing done" },
        { heading: "Where tasks are kept" },
        { type: "text", key: "folder", label: "Folder", placeholder: Notes.shorten(body.todos.stateDir, body.todos.home),
            check: Notes.folderProblem, apply: body.keepIn,
            note: "Your tasks move there, into todos.json. If the folder has one already, that list is used. Empty: the folder shown" }
    ]
    help: [
        ["Tasks", [
            ["Up / Down, Ctrl+K / Ctrl+J", "select a task"],
            ["Enter", "add what you typed, or tick the selected task"],
            ["Ctrl+N", "type a new one, in the category shown"],
            ["Ctrl+E", "edit the selected task"],
            ["Ctrl+D twice", "delete the selected task"],
            ["Ctrl+L / Ctrl+H", "the next category, or the one before; Right / Left too, while the field is empty"],
            ["Ctrl+Shift+M", "its menu can clear the done tasks"],
            ["Ctrl+Z", "undo the last delete or clear"]
        ]],
        body.categoryHelp
    ]
}
