import QtQuick

// The tray drawer's content.
DrawerBody {
    id: body

    required property var tray       // TrayItems, or null
    property bool missing: false     // this Quickshell has no tray

    view: TrayView {
        anchors.fill: parent
        ctl: body.ctl
        tray: body.tray
        missing: body.missing
        live: body.live
    }
    settings: [
        { heading: "Tray" },
        { type: "choice", key: "stripShows", label: "On the strip", options: [["icons", "Icons"], ["name", "Text"]] },
        { type: "step", key: "maxRows", label: "Visible rows", from: 3, to: 30, step: 1, hidden: body.ctl.cfg.height > 0 }
    ]
}
