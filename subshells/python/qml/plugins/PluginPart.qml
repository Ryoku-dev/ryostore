import QtQuick

// Ryoku seam: only ever a delegate of an empty plugin list (see PluginManager).
Loader {
    property var entry: null
    property bool shown: false
    property bool wanted: true

    visible: false
}
