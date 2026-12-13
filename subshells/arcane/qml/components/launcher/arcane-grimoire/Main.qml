pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../shared" as S

Item {
    id: root
    property bool shown: false
    property string monitor: ""
    function show(mon) { monitor = mon || Quickshell.screens[0]?.name || ""; shown = true }
    function hide() { shown = false }
    function toggle(mon) { if (shown) hide(); else show(mon) }
    function stateDump() { return JSON.stringify({shown: shown, monitor: monitor}) }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: window
            required property var modelData
            screen: modelData
            visible: root.shown && root.monitor === modelData.name
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ryoku-arcane-grimoire"
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            MouseArea { anchors.fill: parent; onClicked: root.hide() }
            Loader {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.max(16,parent.height*0.19)
                width: Math.min(620,parent.width-24)
                height: Math.max(0,Math.min(430,parent.height-y-16))
                active: window.visible
                sourceComponent: S.GrimoireController { onCloseRequested: root.hide() }
            }
        }
    }
}
