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
    help: [
        ["Apps", [
            ["Up / Down, Ctrl+K / Ctrl+J", "select an app"],
            ["Letters", "select an app by its name"],
            ["Enter, click", "open it"],
            ["Right, Ctrl+L, Ctrl+M, right click", "show its menu"],
            ["Shift+Enter, middle click", "its second action, if it has one"],
            ["Page Up / Down, wheel over the icon", "scroll on it, such as for a volume"],
            ["Ctrl+D twice", "hide it; once brings it back"],
            ["Ctrl+I", "list the hidden ones too"]
        ]],
        ["Menus", [
            ["Enter", "choose"],
            ["Right / Left, Ctrl+L / Ctrl+H", "into a submenu, and back"]
        ]]
    ]
}
