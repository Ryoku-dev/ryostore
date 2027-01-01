pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"
import "../dock"

// The player over everything (Settings → On screen → Player), a full-screen
// game too: from the edge of the screen in focus runs ink that becomes a piece
// of the dock's plate, or a record rolls out over the ice as it freezes, and
// goes by itself: as ink again, or the ice breaks. Called by its key it takes
// the keyboard until it goes (MiniPlayer.hands), else only its card takes the
// pointer.
Scope {
    id: root

    readonly property bool out: MiniPlayer.out
    property bool wanted: false
    property var screenAt: null
    onOutChanged: {
        if (root.out) {
            if (!root.wanted || !loader.item?.there)
                root.screenAt = ShellState.focusedScreen();
            root.wanted = true;
            rest.stop();
        } else {
            rest.restart();
        }
    }
    // Another page came up and wants the keys.
    Connections {
        target: ShellState
        function onFronted() {
            MiniPlayer.hands = false;
        }
    }
    // Its screen was taken away.
    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (!root.screenAt || Array.from(Quickshell.screens).includes(root.screenAt))
                return;
            MiniPlayer.hide();
            root.screenAt = null;
        }
    }
    // Kept ready for a while, then its memory goes back.
    Timer {
        id: rest
        interval: 45000
        onTriggered: root.wanted = root.out
    }

    LazyLoader {
        id: loader
        active: root.wanted && MiniPlayer.on

        PanelWindow {
            id: win

            readonly property bool left: Settings.o.mpSide === "left"
            readonly property bool there: root.out || way.moving
            // The ice reaches the edge of the screen; the plate stands off it
            // like the dock.
            readonly property real gap: Theme.ryoku ? 14 : 0

            // A narrow screen, or one set on its side, has it smaller.
            readonly property real zoom: Theme.zoom * Math.min(1, (win.screen?.width ?? 1920) / Math.max(1, (card.width + win.gap + 40) * Theme.zoom))

            screen: root.screenAt ?? ShellState.focusedScreen()
            visible: win.there || win.lingering
            property bool lingering: false
            // The window goes from a timer, never from the last step of what
            // moves in it.
            onThereChanged: {
                win.lingering = true;
                linger.restart();
            }
            Timer {
                id: linger
                interval: 80
                onTriggered: win.lingering = win.there
            }
            anchors {
                top: true
                left: win.left
                right: !win.left
            }
            margins.top: Math.round((win.screen?.height ?? 1080) * 0.16)
            implicitWidth: Math.round((card.width + win.gap + 40) * win.zoom)
            implicitHeight: Math.round((card.height + 68) * win.zoom)
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-player"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.out && !Pages.free && (MiniPlayer.hands || Pages.feeling) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region {
                x: Math.floor(card.x * win.zoom)
                y: Math.floor(card.y * win.zoom)
                width: root.out ? Math.ceil(card.width * win.zoom) : 0
                height: root.out ? Math.ceil(card.height * win.zoom) : 0
            }

            Scaled {
                id: room
                zoom: win.zoom
                focus: true
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_F35) {
                        Pages.felt(e.modifiers);
                        return;
                    }
                    // With others held it is somebody's shortcut; held down,
                    // only the volume goes on.
                    const mods = e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier);
                    e.accepted = !mods && (e.isAutoRepeat && e.key !== Qt.Key_Up && e.key !== Qt.Key_Down || MiniPlayer.key(e.key));
                }
                Binding {
                    target: Pages
                    property: "seat"
                    value: win.visible && room.Window.active
                }

                Loader {
                    active: way.moving && (way.leaving || Theme.ryoku)
                    sourceComponent: DockFall {
                        face: card
                        edge: win.left ? "left" : "right"
                        gap: win.gap
                        come: way.leaving ? 1 : way.come
                        go: way.go
                        leaving: way.leaving ? 1 : 0
                        seed: way.seed
                        at: card.height / 2
                    }
                }
                PlayerCard {
                    id: card
                    x: win.left ? win.gap : room.width - width - win.gap
                    y: 34
                    visible: win.there
                    out: root.out
                    atLeft: win.left
                    come: way.moving && !way.leaving ? way.come : 1
                    HoverHandler {
                        onHoveredChanged: MiniPlayer.held = hovered && root.out
                    }
                }
            }
            Component.onDestruction: MiniPlayer.held = false

            // Its way in and out, in a game as well: a second, and then nothing
            // moves but the thread, once a second.
            QtObject {
                id: way
                readonly property bool can: Theme.k > 0 && GraphicsInfo.api !== GraphicsInfo.Software
                property real come: 0
                property real go: 0
                property bool leaving: false
                property bool moving: false
                property real seed: 0
            }
            function turn() {
                if (!way.can)
                    return;
                if (!way.moving) {
                    way.leaving = !root.out;
                    way.seed = Math.floor(Math.random() * 60);
                    way.come = way.leaving ? 1 : 0;
                    way.go = 0;
                    way.moving = true;
                }
                run.stop();
                const to = way.leaving ? (root.out ? 0 : 1) : (root.out ? 1 : 0);
                run.property = way.leaving ? "go" : "come";
                run.to = to;
                run.easing.type = Easing.Linear;
                run.duration = Math.max(1, Math.round((way.leaving ? 700 : 1150) * Theme.k * Math.abs(to - (way.leaving ? way.go : way.come))));
                run.start();
            }
            Component.onCompleted: win.turn()
            Connections {
                target: root
                function onOutChanged() {
                    win.turn();
                }
            }
            NumberAnimation {
                id: run
                target: way
                onFinished: way.moving = false
            }
        }
    }
}
