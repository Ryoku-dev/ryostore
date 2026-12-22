import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as Ui
import "../chroma" as C

// CHROMA's settings window as the item's `[shell] settingsWindow` (Super+.).
// Upstream's shell.qml built SettingsWindow beside the bar and opened it with
// `settingsOpen`; here this controller owns that flag. While shown it creates
// a ChromaShell of its own (the window draws settingsOpen itself) and the
// upstream window on the selected output; hidden, both are unloaded, so the
// settings store, page processes and window cost nothing.
Scope {
    id: root

    property bool open: false
    property string monitor: ""
    readonly property bool shown: root.open

    function show(mon) {
        root.monitor = mon ? String(mon) : Ui.Wm.focusedOutput
        root.open = true
    }

    function hide() {
        root.open = false
    }

    function toggle(mon) {
        if (root.shown)
            root.hide()
        else
            root.show(mon)
    }

    function stateDump() {
        return JSON.stringify({ shown: root.shown, monitor: root.monitor })
    }

    LazyLoader {
        active: root.open

        Scope {
            C.ChromaShell {
                id: chroma
                local: ["settingsOpen"]
                monitor: root.monitor
                Component.onCompleted: settingsOpen = true
                // The window closes itself (×, Escape, the compositor) by
                // clearing the flag; the controller follows.
                onSettingsOpenChanged: {
                    if (!chroma.settingsOpen)
                        root.hide()
                }
            }

            // Only the settings window carries CHROMA's preset rounding and
            // border width over to Ryoku's window style (SettingsStore).
            Binding {
                target: chroma.settingsStore
                property: "syncWindowStyle"
                value: true
            }

            C.SettingsWindow {
                shell: chroma
                settings: chroma.settingsStore
            }
        }
    }
}
