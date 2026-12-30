pragma Singleton
import QtQuick
import "."

// Ryoku adapter for upstream services/ShellHealth.qml. Upstream watches its own
// resident services (settings, idle, compositor backends, wallpaper renderer,
// Cava, memory supervisor), retries them and writes a report with notify-send.
// In Ryoku the idle policy, renderers, Cava and process supervision are Ryoku's
// and report through Ryoku itself, so this watches what the item still owns:
// its preferences, the Wm facade and the wallpaper picker. The Bugs pill and
// the logo tint behave as upstream's after the same 60 s grace; retrying
// reloads the failing stores. Nothing is written or sent.
QtObject {
    id: root

    readonly property bool active: AppState.shellBackend === "hikai"
    property bool graceElapsed: false
    property int retryAttempts: 0
    property double degradedSinceMs: 0
    property double lastCheckedAtMs: 0

    readonly property var issues: {
        if (!active) return []
        var list = []
        if (!ShellSettingsStore.ready || ShellSettingsStore.error !== "")
            list.push({id: "shellSettings", label: "Shell Settings", severity: "error",
                detail: ShellSettingsStore.error || "Shell preferences failed to load (" + Env.settingsFile + ")."})
        if (!WM.supported)
            list.push({id: "wm", label: "Window Manager", severity: "error",
                detail: "Ryoku's window manager service is not ready. Workspaces and titles are degraded."})
        if (!WallpaperSettingsStore.ready || WallpaperSettingsStore.error !== "" || WallpaperService.error !== "")
            list.push({id: "wallpaper", label: "Wallpaper", severity: "error",
                detail: WallpaperService.error || WallpaperSettingsStore.error || "Wallpaper settings failed to load."})
        return list
    }

    readonly property int issueCount: (issues || []).length
    readonly property bool hasIssues: active && issueCount > 0
    readonly property bool degraded: hasIssues && graceElapsed
    readonly property bool showIndicator: degraded
    // Upstream's advisory is for LabWC, which Ryoku does not run.
    readonly property bool hasAdvisory: false
    readonly property string advisoryTitle: ""
    readonly property string advisoryDetail: ""
    readonly property string faultSignature: (issues || []).map(item => item.id + ":" + item.detail).join("|")

    function retryFailingServices() {
        lastCheckedAtMs = Date.now()
        retryAttempts += 1
        for (var i = 0; i < issues.length; i++) {
            var id = issues[i].id
            if (id === "shellSettings" && !ShellSettingsStore.loading && !ShellSettingsStore.saving) ShellSettingsStore.reload()
            else if (id === "wallpaper" && !WallpaperSettingsStore.loading && !WallpaperSettingsStore.saving) WallpaperSettingsStore.reload()
        }
    }

    function retryNow() {
        if (!active) return "error:inactive"
        retryAttempts = 0
        retryFailingServices()
        return "ok"
    }

    function status() {
        return JSON.stringify({active: active, checking: hasIssues && !graceElapsed, degraded: degraded,
            issueCount: issueCount, issues: issues, retryAttempts: retryAttempts,
            degradedSinceMs: degradedSinceMs, lastCheckedAtMs: lastCheckedAtMs})
    }

    onHasIssuesChanged: {
        if (hasIssues) graceTimer.restart()
        else {
            graceTimer.stop()
            graceElapsed = false
            retryAttempts = 0
            degradedSinceMs = 0
        }
    }

    // One-shot: a problem that outlasts the grace period shows the Bugs pill.
    property Timer graceTimer: Timer {
        interval: 60000
        repeat: false
        running: root.hasIssues
        onTriggered: {
            if (!root.hasIssues) return
            root.retryFailingServices()
            root.graceElapsed = true
            root.degradedSinceMs = Date.now()
        }
    }
}
