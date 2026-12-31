pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Ryoku: upstream also installs a desktop file and takes over default apps here. An item
// changes neither, so only the way to the shortcut settings is left.
QtObject {
    function openShellShortcuts(): void {
        Quickshell.execDetached([
            "ryoku-shell", "ipc", "call", "settings", "openPage", "hyprland", "shortcuts"
        ]);
    }
}
