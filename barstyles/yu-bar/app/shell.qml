import QtQuick
import Quickshell

// Yu Settings: standalone window for the yu-panda style and the options of its
// parts. Run from the repo root: qs -p app/shell.qml
ShellRoot {
    FloatingWindow {
        title: "Yu Settings"
        color: panel.background
        implicitWidth: 1200
        implicitHeight: 800
        // smaller windows scroll
        minimumSize: Qt.size(640, 420)

        // Closing the window ends the program. Without this the process stays
        // alive with no window and `qs -n` refuses to open it again.
        onVisibleChanged: if (!visible) Qt.quit()

        Panel {
            id: panel
            anchors.fill: parent
        }
    }
}
