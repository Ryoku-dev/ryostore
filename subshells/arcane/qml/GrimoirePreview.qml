import QtQuick
import Quickshell
import "shared" as S

ShellRoot {
    FloatingWindow {
        title: "Arcane · Grimoire preview"
        implicitWidth: 800
        implicitHeight: 500
        color: "#39372e"
        S.GrimoireController {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 42
            width: Math.min(620,parent.width-32)
            height: parent.height-y-16
            night: true
            preview: true
            onCloseRequested: Qt.quit()
        }
    }
}
