import QtQuick

// Upstream registers a bare-Super shortcut under Quickshell's own appid. Ryoku
// installs no upstream keymap and routes app search through its launcher route
// (Super+Space selects the Tansu Phone launcher), so this registration is inert;
// see data/KEYBINDINGS.md.
QtObject {
    property string appid
    property string name
    property string description
    signal pressed
    signal released
}
