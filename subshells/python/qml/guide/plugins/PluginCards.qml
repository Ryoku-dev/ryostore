import QtQuick

// Ryoku seam: no plugins, so no settings cards (see PluginManager).
Item {
    required property string page
    required property var tab

    visible: false
}
