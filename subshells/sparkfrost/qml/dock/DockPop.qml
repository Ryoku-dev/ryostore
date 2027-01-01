pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The window over the dock: the shelf of games, or a program's menu. A click
// anywhere else, or Escape, closes it.
Scope {
    id: root

    property var screen: null
    property string edge: "bottom"
    // { kind, key, at } while open; what was last open while it fades.
    property var what: null
    property var last: null
    // How far from the screen's edge it stands.
    property real clear: 80
    property real dockLength: 0
    property real shift: 0
    signal dismissed

    readonly property bool open: root.what !== null
    property bool lingering: false
    onWhatChanged: {
        if (root.what) {
            root.last = root.what;
            linger.stop();
            root.lingering = false;
            if (root.what.kind === "games")
                Apps.begin();
        } else if (root.last) {
            root.lingering = true;
            linger.restart();
        }
    }
    // Hidden from here, never from inside the fade (see PanelHost).
    Timer {
        id: linger
        interval: Theme.quick + 80
        onTriggered: root.lingering = false
    }

    LazyLoader {
        active: root.open || root.lingering

        PanelWindow {
            id: win

            screen: root.screen
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-dockpop"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region {
                item: root.open ? catcher : nothing
            }

            Item {
                id: nothing
            }
            MouseArea {
                id: catcher
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: root.dismissed()
            }
            Frosted {
                window: win
                plate: plate
                on: root.open && plate.opacity > 0.4
            }
            Scaled {
                id: room

                DockPopPlate {
                    id: plate
                    what: root.last
                    open: root.open
                    edge: root.edge
                    clear: root.clear
                    dockLength: root.dockLength
                    shift: root.shift
                    areaWidth: room.width
                    areaHeight: room.height
                    onDone: root.dismissed()
                }
            }
        }
    }
}
