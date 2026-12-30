pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The app launcher (SUPER + SPACE). Inside Ryoku it is one of the launchers
// in Settings > App launcher, and Ryoku drives it: show(output), hide(),
// toggle(output), and `shown` until it is really gone. On its own, shell.qml
// opens it from a key: qs -p <path> ipc call sparkfrost launcher
Scope {
    id: root

    property string monitor: ""
    property bool open: false
    property bool lingering: false
    property bool wanted: false
    readonly property bool shown: root.open || root.lingering

    Component.onCompleted: ShellState.host(root, true)
    Component.onDestruction: ShellState.host(root, false)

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
        Apps.begin();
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
        interval: Theme.launcherLeaving + 80
        onTriggered: root.lingering = false
    }
    // Closed a while: give its memory back.
    Timer {
        interval: 120000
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
            WlrLayershell.namespace: "sparkfrost-launcher"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            // While it fades, clicks go to what is behind.
            mask: Region {
                item: root.open ? catcher : nothing
            }

            Item {
                id: nothing
            }
            Rectangle {
                anchors.fill: parent
                color: Theme.alpha(Theme.deepest, Settings.o.launcherDim / 100)
                opacity: root.open ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: root.open ? Theme.menu : Theme.fast
                    }
                }
            }
            MouseArea {
                id: catcher
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: root.hide()
            }
            Frosted {
                window: win
                plate: plate
                on: root.open && plate.opacity > 0.4
            }
            Scaled {
                id: room

                LauncherPlate {
                    id: plate
                    areaWidth: room.width
                    areaHeight: room.height
                    shown: root.open
                    onDismissed: root.hide()
                }
            }
        }
    }
}
