import QtQuick
import "notes.js" as Notes

// The todo drawer's content.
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
}
