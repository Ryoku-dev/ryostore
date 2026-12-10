import QtQuick
import Quickshell
import Quickshell.Io
import "shared/styles"
import "shared/styles/prefs.js" as Store

// Reads ~/.config/yu-panda/osd.json live, for the active style. Yu Settings
// writes it; the design only reads.
Item {
    id: root

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/yu-panda"
    property string text: ""
    readonly property var value: Store.osd(Store.effective(Store.parse(root.text), YuStyle.currentId))

    FileView {
        id: file
        path: root.dir + "/osd.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.text = file.text()
        onLoadFailed: root.text = ""
    }
    // the file may not exist when the design loads
    Timer {
        interval: 5000
        repeat: true
        running: root.text === ""
        onTriggered: file.reload()
    }
    Component.onCompleted: root.text = file.text()
}
