pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../"

// Ryoku: upstream's release-notes window, for this item's own releases. `release` is
// the Python version whose notes whatsnew/ReleaseNotes.qml lists; the installed
// version is the one Ryoku's shell index reports for the item. scripts/whats_new.sh
// is not shipped: its seen-file lives in the item's state dir and is read here once
// per check, and the previous version shown is the release whose notes were seen
// last. Nothing is fetched from the network. The window opens after an update to a
// release with notes (once), from Settings › About, or over IPC.
Item {
    id: root

    readonly property string release: "1.5.0"

    readonly property string seenPath: Caching.stateDir + "/whats_new.seen"
    readonly property string installedVersion: {
        let item = Ryoku.Shells.item("python");
        return String((item && item.version) || root.release).replace(/^v/, "");
    }

    property bool isOpen: false
    property string previousVersion: ""
    property string currentVersion: root.release
    property bool _forceOpen: false
    property bool dryRun: false

    function show(previous, current) {
        root.dryRun = false;
        root.open(previous, current);
    }

    function open(previous, current) {
        root.previousVersion = previous || "";
        root.currentVersion = current || root.release;
        root.isOpen = true;
    }

    function dismiss() {
        if (!root.isOpen) return;
        root.isOpen = false;
        if (!root.dryRun) root.markSeen();
        root.dryRun = false;
    }

    function markSeen() {
        Quickshell.execDetached(["bash", "-c", "mkdir -p \"$(dirname \"$1\")\" && printf '%s\\n' \"$2\" > \"$1\"",
            "_", root.seenPath, root.release]);
    }

    function check(force) {
        root._forceOpen = force;
        seenFile.path = "";
        seenFile.path = root.seenPath;
    }

    // Ryoku: whats_new.sh's version_at_least (sort -V on dotted numbers).
    function versionAtLeast(version, minimum) {
        let a = String(version || "").split(".").map(n => parseInt(n, 10) || 0);
        let b = String(minimum || "").split(".").map(n => parseInt(n, 10) || 0);
        for (let i = 0; i < Math.max(a.length, b.length); i++) {
            let x = a[i] || 0;
            let y = b[i] || 0;
            if (x !== y) return x > y;
        }
        return true;
    }

    // Ryoku: whats_new.sh --check: SHOW when the seen release is not this one and the
    // installed item is at least this release.
    function decide(seen) {
        let installed = root.installedVersion;
        let previous = seen === installed ? "" : seen;
        if (root._forceOpen) {
            root.show(previous, installed);
        } else if (seen !== root.release && installed !== "" && root.versionAtLeast(installed, root.release)) {
            showDelayTimer.previous = previous;
            showDelayTimer.current = installed;
            showDelayTimer.start();
        }
    }

    Connections {
        target: FirstLaunch
        function onFirstLaunchStarted() {
            root.markSeen();
        }
        function onFirstLaunchSkipped() {
            root.check(false);
        }
    }

    Timer {
        id: showDelayTimer
        property string previous: ""
        property string current: ""
        interval: 1200
        repeat: false
        onTriggered: root.show(previous, current)
    }

    FileView {
        id: seenFile
        printErrors: false
        onLoaded: {
            let seen = text().trim();
            seenFile.path = "";
            root.decide(seen);
        }
        onLoadFailed: {
            seenFile.path = "";
            root.decide("");
        }
    }

    IpcHandler {
        target: "python-whatsnew"

        function open(): bool {
            root.check(true);
            return true;
        }

        function preview(from: string, to: string): bool {
            root.show(from, to);
            return true;
        }

        function dryRun(): bool {
            root.dryRun = true;
            root.open(root.previousVersion, root.release);
            return true;
        }

        function reset(): bool {
            Quickshell.execDetached(["rm", "-f", "--", root.seenPath]);
            return true;
        }
    }
}
