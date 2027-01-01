pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The volume, microphone and brightness plate, on the screen in focus. Inside
// Ryoku, which may show its own, only when asked for (Settings → Sound).
Scope {
    id: root

    readonly property bool on: Settings.o.osd === "on" || (Settings.o.osd === "auto" && ShellState.standalone)
    property bool shown: false
    property bool wanted: false
    property string kind: "volume"
    // Not for the values read at the start, nor for another output's volume.
    property bool armed: false

    function show(kind) {
        // The panel that is open has this very slider.
        const has = ShellState.openPanel === "cc" || ShellState.openPanel === "media" && kind !== "brightness";
        if (!root.on || !root.armed || has)
            return;
        root.kind = kind;
        root.wanted = true;
        root.shown = true;
        stay.restart();
        if (loader.item)
            loader.item.hit();
    }
    function rearm() {
        root.armed = false;
        arming.restart();
    }

    Timer {
        id: arming
        interval: 1500
        running: true
        onTriggered: root.armed = true
    }
    Timer {
        id: stay
        interval: 1500
        onTriggered: root.shown = false
    }
    Timer {
        interval: 30000
        running: root.wanted && !root.shown
        onTriggered: root.wanted = false
    }

    Connections {
        target: Audio
        function onSinkNameChanged() {
            root.rearm();
        }
        function onVolumeChanged() {
            root.show("volume");
        }
        function onMutedChanged() {
            root.show("volume");
        }
        function onMicMutedChanged() {
            root.show("mic");
        }
    }
    Connections {
        target: Brightness
        function onValueChanged() {
            root.show("brightness");
        }
    }

    LazyLoader {
        id: loader
        active: root.wanted

        PanelWindow {
            id: win

            function hit() {
                plate.hit();
            }

            screen: ShellState.focusedScreen()
            visible: root.shown || win.lingering
            anchors {
                top: Settings.o.osdPlace === "top"
                bottom: Settings.o.osdPlace !== "top"
            }
            margins {
                top: 26
                bottom: 84
            }
            implicitWidth: (plate.implicitWidth + 40) * Theme.zoom
            implicitHeight: (plate.implicitHeight + 40) * Theme.zoom
            exclusiveZone: 0
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-osd"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            // Clicks go through.
            mask: Region {}

            // The window goes from here, a moment after the fade (PanelHost).
            property bool lingering: true
            Timer {
                id: leaving
                interval: Theme.t300 + 80
                onTriggered: win.lingering = root.shown
            }
            Connections {
                target: root
                function onShownChanged() {
                    win.lingering = true;
                    if (!root.shown)
                        leaving.restart();
                }
            }

            Scaled {
                OsdPlate {
                    id: plate
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 20 + (root.shown ? 0 : 8)
                    width: implicitWidth
                    height: implicitHeight
                    kind: root.kind
                    value: root.kind === "brightness" ? Brightness.value : root.kind === "mic" ? Audio.micVolume : Audio.volume
                    muted: root.kind === "mic" ? Audio.micMuted : root.kind === "volume" && Audio.muted
                    shown: root.shown
                    opacity: root.shown ? 1 : 0
                    Component.onCompleted: plate.hit()

                    Behavior on opacity {
                        NumberAnimation {
                            duration: root.shown ? Theme.t200 : Theme.t300
                            easing.type: Easing.OutCubic
                        }
                    }
                    Behavior on y {
                        NumberAnimation {
                            duration: root.shown ? Theme.t200 : Theme.t300
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }
}
