pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The guide: a few pages for whoever starts SparkFrost for the first time.
// It opens by itself once, when there was no settings file yet; Settings →
// System and the launcher open it again. The bar stays in sight above it, so
// every choice shows on the real thing at once.
Scope {
    id: root

    readonly property bool open: ShellState.guideOpen
    property bool lingering: false
    property bool wanted: false
    property int leaving: 0
    property var screenAt: null
    readonly property bool shown: root.open || root.lingering

    onOpenChanged: {
        if (root.open) {
            linger.stop();
            root.lingering = false;
            root.screenAt = ShellState.focusedScreen();
            ShellState.closeAll();
            ShellState.fronted(root);
            root.wanted = true;
        } else {
            root.lingering = true;
            linger.restart();
            // Seen, to the end or not: it does not come by itself again.
            if (Settings.o.guide !== "done")
                Settings.o.guide = "done";
        }
    }

    // The bar first, then this. Not over a game, nor after a fall.
    Timer {
        interval: 2600
        running: Settings.o.guide === "wait" && !root.open && !ShellState.safe && !ShellState.quiet
        onTriggered: ShellState.guideOpen = true
    }
    // The window goes away from this timer, never from inside the fade (see
    // PanelHost).
    Timer {
        id: linger
        interval: (root.leaving || 320) + 80
        onTriggered: root.lingering = false
    }
    Timer {
        interval: 20000
        running: root.wanted && !root.shown
        onTriggered: root.wanted = false
    }
    Connections {
        target: ShellState
        function onSettingsOpenChanged() {
            if (ShellState.settingsOpen)
                ShellState.guideOpen = false;
        }
    }
    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (root.open && !Array.from(Quickshell.screens).includes(root.screenAt))
                root.screenAt = ShellState.focusedScreen();
        }
    }

    LazyLoader {
        active: root.wanted

        PanelWindow {
            id: win

            screen: root.screenAt ?? ShellState.focusedScreen()
            visible: root.shown
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusiveZone: 0
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-guide"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region {
                item: root.open ? catcher : nothing
            }

            Item {
                id: nothing
            }
            Item {
                id: catcher
                anchors.fill: parent
            }
            Scaled {
                id: room

                GuidePlate {
                    id: plate
                    width: room.width
                    height: room.height
                    shown: root.open
                    onGoingChanged: root.leaving = plate.going
                    Component.onCompleted: root.leaving = plate.going
                    onDismissed: ShellState.guideOpen = false
                }
            }
        }
    }
}
