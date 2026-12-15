/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: stats

    property int activeListeners: 0
    property real cpuUsage: 0.0
    property real memUsage: 0.0
    property int cpuTempC: 0

    property real _prevIdle: 0
    property real _prevTotal: 0

    readonly property Timer _poll: Timer {
        interval: 2200
        running: stats.activeListeners > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!proc.running) proc.running = true;
        }
    }

    readonly property Process _proc: Process {
        id: proc
        command: ["sh", "-c", "head -n 1 /proc/stat; awk '/MemTotal|MemAvailable/{print $1,$2}' /proc/meminfo; cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 0"]
        property string buf: ""
        stdout: SplitParser { splitMarker: ""; onRead: d => { proc.buf += d; } }
        onExited: (code) => {
            if (code === 0) {
                var lines = proc.buf.trim().split("\n");
                if (lines.length >= 1 && lines[0].indexOf("cpu ") === 0) {
                    var cols = lines[0].trim().split(/\s+/).slice(1).map(Number);
                    var idle = (cols[3] || 0) + (cols[4] || 0);
                    var total = cols.reduce(function(a, b) { return a + (b || 0); }, 0);
                    if (stats._prevTotal > 0 && total > stats._prevTotal) {
                        stats.cpuUsage = Math.max(0, Math.min(1, 1.0 - (idle - stats._prevIdle) / (total - stats._prevTotal)));
                    }
                    stats._prevIdle = idle;
                    stats._prevTotal = total;
                }
                var memTotal = 0, memAvail = 0;
                for (var i = 1; i < lines.length; ++i) {
                    if (lines[i].indexOf("MemTotal:") === 0) memTotal = parseFloat(lines[i].split(/\s+/)[1]) || 0;
                    else if (lines[i].indexOf("MemAvailable:") === 0) memAvail = parseFloat(lines[i].split(/\s+/)[1]) || 0;
                    else if (/^\d+$/.test(lines[i].trim())) {
                        var rawT = parseInt(lines[i].trim(), 10);
                        stats.cpuTempC = rawT > 1000 ? Math.round(rawT / 1000) : rawT;
                    }
                }
                if (memTotal > 0) {
                    stats.memUsage = Math.max(0, Math.min(1, (memTotal - memAvail) / memTotal));
                }
            }
            proc.buf = "";
        }
    }
}
