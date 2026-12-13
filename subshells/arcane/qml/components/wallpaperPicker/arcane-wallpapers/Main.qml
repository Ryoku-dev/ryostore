pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../../shared" as S

Item {
    id: root
    property bool shown: false
    property string monitor: ""
    function show(mon) { monitor = mon || Quickshell.screens[0]?.name || ""; shown = true }
    function hide() { shown = false }
    function toggle(mon) { if (shown) hide(); else show(mon) }
    function stateDump() { return JSON.stringify({shown:shown,monitor:monitor}) }
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/subshells/arcane/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter { id: settings; property bool darkPaper: false }
    }
    S.ArcanePalette { id: scheme; night: settings.darkPaper }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: window
            required property var modelData
            screen: modelData
            visible: root.shown && root.monitor === modelData.name
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ryoku-arcane-wallpapers"
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            Item {
                anchors.fill: parent
                focus: window.visible
                Keys.onEscapePressed: root.hide()
                MouseArea { anchors.fill: parent; onClicked: root.hide() }
                Loader {
                    anchors.centerIn: parent
                    width: Math.min(1120,parent.width-24)
                    height: Math.min(650,parent.height-24)
                    active: window.visible
                    sourceComponent: S.WallpaperPanel {
                        colors: scheme
                        output: window.modelData.name
                        onCloseRequested: root.hide()
                    }
                }
            }
        }
    }
}
