pragma Singleton
import QtQuick
import Quickshell
import "../.."

// Ryoku: the desktop widgets of plugins. Ryoku's desktop host only draws declared
// faces, so Python keeps the plugin widgets a person placed and draws each one in a
// window of its own (plugins/PluginDesktopLayer.qml). Keys are "p:<plugin>/<widget>".
Singleton {
    id: root

    property var placed: []
    readonly property var ids: placed.map(e => e.id)

    JsonStateFile {
        id: store
        path: Caching.stateDir + "/plugin_widgets.json"
        onLoaded: json => root.placed = JSON.parse(json) || []
    }

    function _set(list) {
        placed = list;
        store.save(list);
    }

    function entry(id) {
        return placed.find(e => e.id === id) || null;
    }

    function on(monitor) {
        return placed.filter(e => e.monitor === monitor);
    }

    function add(monitor, type, variant, x, y, w, h) {
        const id = "plugin-" + Date.now().toString(36) + "-" + placed.length;
        _set(placed.concat([{ id: id, monitor: monitor, type: type, variant: variant,
            x: Math.round(x), y: Math.round(y), w: Math.round(w), h: Math.round(h) }]));
    }

    function move(id, x, y) {
        _set(placed.map(e => e.id === id ? Object.assign({}, e, { x: Math.round(x), y: Math.round(y) }) : e));
    }

    function remove(id) {
        _set(placed.filter(e => e.id !== id));
    }

    function clear(monitor) {
        _set(placed.filter(e => e.monitor !== monitor));
    }

    // A removed plugin takes its widgets with it.
    function drop(plugin) {
        if (placed.some(e => e.type.indexOf("p:" + plugin + "/") === 0))
            _set(placed.filter(e => e.type.indexOf("p:" + plugin + "/") !== 0));
    }
}
