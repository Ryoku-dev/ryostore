import QtCore
import QtQuick
import Quickshell
import Quickshell.Io

// One of the plugin's settings files: sparse JSON over the defaults the generated
// file declares. Assigning an option writes it; editing the file updates the option.
Singleton {
    id: store

    required property string file
    readonly property string configPath: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/ryoku/caelestia/${file}`
    property var _raw: store._parse(view.text())
    property bool _ready
    property bool _dirty
    // option path -> how it reads, filled by the first read; not reactive on purpose
    readonly property var _read: ({})

    signal reloaded
    signal failed(error: string)

    function _parse(text: string): var {
        try {
            const parsed = JSON.parse(text || "{}");
            if (parsed !== null && typeof parsed === "object" && !Array.isArray(parsed))
                return parsed;
            store.failed("expected an object");
        } catch (error) {
            console.warn(`caelestia: ${store.file} is not valid JSON, using defaults:`, error);
            store.failed(String(error));
        }
        return {};
    }

    function _at(path: var): var {
        let value = store._raw;
        for (const key of path) {
            if (value === null || typeof value !== "object" || !(key in value))
                return undefined;
            value = value[key];
        }
        return value;
    }

    function _v(path: var, fallback: var): var {
        store._read[path.join(".")] = () => store._v(path, fallback);
        const value = store._at(path);
        if (value === undefined || value === null)
            return fallback;
        if (fallback === undefined || fallback === null)
            return value;
        if (Array.isArray(fallback) || typeof fallback === "object")
            return typeof value === "object" && Array.isArray(value) === Array.isArray(fallback) ? value : fallback;
        return typeof value === typeof fallback ? value : fallback;
    }

    // enums are stored by name, as the plugin does, and read by name or number
    function _e(path: var, keys: var, fallback: int): int {
        store._read[path.join(".")] = () => store._e(path, keys, fallback);
        const value = store._at(path);
        const index = typeof value === "string" ? keys.findIndex(key => key.toLowerCase() === value.toLowerCase()) : value;
        return Number.isInteger(index) && index >= 0 && index < keys.length ? index : fallback;
    }

    // Stores an assigned option, then binds it to the file again: the assignment broke that.
    function _w(node: QtObject, path: var, keys: var): void {
        const name = path[path.length - 1];
        const read = store._read[path.join(".")];
        if (!store._ready || JSON.stringify(node[name]) === JSON.stringify(read()))
            return;
        store.set(path, keys ? keys[node[name]] : node[name]);
        node[name] = Qt.binding(read);
    }

    function _std(location: int): string {
        return decodeURIComponent(StandardPaths.writableLocation(location).toString().replace(/^file:\/\//, ""));
    }

    function set(path: var, value: var): void {
        const keys = typeof path === "string" ? path.split(".") : path;
        const raw = JSON.parse(JSON.stringify(store._raw));
        let node = raw;
        for (const key of keys.slice(0, -1)) {
            if (node[key] === null || typeof node[key] !== "object" || Array.isArray(node[key]))
                node[key] = {};
            node = node[key];
        }
        if (value === undefined)
            delete node[keys[keys.length - 1]];
        else
            node[keys[keys.length - 1]] = value;
        store._raw = raw;
        store._dirty = true;
        Qt.callLater(store._save);
    }

    function _save(): void {
        store._dirty = false;
        view.setText(JSON.stringify(store._raw, null, 4) + "\n");
    }

    function forScreen(screen: string): QtObject {
        return store;
    }

    Component.onCompleted: _ready = true

    // Every entry point reads the config, the lock screen and single parts included.
    FontLoader {
        source: Qt.resolvedUrl("../assets/google-sans-flex/GoogleSansFlex-VariableFont_GRAD,ROND,opsz,slnt,wdth,wght.ttf")
    }

    FileView {
        id: view

        path: store.configPath
        blockLoading: true
        watchChanges: true
        atomicWrites: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const raw = store._dirty ? store._raw : store._parse(text());
            if (JSON.stringify(raw) === JSON.stringify(store._raw))
                return;
            store._raw = raw;
            store.reloaded();
        }
    }
}
