pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "."

/**
 * Ryoku: the maker ships two fonts whose designers state no licence, so no copy comes with the item.
 * Each is fetched from the maker's pinned commit when the person asks; until then a free font (OFL)
 * draws: Doto for the dots, League Gothic for Nagasaki's tall narrow digits.
 */
Singleton {
    id: root

    readonly property var fonts: ({
        "led": {
            file: "LED Dot-Matrix.ttf",
            title: "LED Dot-Matrix, by Onur Cem Tan (Krafti Lab)",
            sha256: "7ff4532d7f855d80f7066c558e50a959ad8561c2cd4c711dd3b84bdd5facdb9e"
        },
        "nagasaki": {
            file: "nagasaki.ttf",
            title: "Nagasaki, by Sasha Iacob",
            sha256: "1b588b05b4662b92163a8a0e6a6c8d11b0599f2df162083f249d1c874523e929"
        }
    })
    readonly property url freeFont: "file://" + Directories.assetsPath + "/fonts/Doto.ttf"
    readonly property url tallFont: "file://" + Directories.assetsPath + "/fonts/LeagueGothic.ttf"
    readonly property string folder: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share")
        + "/ryoku/community-parts/ii-p3drovfx/packs/maker-fonts"
    property var have: ({})
    property string error: ""
    readonly property bool busy: job.running

    readonly property url led: root.have.led ? "file://" + root.folder + "/LED%20Dot-Matrix.ttf" : root.freeFont
    readonly property url nagasaki: root.have.nagasaki ? "file://" + root.folder + "/nagasaki.ttf" : root.tallFont

    function fetch(key: string): void {
        if (job.running)
            return;
        const font = root.fonts[key];
        root.error = "";
        job.command = ["python3", Directories.scriptPath + "/community_parts.py", "ii-p3drovfx", "fetch", "maker-fonts", font.file,
            "https://raw.githubusercontent.com/P3DROVFX/ii-p3drovfx/b72962513c8abd42add38139e1837ddd20915fac/dots/.config/quickshell/ii/assets/fonts/"
            + encodeURIComponent(font.file), font.sha256];
        job.running = true;
    }

    Process {
        id: job
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.error = JSON.parse(text).error ?? "";
                } catch (e) {
                    root.error = "The font could not be fetched";
                }
                for (const view of [ledFile, nagasakiFile])
                    view.reload();
            }
        }
    }

    component Probe: FileView {
        required property string key
        path: root.folder + "/" + root.fonts[key].file
        printErrors: false
        onLoaded: root.have = Object.assign({}, root.have, { [key]: true })
        onLoadFailed: root.have = Object.assign({}, root.have, { [key]: false })
    }

    Probe {
        id: ledFile
        key: "led"
    }
    Probe {
        id: nagasakiFile
        key: "nagasaki"
    }
}
