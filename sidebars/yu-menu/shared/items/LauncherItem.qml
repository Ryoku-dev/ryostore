import QtQuick
import "../parts"

// The launcher button: the style's mark. A click opens the launcher.
BarItem {
    id: root

    objectName: "launcher"
    panel: "launcher"
    acts: true
    highlight: false
    onActivated: {
        root.desk.controller.close();
        root.backend.openLauncher();
    }

    Seal { look: root.look }
}
