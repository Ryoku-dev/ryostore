import QtQuick
import Ryoku.Ui.Singletons

// One workspace as upstream reads it. id is the workspace number upstream does
// its group arithmetic on; key is the Ryoku workspace id actions take.
QtObject {
    property int id: 0
    property string name: ""
    property string key: ""
    property QtObject monitor: null
    property bool active: false
    property bool focused: false
    property bool urgent: false
    property bool special: false
    property bool hasFullscreen: false
    property int windows: 0
    // { values: [...] } of toplevel records, see Hyprland.qml _toplevel().
    property var toplevels: ({ values: [] })
    property var lastIpcObject: ({})

    function activate() {
        Wm.focusWorkspace(key);
    }
}
