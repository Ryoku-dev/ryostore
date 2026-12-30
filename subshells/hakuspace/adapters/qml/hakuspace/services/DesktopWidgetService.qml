pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Ryoku adapter for upstream services/DesktopWidgetService.qml. Upstream places
// its widgets on its own grid through desktop_grid_ctl.py; inside Ryoku they are
// Ryoku desktop widgets, which Ryoku places, moves and removes. What is left is
// what a widget keeps for itself (a note's text, the calendar's month), saved in
// the item's state folder.
QtObject {
    id: root

    readonly property bool enabled: true
    readonly property bool widgetsVisible: true
    property var configs: ({})
    signal operationFinished(var result)

    // A note checks that it is still placed before it saves.
    readonly property var monitors: {
        var map = {}
        var requested = {}
        for (var id in configs) requested[id] = configs[id]
        for (var note of ["sticky_note", "sticky_note_2", "sticky_note_3"])
            if (!requested[note]) requested[note] = {}
        for (var screen of Quickshell.screens) map[screen.name] = {requestedWidgets: requested}
        return map
    }

    function canAddType(screenName, type) { return false }
    function duplicateWidget(screenName, widgetId) {}
    function removeWidget(screenName, widgetId) {}
    function updateWidgetConfig(screenName, widgetId, config) {
        var next = Object.assign({}, configs)
        next[widgetId] = Object.assign({}, next[widgetId], config)
        configs = next
        directory.running = true
    }

    property FileView file: FileView {
        path: Env.stateDir + "/widgets.json"
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try { root.configs = JSON.parse(text()) || {} }
            catch (e) { console.warn("HakuSpace widgets: " + path + " is not valid JSON") }
        }
    }
    property Process directory: Process {
        command: ["mkdir", "-p", "--", Env.stateDir]
        onExited: root.file.setText(JSON.stringify(root.configs, null, 2) + "\n")
    }
}
