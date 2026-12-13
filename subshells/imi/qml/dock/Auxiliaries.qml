import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../shared" as Lifecycle
import "."

Scope {
    id: root
    required property bool active

    QtObject {
        id: mediaOwner
        readonly property bool isClosing: false
        property Item anchorItem: null
        function close(): void { GlobalStates.mediaControlsOpen = false; }
        function closeImmediately(): void { close(); }
    }
    Connections {
        target: GlobalStates
        function onMediaControlsOpenChanged(): void {
            if (root.active && GlobalStates.mediaControlsOpen)
                GlobalStates.claimDockPopup(mediaOwner);
            else
                GlobalStates.releaseDockPopup(mediaOwner);
        }
    }
    onActiveChanged: if (!active) GlobalStates.releaseDockPopup(mediaOwner)

    Variants {
        model: root.active && GlobalStates.dockPopup !== null && !Wm.caps.focusGrab
            ? Quickshell.screens : []
        PanelWindow {
            required property var modelData
            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:dock-dismiss"
            WlrLayershell.layer: WlrLayer.Top
            anchors { top: true; bottom: true; left: true; right: true }
            MouseArea {
                anchors.fill: parent
                onPressed: Qt.callLater(GlobalStates.dismissDockPopup)
            }
        }
    }
    Variants {
        model: root.active && LiveDraw.enabled ? Quickshell.screens : []
        LiveDrawWindow {
            required property var modelData
            screen: modelData
        }
    }
    Loader {
        active: root.active && !Lifecycle.Runtime.subshellActive
        sourceComponent: AlarmRingingPopup {}
    }
    Loader {
        active: root.active
        sourceComponent: MediaPopup {}
    }
}
