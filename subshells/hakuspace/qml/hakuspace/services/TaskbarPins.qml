pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/TaskbarPins.qml. Upstream keeps pinned apps
// in a Waybar-format file edited through pinned_apps_ctl.py. Here the pinned apps
// are Ryoku's own Dock pins (Dock.pinnedOrStarter / setPinned), so the user's
// pins follow them between docks. HakuSpace's launcher pin ("menu") is placed
// among them by the item setting desktop.menuPinIndex.
QtObject {
    id: root

    property string error: ""
    onErrorChanged: if (error) console.warn(error)
    readonly property bool busy: false
    signal mutationFinished(string action, string id, bool success)

    readonly property var appIds: Ryoku.Dock.pinnedOrStarter()
    readonly property var pins: {
        var list = appIds.map(function(id) { return {id: id, module: "image#" + id, type: "app", command: ""} })
        var at = ShellSettingsStore.menuPinIndex
        if (at >= 0) list.splice(Math.min(at, list.length), 0, {id: "menu", module: "image#menu", type: "system", command: ""})
        return list
    }

    function save(ids) {
        var at = ids.indexOf("menu")
        if (at !== ShellSettingsStore.menuPinIndex) ShellSettingsStore.setExtra("desktop", "menuPinIndex", at)
        Ryoku.Dock.setPinned(ids.filter(function(id) { return id !== "menu" }))
    }
    function finish(action, id, success) {
        Qt.callLater(function() { root.mutationFinished(action, id, success) })
    }

    function reload() {}
    function run(action, args) {
        if (action === "add") add(args[0])
        else if (action === "remove") remove(args[0])
        else if (action === "move") move(Number(args[0]), Number(args[1]))
    }
    function add(id) {
        var ids = pins.map(function(pin) { return pin.id })
        if (ids.indexOf(id) < 0) ids.push(id)
        save(ids)
        error = ""
        finish("add", id, true)
    }
    function remove(id) {
        save(pins.map(function(pin) { return pin.id }).filter(function(pin) { return pin !== id }))
        error = ""
        finish("remove", id, true)
    }
    function move(from, to) {
        var ids = pins.map(function(pin) { return pin.id })
        if (from < 0 || from >= ids.length || to < 0 || to >= ids.length || from === to) return
        var moved = ids.splice(from, 1)[0]
        ids.splice(to, 0, moved)
        save(ids)
    }
}
