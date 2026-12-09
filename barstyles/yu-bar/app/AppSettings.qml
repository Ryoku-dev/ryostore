import QtQuick
import Quickshell
import Quickshell.Io

// The program's own settings: ~/.config/yu-panda/app.json
// {"useStyleColors": false}. Missing file, missing key or bad JSON mean false,
// so the theme is never touched unless the switch was turned on.
Item {
    id: root

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/yu-panda"
    readonly property string path: root.dir + "/app.json"
    readonly property bool useStyleColors: adapter.useStyleColors

    signal saveError()

    function setUseStyleColors(value) {
        adapter.useStyleColors = value;
        file.writeAdapter();
    }

    // FileView does not create the folder. Make it, then (re)read the file.
    Process {
        id: mkdir
        command: ["mkdir", "-p", root.dir]
        onExited: file.reload()
    }

    FileView {
        id: file
        path: root.path
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onSaveFailed: root.saveError()
        onLoadFailed: adapter.useStyleColors = false
        // JsonAdapter keeps the old value when a key vanishes; reset it.
        onLoaded: {
            try {
                if (typeof JSON.parse(file.text()).useStyleColors !== "boolean")
                    adapter.useStyleColors = false;
            } catch (e) {
                adapter.useStyleColors = false;
            }
        }

        adapter: JsonAdapter {
            id: adapter
            property bool useStyleColors: false
        }
    }

    Component.onCompleted: mkdir.running = true
}
