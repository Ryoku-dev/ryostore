import QtQuick

// The system drawer's content.
DrawerBody {
    id: body

    view: SystemView {
        anchors.fill: parent
        ctl: body.ctl
        live: body.live
    }
    settings: [
        { heading: "Rows" },
        { type: "toggle", key: "showCpu", label: "CPU" },
        { type: "toggle", key: "showGpu", label: "GPU (when there is one)" },
        { type: "toggle", key: "showMem", label: "Memory" },
        { type: "toggle", key: "showDisks", label: "Disks" },
        { type: "toggle", key: "showNet", label: "Network" },
        { type: "toggle", key: "showBattery", label: "Battery (when there is one)" },
        { type: "toggle", key: "showTop", label: "Top processes" }
    ]
    help: [
        ["Readings", [["Up / Down, Ctrl+K / Ctrl+J", "scroll, when the drawer is too short for them all"]]]
    ]
}
