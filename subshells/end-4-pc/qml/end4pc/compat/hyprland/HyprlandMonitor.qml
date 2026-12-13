import QtQuick

// One output as upstream reads it. Hyprland.qml creates one per output name and
// keeps it, so `property HyprlandMonitor` bindings hold a stable object that
// updates in place. width and height are physical pixels like upstream's;
// x and y are the logical layout position.
QtObject {
    property int id: -1
    property string name: ""
    property string description: ""
    property string make: ""
    property string model: ""
    property int x: 0
    property int y: 0
    property int width: 0
    property int height: 0
    property real scale: 1
    property int transform: 0
    property bool focused: false
    property bool disabled: false
    // A HyprlandWorkspace; typed QtObject so the two types do not import each other.
    property QtObject activeWorkspace: null
    // Ryoku reports no open scratchpad per output, and no reserved edges.
    property var specialWorkspace: ({ id: 0, name: "" })
    property var reserved: [0, 0, 0, 0]
    property var lastIpcObject: ({})
}
