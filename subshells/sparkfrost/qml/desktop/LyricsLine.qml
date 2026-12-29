pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The line sung now, at the foot of one screen, on the desktop or over the
// windows (Settings → Sound → Lyrics). Clicks go through it. It is there only
// while a song with timed words plays, and not under a full-screen window or
// in game mode.
Scope {
    id: root

    readonly property bool wished: Settings.o.lyrics && Settings.o.lyricsLine !== "off" && Lyrics.on
    property var screenAt: null
    readonly property bool watching: root.wished && Media.playing && !ShellState.coveredOutputs.includes(root.screenAt?.name ?? "")
    onWatchingChanged: root.mind()
    Component.onCompleted: root.mind()
    Component.onDestruction: Lyrics.hold(root, false)
    function mind() {
        if (!root.screenAt || !Array.from(Quickshell.screens).includes(root.screenAt))
            root.screenAt = ShellState.focusedScreen();
        Lyrics.hold(root, root.watching);
    }
    Connections {
        target: Media
        // A new song comes up where you are.
        function onTrackSerialChanged() {
            if (root.wished)
                root.screenAt = ShellState.focusedScreen();
        }
    }
    Connections {
        target: Quickshell
        function onScreensChanged() {
            root.mind();
        }
    }

    readonly property bool singing: root.watching && Lyrics.state === "synced"
    // Kept a little while between songs, and always let go from a timer.
    property bool kept: false
    onSingingChanged: {
        if (root.singing) {
            letGo.stop();
            root.kept = true;
        } else {
            letGo.restart();
        }
    }
    Timer {
        id: letGo
        interval: 5000
        onTriggered: root.kept = false
    }

    LazyLoader {
        active: root.kept

        PanelWindow {
            id: win

            screen: root.screenAt ?? ShellState.focusedScreen()
            anchors {
                bottom: true
                left: true
                right: true
            }
            implicitHeight: Math.round((Settings.o.lyricsSize * 3 + 90) * Theme.zoom)
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-lyrics"
            WlrLayershell.layer: Settings.o.lyricsLine === "top" ? WlrLayer.Top : WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}

            Scaled {
                id: room

                LyricsStage {
                    anchors.fill: parent
                    singing: root.singing
                }
            }
        }
    }
}
