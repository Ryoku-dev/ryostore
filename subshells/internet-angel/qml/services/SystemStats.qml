/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: stats

    property int cpuPercent: 4
    property int memPercent: 32
    property int diskPercent: 45
    property int batteryPercent: 100
    property bool batteryCharging: false
    property bool hasBattery: false
    property string uptimeStr: "00:01"
    property int cpuDelta: 0
    property int memDelta: 0

    property var cpuHistory: [0.04, 0.05, 0.04, 0.06, 0.05, 0.04, 0.08, 0.05, 0.04, 0.05]
    property var memHistory: [0.32, 0.32, 0.33, 0.32, 0.33, 0.33, 0.32, 0.32, 0.33, 0.32]
    property var diskHistory: [0.45, 0.45, 0.45, 0.45, 0.45, 0.45, 0.45, 0.45, 0.45, 0.45]

    property real _prevIdle: 0
    property real _prevTotal: 0

    function _pushSample(arr, v) {
        var next = arr.slice(0);
        next.push(Math.max(0, Math.min(1, v)));
        while (next.length > 26) next.shift();
        return next;
    }

    property int activeClients: 0
    readonly property bool _pollingNeeded: activeClients > 0 || Runtime.taskManagerOpen || Runtime.webcamOpen || Runtime.controlCenterOpen

    Component.onCompleted: {
        if (!_probeProc.running) _probeProc.running = true;
    }

    readonly property Timer _timer: Timer {
        interval: 2500
        repeat: true
        running: stats._pollingNeeded
        triggeredOnStart: true
        onTriggered: {
            if (!_probeProc.running) _probeProc.running = true;
        }
    }

    readonly property Process _probeProc: Process {
        command: [
            "sh", "-c",
            "head -n1 /proc/stat; "
            + "awk '/MemTotal|MemAvailable/{print $1,$2}' /proc/meminfo; "
            + "cut -d' ' -f1 /proc/uptime; "
            + "df -P / | awk 'NR==2{gsub(\"%\",\"\",$5); print \"DISK\",$5}'; "
            + "for b in /sys/class/power_supply/BAT*; do "
            + "  if [ -r \"$b/capacity\" ]; then "
            + "    echo \"BAT $(cat \"$b/capacity\") $(cat \"$b/status\" 2>/dev/null)\"; break; "
            + "  fi; "
            + "done"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = (this.text || "").split("\n");
                var memTotal = 0, memAvail = 0;
                for (var i = 0; i < lines.length; ++i) {
                    var ln = lines[i].trim();
                    if (ln.indexOf("cpu ") === 0) {
                        var parts = ln.split(/\s+/);
                        var total = 0;
                        for (var j = 1; j < parts.length; ++j) total += Number(parts[j]) || 0;
                        var idle = (Number(parts[4]) || 0) + (Number(parts[5]) || 0);
                        if (stats._prevTotal > 0 && total > stats._prevTotal) {
                            var dt = total - stats._prevTotal;
                            var di = idle - stats._prevIdle;
                            var pct = Math.max(0, Math.min(100, Math.round((1 - di / dt) * 100)));
                            stats.cpuDelta = pct - stats.cpuPercent;
                            stats.cpuPercent = pct;
                            stats.cpuHistory = stats._pushSample(stats.cpuHistory, pct / 100);
                        }
                        stats._prevTotal = total;
                        stats._prevIdle = idle;
                    } else if (ln.indexOf("MemTotal:") === 0) {
                        memTotal = Number(ln.split(/\s+/)[1]) || 0;
                    } else if (ln.indexOf("MemAvailable:") === 0) {
                        memAvail = Number(ln.split(/\s+/)[1]) || 0;
                    } else if (ln.indexOf("DISK ") === 0) {
                        var dp = Math.max(0, Math.min(100, Number(ln.split(/\s+/)[1]) || 0));
                        stats.diskPercent = dp;
                        stats.diskHistory = stats._pushSample(stats.diskHistory, dp / 100);
                    } else if (ln.indexOf("BAT ") === 0) {
                        var bp = ln.split(/\s+/);
                        stats.hasBattery = true;
                        stats.batteryPercent = Math.max(0, Math.min(100, Number(bp[1]) || 0));
                        stats.batteryCharging = (bp[2] === "Charging" || bp[2] === "Full");
                    } else if (/^[0-9]+(\.[0-9]+)?$/.test(ln)) {
                        var secs = Math.floor(Number(ln) || 0);
                        var hrs = Math.floor(secs / 3600);
                        var mins = Math.floor((secs % 3600) / 60);
                        stats.uptimeStr = (hrs < 10 ? "0" : "") + hrs + ":" + (mins < 10 ? "0" : "") + mins;
                    }
                }
                if (memTotal > 0) {
                    var mp = Math.max(0, Math.min(100, Math.round(((memTotal - memAvail) / memTotal) * 100)));
                    stats.memDelta = mp - stats.memPercent;
                    stats.memPercent = mp;
                    stats.memHistory = stats._pushSample(stats.memHistory, mp / 100);
                }
            }
        }
    }
}
