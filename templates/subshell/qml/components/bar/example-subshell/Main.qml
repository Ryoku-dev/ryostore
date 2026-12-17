import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Lithic
import shell.services as Ryoku
import shell.barkit as Style

PanelWindow {
    id: root
    required property var modelData
    screen: modelData
    color: "transparent"
    implicitHeight: 44
    anchors { top: true; left: true; right: true }
    WlrLayershell.namespace: "example-subshell-bar"

    // Hub writes this item's settings page (data/settings/) here.
    FileView {
        path: Quickshell.env("HOME") + "/.config/ryoku/subshells/example-subshell/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: settings
            property bool launcherButton: true
        }
    }

    Style.StyleRect {
        anchors.fill: parent
        color: Ryoku.Theme.surface
        radius: Ryoku.Theme.designRadius(12, Ryoku.Theme.cuts.small)
        Plaque {
            visible: settings.launcherButton
            anchors { left: parent.left; leftMargin: LithicTokens.space.s3; verticalCenter: parent.verticalCenter }
            text: "Applications"
            onClicked: Ryoku.ShellState.requestSurface("launcher", root.modelData.name)
        }
    }
    Component.onCompleted: Ryoku.Shells.activeBarEdge = "top"
}
