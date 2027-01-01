pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// Every open window at once (SUPER + Tab). Inside Ryoku it is one of its
// overviews, and Ryoku drives it: show(output), hide(), toggle(output), and
// `shown` until it is really gone. On its own, shell.qml opens it from a key:
// qs -p <path> ipc call sparkfrost windows
Scope {
    id: root

    property string monitor: ""
    property bool open: false
    property bool lingering: false
    property bool wanted: false
    property int leaving: 0
    readonly property bool shown: root.open || root.lingering

    Component.onCompleted: ShellState.host(root, true)
    Component.onDestruction: {
        ShellState.host(root, false);
        if (root.open)
            ShellState.windowsOn = "";
    }
    onOpenChanged: ShellState.windowsOn = root.open ? root.monitor : ""
    // Asked for on another screen while it is up.
    onMonitorChanged: if (root.open)
        ShellState.windowsOn = root.monitor

    function screenOf(name) {
        const all = Array.from(Quickshell.screens);
        return all.find(s => s.name === name) ?? ShellState.focusedScreen() ?? all[0] ?? null;
    }
    function show(mon) {
        const screen = root.screenOf(String(mon ?? ""));
        if (!screen)
            return;
        root.monitor = screen.name;
        ShellState.closeAll();
        ShellState.fronted(root);
        root.wanted = true;
        root.open = true;
    }
    function hide() {
        if (!root.open)
            return;
        root.lingering = true;
        root.open = false;
        linger.restart();
    }
    function toggle(mon) {
        if (root.open)
            root.hide();
        else
            root.show(mon);
    }
    function stateDump() {
        return {
            open: root.open,
            shown: root.shown,
            monitor: root.monitor
        };
    }

    // The window goes away from this timer, never from inside the fade (see
    // PanelHost).
    Timer {
        id: linger
        interval: (root.leaving || 460) + 80
        onTriggered: root.lingering = false
    }
    // Closed a moment: give the pictures' memory back.
    Timer {
        interval: 20000
        running: root.wanted && !root.shown
        onTriggered: root.wanted = false
    }
    // A panel or the settings window takes its place.
    Connections {
        target: ShellState
        function onFronted(who) {
            if (who !== root)
                root.hide();
        }
        function onOpenPanelChanged() {
            if (ShellState.openPanel !== "")
                root.hide();
        }
        function onSettingsOpenChanged() {
            if (ShellState.settingsOpen)
                root.hide();
        }
    }
    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (root.open && !Array.from(Quickshell.screens).some(s => s.name === root.monitor))
                root.hide();
        }
    }

    LazyLoader {
        active: root.wanted

        PanelWindow {
            id: win

            screen: root.screenOf(root.monitor)
            visible: root.shown
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-windows"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            // While it fades, clicks go to what is behind.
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

                WindowsPlate {
                    id: plate
                    width: room.width
                    height: room.height
                    clear: Theme.barHeight
                    shown: root.open
                    output: root.monitor
                    onGoingChanged: root.leaving = plate.going
                    Component.onCompleted: root.leaving = plate.going
                    onDismissed: root.hide()
                }
            }
        }
    }
}
