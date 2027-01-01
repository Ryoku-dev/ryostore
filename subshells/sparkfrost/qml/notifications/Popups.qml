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

    // It goes once the last card has left, never from inside that card's own
    // leaving; and should a card not finish, it goes all the same: nothing
    // unseen may lie over the screen and take its clicks.
    readonly property int cards: loader.item?.cards ?? 0
    Timer {
        interval: root.cards > 0 ? 4000 : 400
        running: root.wanted && root.waiting === 0
        onTriggered: root.wanted = false
    }

    LazyLoader {
        id: loader
        active: root.wanted && root.screen !== null

        PanelWindow {
            id: win

            readonly property int cards: list.count
            // An open panel keeps its place: the cards stand beside it, or
            // across from it when there is no room beside it.
            readonly property int room: list.width + 2 * 14
            readonly property var span: ShellState.panelOpen && ShellState.panelScreen === win.screen ? ShellState.panelSpan : null
            readonly property var place: {
                const want = Settings.o.popSide, s = win.span;
                const free = {
                    side: want,
                    off: 0
                };
                if (!s)
                    return free;
                const need = win.room, right = s.of - s.to, mid = (s.of - need) / 2;
                const covered = want === "right" ? right < need : want === "left" ? s.from < need : s.from < mid + need && s.to > mid;
                if (!covered)
                    return free;
                const wide = Math.max(right, s.from);
                if (wide < need)
                    return free;
                // Its own side when that has room, else the wider one.
                const at = want === "left" ? "left" : "right";
                if ((at === "right" ? right : s.from) >= need)
                    return {
                        side: at,
                        off: 0
                    };
                return {
                    side: at,
                    off: at === "right" ? s.of - s.from : s.to
                };
            }
            readonly property string side: win.place.side

            screen: root.screen
            anchors {
                top: true
                right: win.side === "right"
                left: win.side === "left"
            }
            margins {
                right: win.side === "right" ? win.place.off * Theme.zoom : 0
                left: win.side === "left" ? win.place.off * Theme.zoom : 0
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
                }
            }
        }
    }
}
