pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../../"

// Ryoku: upstream's first-launch flow, run once after the complete Python subshell is
// first applied (Scene.qml calls checkFirstLaunch). scripts/first_launch.sh is not
// shipped: its flag file lives in the item's state dir and is read here once, and its
// random pick from the wallpaper folder is left out because the wallpaper the user
// already has is Ryogami's. The splash (serp/Start.qml) loads only while it plays and
// its Loader is released when it finishes, so nothing stays loaded afterwards.
Item {
    id: root

    readonly property string flagPath: Caching.stateDir + "/first_launch.done"

    property bool isFirstLaunch: false
    property bool executed: false
    property string pendingStartQml: ""

    signal firstLaunchStarted()
    signal firstLaunchSkipped()
    signal startAnimations()
    signal firstLaunchFinished()

    Timer {
        id: startupDelayTimer
        interval: 350
        repeat: false
        onTriggered: {
            flagFile.path = root.flagPath;
        }
    }

    Timer {
        id: launchStageTimer
        interval: 850
        repeat: false
        onTriggered: {
            root.firstLaunchStarted();
            root.startAnimations();

            if (root.pendingStartQml.length > 0) {
                startLoader.source = "file://" + root.pendingStartQml;
            } else {
                startLoader.source = Qt.resolvedUrl("../../serp/Start.qml");
            }
            startLoader.active = true;
        }
    }

    IpcHandler {
        target: "python-firstlaunch"

        function trigger(): bool {
            root.runSetup("", "");
            return true;
        }

        function reset(): bool {
            Quickshell.execDetached(["rm", "-f", "--", root.flagPath]);
            root.executed = false;
            root.isFirstLaunch = false;
            return true;
        }
    }

    function checkFirstLaunch() {
        if (executed) return;
        executed = true;
        startupDelayTimer.start();
    }

    function markDone() {
        Quickshell.execDetached(["bash", "-c", "mkdir -p \"$(dirname \"$1\")\" && : > \"$1\"", "_", root.flagPath]);
    }

    function runSetup(customWp, startQml) {
        root.isFirstLaunch = true;
        root.pendingStartQml = startQml || "";

        let wp = (customWp || "").trim();
        if (wp.startsWith("file://")) {
            wp = wp.substring(7).trim();
        }

        // Ryoku: Ryoku derives the palette from the wallpaper itself (no Matugen call).
        if (wp.length > 0) {
            Wallpaper.setWallpaper("all", wp, "fade");
            launchStageTimer.interval = 900;
        } else {
            launchStageTimer.interval = 100;
        }

        launchStageTimer.start();
    }

    // Ryoku: the flag file is read once; a missing file is the first launch.
    FileView {
        id: flagFile
        printErrors: false
        onLoaded: {
            flagFile.path = "";
            root.firstLaunchSkipped();
        }
        onLoadFailed: {
            flagFile.path = "";
            root.markDone();
            root.runSetup("", "");
        }
    }

    Loader {
        id: startLoader
        active: false
        onLoaded: {
            if (item && typeof item.start === "function") {
                item.start();
            } else if (item && typeof item.play === "function") {
                item.play();
            }
        }
    }

    // Ryoku: the settings window's Welcome tab opens through ShellRouter, as
    // upstream's `qs_manager.sh open settings welcome` does.
    Connections {
        target: startLoader.item
        ignoreUnknownSignals: true
        function onFinished() {
            startLoader.active = false;
            startLoader.source = "";
            ShellRouter.open("guide", "welcome");
            root.firstLaunchFinished();
        }
        function onClosed() {
            startLoader.active = false;
            startLoader.source = "";
            ShellRouter.open("guide", "welcome");
            root.firstLaunchFinished();
        }
    }
}
