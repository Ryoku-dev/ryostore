pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../common"

// What you see when you come back. The lock screen is another program, and it
// goes the instant the password is right; so at the first key typed there, a
// window with the very same picture is laid under it, and once the lock is
// really gone that copy breaks (WelcomeStage.qml). It is a picture over an
// already open desktop: it unlocks nothing and guards nothing. Clicks go
// through as soon as the pieces fly, and a click before that ends it.
Item {
    id: root

    readonly property bool allowed: Settings.o.lockBreak && Settings.o.motion && !ShellState.quiet && !ShellState.safe
    // "" | "warm" (drawn once, unseen) | "near" (laid under the lock) | "ok" (about to open) |
    // "show" (asked for) | "play"
    property string phase: ""
    property int pid: 0
    // The first time a graphics driver reads these shaders it thinks for
    // seconds. That is done once, soon after the first lock comes up, where
    // nobody waits for it.
    property bool warmed: false

    function end() {
        root.phase = "";
        root.pid = 0;
        // Taken away before it played, the picture would leave the whole
        // shell in the lock screen's colours.
        Theme.night = false;
        Qt.callLater(() => Theme.night = false);
        waiter.running = false;
        limit.stop();
    }
    function hear(text) {
        let m = null;
        try {
            m = JSON.parse(text);
        } catch (e) {
            return;
        }
        const pid = Math.floor(Number(m?.pid));
        // A lock in the other edition ends by itself: this would break the wrong picture.
        if (m?.edition && m.edition !== Theme.edition)
            return;
        // Only news: the file outlives the lock.
        if (!root.allowed || !(pid > 1) || !(Math.abs(Date.now() - Number(m.at)) < 4000) || root.phase === "play" || root.phase === "show")
            return;
        if (m.state === "here" && root.phase === "" && !root.warmed)
            early.restart();
        else if (m.state === "near" && (root.phase === "" || root.phase === "warm"))
            root.phase = "near";
        else if (m.state === "ok")
            root.phase = "ok";
        else
            return;
        root.pid = pid;
        waiter.running = true;
        if (root.phase === "ok")
            limit.restart();
    }

    onAllowedChanged: if (!root.allowed)
        root.end()

    FileView {
        id: news
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/sparkfrost/lock.json"
        watchChanges: true
        printErrors: false
        onFileChanged: news.reload()
        onLoaded: root.hear(news.text())
    }
    // Until the lock's program has ended.
    Process {
        id: waiter
        command: ["sh", "-c", 'while kill -0 "$1" 2>/dev/null; do sleep 0.03; done', "sh", String(root.pid)]
        onExited: {
            if (root.phase === "ok")
                root.phase = "play";
            else if (root.phase === "near" || root.phase === "warm")
                root.end();
        }
    }
    // Once the lock has had its own first moments.
    Timer {
        id: early
        interval: 1200
        onTriggered: if (root.phase === "" && waiter.running)
            root.phase = "warm"
    }
    // The lock did not go after all (Ryoku took the unlocking back), or
    // something held the pieces up: the picture never stays.
    Timer {
        id: limit
        interval: 3000
        onTriggered: root.end()
    }
    Timer {
        interval: 9000
        running: root.phase === "play"
        onTriggered: root.end()
    }
    Connections {
        target: ShellState
        function onWelcomeShowChanged() {
            if (root.phase === "" && Settings.o.motion) {
                root.phase = "show";
                beat.restart();
            }
        }
    }
    // Asked for from Settings: a moment to see it whole first.
    Timer {
        id: beat
        interval: 700
        onTriggered: if (root.phase === "show")
            root.phase = "play"
    }
    onPhaseChanged: if (root.phase === "play")
        limit.stop()

    LazyLoader {
        active: root.phase !== ""

        Variants {
            model: Quickshell.screens

            PanelWindow {
                id: win
                required property var modelData

                screen: win.modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                WlrLayershell.namespace: "sparkfrost_welcome"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: stage.open ? nothing : null

                Region {
                    id: nothing
                }
                WelcomeStage {
                    id: stage
                    anchors.fill: parent
                    soon: root.phase === "ok" || root.phase === "show"
                    play: root.phase === "play"
                    onDrawn: {
                        root.warmed = true;
                        if (root.phase === "warm")
                            root.end();
                    }
                    onDone: root.end()
                }
                TapHandler {
                    enabled: root.phase === "play"
                    onTapped: root.end()
                }
            }
        }
    }
}
