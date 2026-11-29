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

    readonly property string username: svc._str("username", "MANISHX01")
    readonly property int pollSeconds: Math.min(3600, Math.max(60, svc._int("pollSeconds", 600)))
    readonly property bool showCount: settings && settings.showCount !== undefined
        ? !!settings.showCount : true

    property var stats: ({})
    property bool loading: false
    property string errorText: ""

    function commandPath() {
        return (pluginApi ? pluginApi.pluginDir : "") + "/bin/leetcode_summary.py";
    }

    function applyOutput(text) {
        var lines = String(text).split("\n").filter(function (line) { return line.trim().length > 0; });
        if (lines.length === 0) return false;
        try {
            var parsed = JSON.parse(lines[lines.length - 1]);
            if (typeof parsed !== "object" || parsed === null) return false;
            svc.stats = parsed;
            svc.errorText = parsed.live === false ? (parsed.error || "saved snapshot") : "";
            return true;
        } catch (e) {
            return false;
        }
    }

    function refresh() {
        if (!svc.ready || statusProc.running) return;
        svc.loading = true;
        statusProc.command = ["/usr/bin/python3", "-u", svc.commandPath(), svc.username, String(pluginApi.stateDir || "")];
        statusProc.running = true;
    }

    Process {
        id: statusProc
        stdout: StdioCollector {
            id: summaryOut
            onStreamFinished: if (svc.applyOutput(text)) svc.loading = false
        }
        stderr: StdioCollector { id: summaryErr }
        onExited: {
            svc.loading = false;
            if (String(summaryErr.text).trim().length > 0) console.warn("LEETCODE_SUMMARY_ERR", summaryErr.text);
            if (!svc.applyOutput(summaryOut.text))
                svc.errorText = String(summaryErr.text).trim().slice(0, 80) || "stats unavailable";
        }
    }

    Timer {
        running: svc.loading
        interval: 25000
        repeat: false
        onTriggered: {
            if (svc.loading) {
                statusProc.running = false;
                svc.loading = false;
                svc.errorText = svc.errorText || "refresh timed out";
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
}
