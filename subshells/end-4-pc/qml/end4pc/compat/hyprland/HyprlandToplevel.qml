import QtQuick

// Declared so `toplevel.HyprlandToplevel` lookups resolve to an empty value
// instead of a reference error. It carries no attached data: Ryoku addresses a
// window by its Wm id, not by a toplevel attachment. Workspace toplevel lists
// in Hyprland.qml are plain records with these same fields.
QtObject {
    property string address: ""
    property string title: ""
    property var wayland: null
    property QtObject workspace: null
    property QtObject monitor: null
    property bool activated: false
    property bool urgent: false
    property var lastIpcObject: ({})
}
