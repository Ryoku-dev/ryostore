pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

// Headless service for the LeetCode Summary bar glyph and panel.
// It asks bin/leetcode_summary.py for a compact JSON snapshot, keeps the last
// good result, and caches under pluginApi.stateDir so an outage still shows data.
Item {
    id: svc

    property var pluginApi
    readonly property var settings: pluginApi ? pluginApi.pluginSettings : null
    readonly property bool ready: !!(pluginApi && pluginApi.pluginDir && pluginApi.pluginDir.length > 0)

    function _str(key, fallback) {
        return settings && settings[key] !== undefined && String(settings[key]).length > 0
            ? String(settings[key]) : fallback;
    }
    function _int(key, fallback) {
        if (settings && settings[key] !== undefined) {
            var parsed = Number(settings[key]);
            return isFinite(parsed) ? parsed : fallback;
        }
        return fallback;
    }

    readonly property string username: svc._str("username", "").trim()
    readonly property int pollSeconds: Math.min(3600, Math.max(120, svc._int("pollSeconds", 600)))
    readonly property bool showCount: settings && settings.showCount !== undefined
        ? !!settings.showCount : true

    property var stats: ({})
    property bool loading: false
    property string errorText: ""
    property bool pendingRefresh: false
    property string pendingUsername: ""

    function commandPath() {
        return (pluginApi ? pluginApi.pluginDir : "") + "/bin/leetcode_summary.py";
    }

    function applyOutput(text) {
        var lines = String(text).split("\n").filter(function (line) { return line.trim().length > 0; });
        if (lines.length === 0) return false;
        try {
            var parsed = JSON.parse(lines[lines.length - 1]);
            if (typeof parsed !== "object" || parsed === null) return false;
            // A result for a username that was changed while this process ran
            // is obsolete; consume it but never let it replace the new account.
            if (parsed.username && parsed.username !== svc.username) return true;
            svc.stats = parsed;
            svc.errorText = parsed.live === false ? (parsed.error || "saved snapshot") : "";
            return true;
        } catch (e) {
            return false;
        }
    }

    function refresh() {
        if (!svc.ready || svc.username.length === 0) return;
        if (statusProc.running) {
            svc.pendingRefresh = true;
            return;
        }
        svc.pendingRefresh = false;
        svc.pendingUsername = svc.username;
        svc.loading = true;
        statusProc.command = ["/usr/bin/python3", "-u", svc.commandPath(), svc.username, String(pluginApi.stateDir || "")];
        statusProc.running = true;
    }

    function finishRefresh() {
        if (!svc.loading) return;
        svc.loading = false;
        if (svc.pendingRefresh) {
            svc.pendingRefresh = false;
            Qt.callLater(svc.refresh);
        }
    }

    Process {
        id: statusProc
        stdout: StdioCollector {
            id: summaryOut
            onStreamFinished: svc.applyOutput(text)
        }
        stderr: StdioCollector { id: summaryErr }
        onExited: {
            if (String(summaryErr.text).trim().length > 0) console.warn("LEETCODE_SUMMARY_ERR", summaryErr.text);
            if (!svc.applyOutput(summaryOut.text))
                svc.errorText = String(summaryErr.text).trim().slice(0, 80) || "stats unavailable";
            svc.finishRefresh();
        }
    }

    Timer {
        running: svc.loading
        interval: 25000
        repeat: false
        onTriggered: {
            if (svc.loading) {
                statusProc.running = false;
                svc.errorText = svc.errorText || "refresh timed out";
                // Drain a queued username change after the stalled process is
                // stopped; do not leave the new account empty until next poll.
                svc.finishRefresh();
            }
        }
    }

    Timer {
        running: svc.ready
        interval: svc.pollSeconds * 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: svc.refresh()
    }

    Component.onCompleted: if (svc.ready) svc.refresh()
    onReadyChanged: if (svc.ready) svc.refresh()
    onUsernameChanged: {
        if (!svc.ready) return;
        svc.stats = ({});
        svc.errorText = "";
        svc.pendingRefresh = true;
        svc.refresh();
    }
}
