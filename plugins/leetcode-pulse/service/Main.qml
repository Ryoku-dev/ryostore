pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import Ryoku.PluginKit.Singletons

// Headless service for the LeetCode Pulse desktop tile.
// It asks bin/leetcode_pulse.py for a compact JSON snapshot, keeps the last good
// result, and caches under pluginApi.stateDir so an API outage still shows data.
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
        return settings && settings[key] !== undefined ? Number(settings[key]) : fallback;
    }

    readonly property string username: svc._str("username", "MANISHX01")
    readonly property int pollSeconds: Math.max(60, svc._int("pollSeconds", 600))

    property var stats: ({})
    property bool loading: false
    property string errorText: ""

    function commandPath() {
        return (pluginApi ? pluginApi.pluginDir : "") + "/bin/leetcode_pulse.py";
    }

    function applyOutput(text) {
        var lines = String(text).split("\n").filter(function (line) { return line.trim().length > 0; });
        if (lines.length === 0) return false;
        try {
            var parsed = JSON.parse(lines[lines.length - 1]);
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
            id: pulseOut
            onStreamFinished: {
                if (svc.applyOutput(text)) svc.loading = false;
            }
        }
        stderr: StdioCollector { id: pulseErr }
        onExited: {
            svc.loading = false;
            if (String(pulseErr.text).trim().length > 0) console.warn("LEETCODE_PULSE_ERR", pulseErr.text);
            if (!svc.applyOutput(pulseOut.text))
                svc.errorText = String(pulseErr.text).trim().slice(0, 80) || "stats unavailable";
        }
    }

    // A stuck process never leaves the tile claiming to sync forever.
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
