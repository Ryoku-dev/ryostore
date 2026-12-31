pragma Singleton

import "../common"
import QtQuick
import Quickshell
import Quickshell.Io

// The dot-matrix face of the media titles. Ryoku ships Doto. The maker's LED Dot-Matrix
// has no licence to pass it on, so it comes from their repository, only on a click.
Singleton {
    id: root

    readonly property string file: `${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/ryoku/community-parts/imi/packs/maker-fonts/LED Dot-Matrix.ttf`
    property bool fetched: false
    property string error: ""
    readonly property bool busy: helper.running
    readonly property string family: face.name
    readonly property var axes: root.fetched ? ({}) : ({ "ROND": 100 })

    function download() {
        root.run(["fetch", "maker-fonts", "LED Dot-Matrix.ttf",
            "https://raw.githubusercontent.com/P3DROVFX/ii-p3drovfx/b72962513c8abd42add38139e1837ddd20915fac/dots/.config/quickshell/ii/assets/fonts/LED%20Dot-Matrix.ttf",
            "7ff4532d7f855d80f7066c558e50a959ad8561c2cd4c711dd3b84bdd5facdb9e"]);
    }

    function remove() {
        root.run(["remove-pack", "maker-fonts"]);
    }

    function run(args) {
        if (helper.running)
            return;
        root.error = "";
        helper.command = ["python3", "-B", Directories.scriptPath + "/community_parts.py", "imi"].concat(args);
        helper.running = true;
    }

    FontLoader {
        id: face
        source: root.fetched ? "file://" + root.file : Qt.resolvedUrl("../../assets/fonts/Doto.ttf")
    }

    Process {
        id: look
        running: true
        command: ["test", "-f", root.file]
        onExited: code => root.fetched = code === 0
    }

    Process {
        id: helper
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const reply = JSON.parse(text);
                    root.error = reply.ok ? "" : reply.error;
                } catch (e) {
                    root.error = text;
                }
            }
        }
        onExited: look.running = true
    }
}
