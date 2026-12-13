pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

/**
 * Upstream parses its own compositor keybind files. Ryoku owns the keybinds
 * (Settings > Keybinds), so the cheatsheet tree stays empty but well-formed.
 */
Singleton {
    id: root

    property var defaultKeybinds: ({ children: [] })
    property var userKeybinds: ({ children: [] })
    property var keybinds: ({
        children: [
            ...(root.defaultKeybinds.children ?? []),
            ...(root.userKeybinds.children ?? []),
        ]
    })
}
