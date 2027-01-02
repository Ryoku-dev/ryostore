import QtQuick

// The calendar drawer's content.
DrawerBody {
    id: body

    required property var events    // EventStore
    required property date now

    view: CalendarView {
        anchors.fill: parent
        ctl: body.ctl
        events: body.events
        now: body.now
        live: body.live
    }
    settings: [
        { heading: "Calendar" },
        { type: "choice", key: "weekStart", label: "Week starts on", options: [["auto", "Auto"], ["monday", "Monday"], ["sunday", "Sunday"]] },
        { type: "choice", key: "stripShows", label: "On the strip", options: [["time", "Date and time"], ["name", "Text"]] },
        { type: "choice", key: "timeFormat", label: "Clock on the strip", hidden: body.ctl.cfg.stripShows !== "time", options: [["HH:mm", "14:05"], ["h:mm ap", "2:05 pm"]] },
        { type: "choice", key: "stripLines", label: "On a side edge", hidden: body.ctl.cfg.stripShows !== "time", options: [["one", "One line"], ["stacked", "Stacked"]] },
        { type: "step", key: "maxRows", label: "Visible events", from: 2, to: 12, step: 1, hidden: body.ctl.cfg.height > 0 }
    ]
    help: [
        ["Days", [
            ["Ctrl+L / Ctrl+H", "the next day, or the one before; the arrows too, while the field is empty"],
            ["Ctrl+Shift+L / Ctrl+Shift+H, Page Down / Up, wheel", "the next month, or the one before"],
            ["Ctrl+Shift+M, right click", "the day's menu"],
            ["Ctrl+Shift+D twice", "delete all events of the day"],
            ["Home", "go to today"]
        ]],
        ["Events", [
            ["Enter", "add what you typed to the chosen day; start with a time for one, as in 14:00 dentist"],
            ["Ctrl+N", "type a new one"],
            ["Ctrl+K / Ctrl+J", "select an event"],
            ["Ctrl+E, double click", "change the selected event"],
            ["Ctrl+M, right click", "its menu"],
            ["Ctrl+D twice", "delete the selected event"],
            ["Ctrl+Z", "undo the last delete"]
        ]]
    ]
}
