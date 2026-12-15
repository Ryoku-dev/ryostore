import QtQml

QtObject {
    property string address
    property string title
    property bool activated
    property bool urgent
    property HyprlandWorkspace workspace: null
    property HyprlandMonitor monitor: null
    property var wayland: null
    property var lastIpcObject: ({})

    property string wmId
}
