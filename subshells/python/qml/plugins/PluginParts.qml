import QtQuick

// Ryoku seam: no plugins, so no parts (see PluginManager).
Item {
    required property string place
    property bool shown: false
    readonly property var ready: []

    visible: false
}
