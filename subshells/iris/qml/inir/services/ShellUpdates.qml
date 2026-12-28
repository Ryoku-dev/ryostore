pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common
import shell.services as Ryoku

// Upstream's shell updater (a git checkout pulling itself), in its API, reporting Ryoku's updater instead: Shima
// ships inside Ryoku, so the version that matters is Ryoku's. Ryoku.Updates streams the daemon's `updates` topic
// (`ryoku status --json`: channel, installed and latest release, pending changes); `ryoku update --gui`, the run
// Ryoku Settings drives, publishes its phase to $XDG_RUNTIME_DIR/ryoku-update.json, read here only when it changes.
// Updating opens Ryoku Settings › Updates, where Ryoku's own run asks for authorisation and shows its steps.
Singleton {
    id: root

    readonly property bool available: true
    readonly property bool enabled: Config.options?.shellUpdates?.enabled ?? true
    readonly property bool hasUpdate: root.enabled && Ryoku.Updates.ryokuAvailable
    // Ryoku counts packages, not commits: at 0 every surface says that an update is ready.
    readonly property int commitsBehind: 0
    readonly property int commitsAhead: 0
    // Ryoku's channels only move forward; there is no local history to diverge from.
    readonly property bool repoDiverged: false
    readonly property string repoRelation: root.hasUpdate ? "behind" : "current"

    // Names before bare versions: a named release reads "Onogoro 2.1", a checkout its commit.
    readonly property string localVersion: [Ryoku.Updates.installedName, Ryoku.Updates.installed].filter(s => s.length > 0).join(" ")
    readonly property string remoteVersion: root.hasUpdate
        ? [Ryoku.Updates.latestName, Ryoku.Updates.latest].filter(s => s.length > 0).join(" ") : ""
    readonly property string localCommit: String(Ryoku.Updates.frame.installedVersion ?? "")
    readonly property string remoteCommit: String(Ryoku.Updates.frame.latestVersion ?? "")
    readonly property string currentBranch: Ryoku.Updates.channel
    readonly property bool isNonMainBranch: root.currentBranch.length > 0 && root.currentBranch !== "stable"

    // "<commit>|<subject>" lines, newest first, as upstream's `git log` gave them.
    readonly property string commitLog: Array.from(Ryoku.Updates.commits ?? [])
        .map(change => `${String(change?.new ?? "")}|${String(change?.name ?? "")}`).join("\n")
    readonly property string latestMessage: String((Ryoku.Updates.commits ?? [])[0]?.name ?? "") || Ryoku.Updates.notificationSummary

    // Ryoku's update run, as Ryoku Settings publishes it.
    property string runPhase: "idle"
    readonly property bool isUpdating: ["running", "prompt", "auth"].includes(root.runPhase)
    readonly property bool isChecking: false
    readonly property bool selfUpdateSupported: true
    readonly property bool managedExternally: false

    readonly property string dismissedCommit: Config.options?.shellUpdates?.dismissedCommit ?? ""
    readonly property bool isDismissed: root.dismissedCommit.length > 0 && root.dismissedCommit === root.remoteCommit
    readonly property bool showUpdate: root.hasUpdate && !root.isDismissed && !root.isUpdating

    // The Material family's update overlay; iRiS takes it over as its update card.
    property bool overlayOpen: false
    function openOverlay(): void { root.overlayOpen = true }
    function closeOverlay(): void { root.overlayOpen = false }

    // What upstream reads from its git checkout. Ryoku's updater owns the files, the log and the steps, and its
    // Settings page shows them, so these stay empty.
    readonly property string installedCommit: root.localCommit
    readonly property string installedDate: ""
    readonly property string remoteChangelog: ""
    readonly property string recentLocalLog: ""
    readonly property var localModifications: []
    readonly property string localModificationsError: ""
    readonly property string lastError: ""
    readonly property int updateStep: 0
    readonly property int updateTotalSteps: 0
    readonly property string updateStepMessage: ""
    readonly property bool isFetchingDetails: false
    readonly property bool waitingForNetwork: false
    readonly property bool initialAvailabilityChecked: true
    readonly property string unavailableTitle: Translation.tr("Updates come from Ryoku")
    readonly property string unavailableMessage: Translation.tr("Shima is updated by Ryoku and RyoStore.")
    readonly property string unavailableHint: Translation.tr("Open Ryoku Settings to update.")
    function fetchDetails(): void {}
    function getDiagnostics(): string {
        return JSON.stringify({ channel: root.currentBranch, installed: root.localVersion, latest: root.remoteVersion,
            pending: Ryoku.Updates.ryokuPending, phase: root.runPhase })
    }

    function check(): void { Ryoku.Updates.check() }
    // Ryoku's update runs from Ryoku Settings, which authorises it and shows each step.
    function performUpdate(): void {
        root.closeOverlay()
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"])
    }
    function dismiss(): void {
        Config.setNestedValues({
            "shellUpdates.dismissedCommit": root.remoteCommit,
            "shellUpdates.dismissedAt": Date.now()
        })
        root.closeOverlay()
    }
    function undismiss(): void {
        Config.setNestedValue("shellUpdates.dismissedCommit", "")
    }

    FileView {
        path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ryoku-update.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { root.runPhase = String(JSON.parse(text() || "{}").phase ?? "idle") }
            catch (e) { root.runPhase = "idle" }
        }
        onLoadFailed: root.runPhase = "idle"
    }

    /// Ryoku's updates, as this shell shows them.
    IpcHandler {
        target: "shellUpdate"
        /// Open the update overlay
        function open(): void { root.openOverlay() }
        /// Close the update overlay
        function close(): void { root.closeOverlay() }
        /// Check for updates now
        function check(): void { root.check() }
    }
}
