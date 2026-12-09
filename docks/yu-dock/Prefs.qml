import QtQuick
import Quickshell
import Quickshell.Io
// Not in the repo folder: dev/dock-local.sh copies the repo's styles/ here.
import "styles"
import "styles/prefs.js" as Store

// The dock's own settings: ~/.config/yu-panda/dock.json, read live for the
// active style (see styles/prefs.js): a style's own values under "styles", the
// flat top-level keys as fallback. A missing folder or file or bad JSON give the
// defaults: "floating", "media" and "launcherButton" need true, "decor" is off
// only when false.
// The dock only reads the file; the Yu Settings app writes it.
Item {
    id: prefs

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/yu-panda"
    // the file as last read
    property string text: ""
    readonly property var value: Store.dock(Store.effective(Store.parse(prefs.text), YuStyle.currentId))
    readonly property bool floating: prefs.value.floating
    // show the now-playing block while something plays
    readonly property bool media: prefs.value.media
    // the decorations at the two ends of the plank
    readonly property bool decor: prefs.value.decor
    // a button on the plank that opens the app launcher
    readonly property bool launcherButton: prefs.value.launcherButton

    // A file cannot be watched inside a folder that does not exist. Make it,
    // then (re)read the file.
    Process {
        id: mkdir
        command: ["mkdir", "-p", prefs.dir]
        onExited: file.reload()
    }

    FileView {
        id: file
        path: prefs.dir + "/dock.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        // The folder may be gone too, and its watch with it: make it again,
        // which reloads once it exists.
        onFileChanged: {
            reload();
            mkdir.running = true;
        }
        onLoaded: prefs.text = file.text()
        onLoadFailed: prefs.text = ""
    }

    Component.onCompleted: {
        // blockLoading reads only when asked: ask now, so a floating dock never
        // starts flush
        prefs.text = file.text();
        mkdir.running = true;
    }
}
