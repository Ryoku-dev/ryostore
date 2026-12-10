import QtQuick
import Quickshell
import Quickshell.Io
import "styles"
import "styles/prefs.js" as Store

// Reads ~/.config/yu-panda/bar.json live, for the active style. Yu Settings
// writes it; the bar only reads. Keys, defaults and the per-style merge are in
// styles/prefs.js, shared with the app.
Item {
    id: root

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/yu-panda"
    property string styleId: YuStyle.currentId
    // the monitor this bar is on, for the values it has of its own
    property string monitor: ""
    property string text: ""
    property var value: Store.bar(Store.effective(Store.parse(root.text), root.styleId, root.monitor))

    // FileView does not create the folder, and cannot watch a missing one.
    Process {
        id: mkdir
        command: ["mkdir", "-p", root.dir]
        onExited: file.reload()
    }

    FileView {
        id: file
        path: root.dir + "/bar.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: {
            reload();
            mkdir.running = true;
        }
        onLoaded: root.text = file.text()
        onLoadFailed: root.text = ""
    }

    Component.onCompleted: {
        // blockLoading reads only when asked: ask now, so the first frame
        // already has this style's options
        root.text = file.text();
        mkdir.running = true;
    }
}
