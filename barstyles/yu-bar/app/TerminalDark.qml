import QtQuick
import Quickshell
import Quickshell.Io

// A dark kitty terminal whatever the desktop's colour scheme says. The style's
// palette is written to ~/.config/kitty/yu-dark.conf, and the user's own
// user.conf, which Ryoku loads last and never overwrites, includes it. Off
// removes the palette; the include line stays and does nothing.
Item {
    id: root

    required property string styleId

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/kitty"
    readonly property string palettePath: root.dir + "/yu-dark.conf"
    readonly property string userPath: root.dir + "/user.conf"
    readonly property string include: "globinclude yu-dark.conf"
    // the palette file is the switch
    property bool on: false
    property bool wanted: false

    signal saveError(string path)

    function set(value) {
        root.wanted = value;
        if (value)
            mkdir.running = true;
        else
            remove.running = true;
    }

    // the dark terminal follows a change of style
    onStyleIdChanged: if (root.on) root.set(true)

    function apply() {
        source.path = "";
        source.path = Qt.resolvedUrl("colorschemes/terminal-dark/" + root.styleId + ".conf");
        source.reload();
        const colours = source.text();
        if (colours === "") {
            root.saveError(root.palettePath);
            return;
        }
        user.reload();
        const mine = user.text();
        if (mine.split("\n").indexOf(root.include) < 0)
            user.setText(mine + (mine === "" || mine.endsWith("\n") ? "" : "\n") + root.include + "\n");
        palette.setText(colours);
    }

    FileView { id: source; blockLoading: true; printErrors: false }
    FileView {
        id: user
        path: root.userPath
        blockLoading: true
        blockWrites: true
        printErrors: false
        onSaveFailed: root.saveError(root.userPath)
    }
    FileView {
        id: palette
        path: root.palettePath
        blockWrites: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.on = true
        onLoadFailed: root.on = false
        onSaved: {
            root.on = true;
            reloadKitty.running = true;
        }
        onSaveFailed: root.saveError(root.palettePath)
    }
    Process {
        id: mkdir
        command: ["mkdir", "-p", root.dir]
        onExited: if (root.wanted) root.apply()
    }
    Process {
        id: remove
        command: ["rm", "-f", root.palettePath]
        onExited: exitCode => {
            if (exitCode !== 0) {
                root.saveError(root.palettePath);
                return;
            }
            root.on = false;
            reloadKitty.running = true;
        }
    }
    // open kitty windows read their configuration again
    Process {
        id: reloadKitty
        command: ["pkill", "-USR1", "-x", "kitty"]
    }
}
