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
}
