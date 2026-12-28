pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import inir.services

/**
 * Presentation adapter for the 系 SYSTEM surface. CPU, memory, swap, GPU and
 * temperatures come from ResourceUsage. This singleton owns only the pill's
 * network and uptime polling, preserving the surface-specific cadence
 * without a second hardware telemetry implementation.
 */
Singleton {
    id: root

    readonly property bool worn: Plugins.active === "ii"

    property bool open: false

    readonly property int cpu: Math.round(ResourceUsage.cpuUsage * 100)
    readonly property int cpuTemp: ResourceUsage.cpuTemp > 0 ? ResourceUsage.cpuTemp : -1
    readonly property bool gpuUsageAvailable: ResourceUsage.gpuUsageAvailable
    readonly property bool hasGpu: root.gpuUsageAvailable
    readonly property int gpu: Math.round(ResourceUsage.gpuUsage * 100)
    readonly property int gpuTemp: ResourceUsage.gpuTemp > 0 ? ResourceUsage.gpuTemp : -1

    // VRAM is an optional pill detail; load and temperature remain shared.
    readonly property bool hasVram: root.gpuUsageAvailable && ResourceUsage.gpuPollingAllowed && ResourceUsage.gpuMemoryUsedGb >= 0 && ResourceUsage.gpuMemoryTotalGb > 0
    readonly property real vramUsedGb: Math.max(0, ResourceUsage.gpuMemoryUsedGb)
    readonly property real vramTotalGb: Math.max(0, ResourceUsage.gpuMemoryTotalGb)

    readonly property real memUsedGb: ResourceUsage.memoryUsed / 1048576
    readonly property real memTotalGb: ResourceUsage.memoryTotal / 1048576
    readonly property int memPct: Math.round(ResourceUsage.memoryUsedPercentage * 100)
    readonly property real swapUsedGb: ResourceUsage.swapUsed / 1048576

    property real netDown: 0
    property real netUp: 0
    readonly property int diskPct: Math.round(ResourceUsage.diskUsedPercentage * 100)
    property string uptime: ""

    property real prevRx: 0
    property real prevTx: 0
    property real prevNetTime: 0

    function primeAll() {
        if (!root.open) return;
        ResourceUsage.ensureRunning();
        prevRx = 0;
        prevTx = 0;
        prevNetTime = 0;
        netFile.reload(); netFile.text();
        uptimeFile.reload(); uptimeFile.text();
    }

    onOpenChanged: {
        if (open) { ResourceUsage.keepAlive(root); Qt.callLater(root.primeAll); }
        else ResourceUsage.releaseKeepAlive(root);
    }
    Component.onDestruction: { if (open) ResourceUsage.releaseKeepAlive(root); }

    function fmtUptime(sec) {
        var d = Math.floor(sec / 86400);
        var h = Math.floor((sec % 86400) / 3600);
        var m = Math.floor((sec % 3600) / 60);
        var hh = h < 10 ? "0" + h : "" + h;
        var mm = m < 10 ? "0" + m : "" + m;
        return "UP " + d + "D " + hh + ":" + mm;
    }

    FileView {
        id: netFile
        path: root.open ? "/proc/net/dev" : ""
        preload: false
        onLoaded: {
            if (!root.open) return;
            let rx = 0, tx = 0;
            for (const line of text().split("\n").slice(2)) {
                const sep = line.indexOf(":");
                if (sep < 0 || line.slice(0, sep).trim() === "lo") continue;
                const fields = line.slice(sep + 1).trim().split(/\s+/);
                if (fields.length < 9) continue;
                rx += Number(fields[0]) || 0;
                tx += Number(fields[8]) || 0;
            }
            const now = Date.now();
            const dt = (now - root.prevNetTime) / 1000;
            if (root.prevNetTime > 0 && dt > 0) {
                root.netDown = Math.max(0, (rx - root.prevRx) / dt / 1048576);
                root.netUp = Math.max(0, (tx - root.prevTx) / dt / 1048576);
            }
            root.prevRx = rx;
            root.prevTx = tx;
            root.prevNetTime = now;
        }
    }

    FileView {
        id: uptimeFile
        path: root.open ? "/proc/uptime" : ""
        preload: false
        onLoaded: if (root.open) root.uptime = root.fmtUptime(parseInt(text().split(/\s+/)[0], 10) || 0)
    }

    Timer {
        interval: 500
        running: root.worn && root.open
        repeat: true
        onTriggered: { netFile.reload(); netFile.text(); }
    }

    Timer {
        interval: 5000
        running: root.worn && root.open
        repeat: true
        onTriggered: { uptimeFile.reload(); uptimeFile.text(); }
    }
}
