pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter: no plugins. A RyoStore item never downloads, scans or runs plugin code,
// so this keeps upstream's members with nothing in them: no bar modules, no shelf or
// preset entries, no plugin states, and no id is a plugin's. Bar.qml, BarLayoutService,
// EditMode and PresetWidgets read these and simply find nothing to add.
Singleton {
    id: root

    readonly property bool scanned: true
    readonly property var found: []
    readonly property var skipped: []
    readonly property var states: ({})
    readonly property var ids: []

    readonly property var widgetPlugins: []
    readonly property var barPlugins: []
    readonly property var barModules: []
    readonly property var shelfEntries: []
    readonly property var presetEntries: []

    readonly property string settingsTarget: ""

    signal settingsWanted(string screen)
    signal popupWanted(string key)

    function isPluginId(id) {
        return false
    }

    function stateFor(id) {
        return null
    }

    function pluginOf(id) {
        return null
    }

    function dirOf(id) {
        return ""
    }

    function monitorsOf(id) {
        return []
    }

    function askSettings(id, screen) {
    }

    function rescan() {
    }
}
