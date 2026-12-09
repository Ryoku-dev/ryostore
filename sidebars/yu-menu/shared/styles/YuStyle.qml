pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons

// Active yu-panda style. Setting: ~/.config/yu-panda/style.json {"style":"<id>"}.
// Missing file, missing key or unknown id fall back to oriental-brutalismo.
Singleton {
    id: root

    readonly property string defaultId: loader.defaultId
    readonly property var ids: loader.ids

    // Active style id after validation, and the style object for it.
    readonly property string currentId: loader.isKnown(adapter.style) ? adapter.style : defaultId
    readonly property var current: loader.byId(currentId)

    function setStyle(id) {
        adapter.style = loader.isKnown(id) ? id : defaultId;
        file.writeAdapter();
    }

    // Resolve a Material role name (a style's accentRole / surfaceRole) to the
    // live scheme colour. Tokens.role() applies named scheme, then wallpaper
    // palette. The fallback is a Tokens colour, never a literal.
    function colorFor(roleName) {
        return Tokens.role(roleName, Tokens.paper);
    }

    readonly property color accent: colorFor(current.accentRole)
    readonly property color surface: colorFor(current.surfaceRole)

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/yu-panda"

    StyleLoader { id: loader }

    // FileView does not create the folder. Make it, then (re)read the file.
    Process {
        id: mkdir
        command: ["mkdir", "-p", root.dir]
        onExited: file.reload()
    }

    FileView {
        id: file
        path: root.dir + "/style.json"
        // the first read is immediate: the per-style options depend on the id
        blockLoading: true
        watchChanges: true
        printErrors: false
        // The folder may be gone too, and its watch with it: make it again,
        // which reloads once it exists.
        onFileChanged: {
            reload();
            mkdir.running = true;
        }
        // No file yet: the adapter keeps its default until setStyle() writes one.
        onLoadFailed: adapter.style = root.defaultId
        // JsonAdapter keeps the old value when a key vanishes; reset it so a
        // file without "style" (or with bad JSON) means the default.
        onLoaded: {
            try {
                if (typeof JSON.parse(file.text()).style !== "string")
                    adapter.style = root.defaultId;
            } catch (e) {
                adapter.style = root.defaultId;
            }
        }

        adapter: JsonAdapter {
            id: adapter
            property string style: "oriental-brutalismo"
        }
    }

    Component.onCompleted: {
        // blockLoading reads only when asked: ask now, so the first style the
        // parts see is the chosen one
        file.text();
        mkdir.running = true;
    }
}
