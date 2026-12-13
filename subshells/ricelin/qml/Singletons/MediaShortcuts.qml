pragma ComponentBehavior: Bound

import QtQuick
import Ryoku.Ui.Singletons
import shell.barkit as Style

Item {
    id: root

    visible: false

    signal toggleRequested()
    signal nextRequested()
    signal prevRequested()

    Component {
        id: shortcutsComponent

        Item {
            Style.CustomShortcut {
                name: "mediaToggle"
                description: "Play or pause the active media player"
                onPressed: root.toggleRequested()
            }
            Style.CustomShortcut {
                name: "mediaNext"
                description: "Skip to the next track"
                onPressed: root.nextRequested()
            }
            Style.CustomShortcut {
                name: "mediaPrev"
                description: "Skip to the previous track"
                onPressed: root.prevRequested()
            }
        }
    }

    Loader {
        active: Runtime.barUsers > 0 && Wm.caps.globalShortcuts === true
        sourceComponent: shortcutsComponent
    }
}
