pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// Notifications, under the bar on the screen in focus (Settings → System). The
// window exists only while there is one. Inside Ryoku they take the place of
// Ryoku's own while this shell is the one in use (`owns` in item.toml): Ryoku
// still receives them, keeps their history and plays their sound.
Scope {
    id: root

    property bool wanted: false
    property var screen: null
    readonly property int waiting: Notifs.popups.length
    onWaitingChanged: {
        if (root.waiting === 0)
            return;
        // A screen of their own until the last one has gone.
        if (!root.wanted)
            root.screen = ShellState.focusedScreen();
        root.wanted = true;
    }
    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (root.wanted && !Array.from(Quickshell.screens).includes(root.screen))
                root.screen = ShellState.focusedScreen();
        }
    }

    LazyLoader {
        active: root.wanted && root.screen !== null

        PanelWindow {
            id: win

            readonly property string side: Settings.o.popSide
            readonly property bool ccHere: win.side === "right" && ShellState.openPanel === "cc" && ShellState.panelScreen === win.screen

            screen: root.screen
            anchors {
                top: true
                right: win.side === "right"
                left: win.side === "left"
            }
            margins {
                right: win.ccHere ? (420 + 2 * Theme.panelGap) * Theme.zoom : 0
            }
            // Room for the pieces to fall in; clicks beside the cards go through.
            implicitWidth: 470 * Theme.zoom
            implicitHeight: Math.min(900 * Theme.zoom, (win.screen?.height ?? 1080) * 0.8)
            mask: Region {
                item: list.column
            }
            exclusiveZone: 0
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-notifs"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Scaled {
                PopupList {
                    id: list
                    x: win.side === "right" ? parent.width - width - 14 : win.side === "left" ? 14 : (parent.width - width) / 2
                    y: 14
                    width: 392
                    onCountChanged: if (list.count === 0 && Notifs.popups.length === 0)
                        rest.restart()
                }
            }
            // Never from inside the card's own leaving.
            Timer {
                id: rest
                interval: 400
                onTriggered: if (list.count === 0 && Notifs.popups.length === 0)
                    root.wanted = false
            }
        }
    }
}
