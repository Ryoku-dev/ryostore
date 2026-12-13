import QtQuick

// Keeps upstream global-shortcut declarations loading. Ryoku owns the
// keybinds and reaches the shell through IPC, so these never fire.
QtObject {
    property string name: ""
    property string description: ""
    property string appid: "quickshell"
    property string triggerDescription: ""

    signal pressed()
    signal released()
}
