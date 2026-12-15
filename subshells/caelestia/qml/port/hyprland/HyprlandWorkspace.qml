import QtQml

QtObject {
    id: root

    // Upstream reads whole numbers as ordinary workspaces and anything else as special ones.
    property string address
    property string name
    property bool active
    property bool focused
    property bool urgent
    property bool hasFullscreen
    property HyprlandMonitor monitor: null
    property var lastIpcObject: ({})
    readonly property HyprlandObjects toplevels: HyprlandObjects {}

    // Ryoku's own id, the only one its actions accept.
    property string wmId

    function activate(): void {
        Hyprland.focus(wmId, lastIpcObject.type === "special");
    }
}
