import QtQuick

// Ryoku seam: no plugins, so no extra tabs (see PluginManager).
Item {
    required property string place
    property string current: ""
    property bool shown: visible
    readonly property var tabs: []

    function labels(room) { return []; }
}
