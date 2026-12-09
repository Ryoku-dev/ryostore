import QtQuick
import Quickshell
import Quickshell.Io
import "lib/config.js" as Config
import "styles"
import "styles/prefs.js" as Store

// Reads ~/.config/yu-panda/launcher.json live, for the active style (see
// styles/prefs.js). The Yu Settings app writes it; the launcher itself changes
// only the icon size, of the active style.
Item {
    id: root

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/yu-panda"
    property string styleId: YuStyle.currentId
    // the file as last read or written
    property string text: ""
    property var value: Config.normalize(Store.effective(Store.parse(root.text), root.styleId))
    readonly property url image: Config.picture(root.value.image,
        Qt.resolvedUrl("assets/hero-" + root.styleId + ".webp"))

    readonly property string iconSize: root.value.iconSize
    readonly property int iconStep: Config.ICON_SIZES.indexOf(root.iconSize)
    readonly property int iconSteps: Config.ICON_SIZES.length
    readonly property real iconScale: Config.ICON_SCALES[root.iconSize]

    // Writes into the active style. Keys not being changed are kept, known or
    // not, and so are the other styles.
    function set(key, value) {
        const changes = {};
        changes[key] = value;
        root.text = Store.stringify(Store.change(Store.parse(root.text), root.styleId, changes));
        file.setText(root.text);
    }
    function resizeIcons(step) {
        const next = Config.stepIconSize(root.iconSize, step);
        if (next !== root.iconSize)
            root.set("iconSize", next);
    }

    // FileView does not create the folder, and cannot watch a missing one.
    Process {
        id: mkdir
        command: ["mkdir", "-p", root.dir]
        onExited: file.reload()
    }

    FileView {
        id: file
        path: root.dir + "/launcher.json"
        blockLoading: true
        blockWrites: true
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
        // blockLoading reads only when asked: ask now, so the first screen
        // already has this style's options
        root.text = file.text();
        mkdir.running = true;
    }
}
