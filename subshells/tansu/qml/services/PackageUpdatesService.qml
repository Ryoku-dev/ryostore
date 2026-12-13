pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Ryoku adapter for upstream's PackageUpdatesService: the bar's update badge
// counts what Ryoku's daemon found (Ryoku.Updates: Ryoku's own channel, and the
// system's packages when Hub asks for those too), instead of checkupdates / paru /
// yay. Ryoku checks on its own schedule and notifies about updates itself; the
// update runs from Hub's Updates page, the one place that owns the run.
//
//   repoCount, aurCount, total   what is waiting (system packages count as repo)
//   packages                     what Ryoku lists as waiting
//   status                       "idle" | "checking" | "ok"
//   nudging                      total >= the "updates.nudgeAt" setting
//
//   qs ipc call tansu-updates refresh | get | run
Singleton {
    id: root

    readonly property int repoCount: Ryoku.Updates.pending
    readonly property int aurCount: 0
    readonly property int total: root.repoCount + root.aurCount
    readonly property var packages: Ryoku.Updates.packages.map(p => typeof p === "string" ? p : String(p.name || p.package || ""))
        .filter(s => s !== "")

    // Nothing heard from the daemon yet: "idle". A check asked for here: "checking"
    // until the daemon's next answer.
    readonly property bool heard: Object.keys(Ryoku.Updates.frame || {}).length > 0
    property bool checking: false
    readonly property string status: root.checking ? "checking" : (root.heard ? "ok" : "idle")
    property double checkedAt: 0

    // Only shown while the bar's updates module is switched on (Settings -> Bar ->
    // Modules, off by default).
    readonly property bool enabled: SettingsService.flag("bar.updates")

    readonly property int nudgeAt: SettingsService.get("updates.nudgeAt")
    readonly property bool nudging: root.nudgeAt > 0 && root.total >= root.nudgeAt

    // True when the current look was asked for by somebody (right-click, ipc).
    property bool manual: false

    // The badge shows while a check somebody asked for runs, and until Ryoku's
    // first answer.
    readonly property bool loadingBadge: root.status === "idle" || (root.checking && root.manual)

    // The update runs from Hub, so nothing runs here.
    readonly property bool upgrading: false

    // `byUser` is true for a look somebody asked for.
    function refresh(byUser) {
        root.manual = byUser === true
        root.checking = true
        checkGiveUp.restart()
        Ryoku.Updates.check()
    }

    Connections {
        target: Ryoku.Updates
        function onFrameChanged() {
            root.checking = false
            root.manual = false
            root.checkedAt = Date.now()
            checkGiveUp.stop()
        }
    }

    // A check that brings nothing new may leave the frame as it was: stop the
    // spinner after a while either way.
    Timer {
        id: checkGiveUp
        interval: 30000
        onTriggered: {
            root.checking = false
            root.manual = false
        }
    }

    // "3 updates" for the tag and the Settings page.
    readonly property string breakdown: {
        if (root.status === "idle" || (root.checking && root.checkedAt === 0))
            return "checking…"
        if (root.total === 0)
            return "up to date"
        return root.total + (root.total === 1 ? " update" : " updates")
    }

    function runUpdate() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"])
    }

    IpcHandler {
        target: "tansu-updates"

        function refresh(): void {
            root.refresh(true)
        }

        function run(): void {
            root.runUpdate()
        }

        function get(): string {
            return root.status + " total=" + root.total + " (" + root.breakdown + ")"
        }
    }
}
