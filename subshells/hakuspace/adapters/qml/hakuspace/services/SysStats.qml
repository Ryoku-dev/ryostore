pragma Singleton
import QtQuick
import Quickshell.Io
import shell.services as Ryoku

// Ryoku adapter for upstream services/SysStats.qml. Upstream runs
// sysstats_snapshot.sh every two seconds while a gauge is visible. Here the
// numbers are Ryoku's shared samplers: Sysinfo for CPU, memory, temperature and
// the root filesystem, StatsFeed for the GPU. Subscribing claims their demand
// and the last release gives it back, as upstream's subscriber counts did.
// Ryoku publishes the root filesystem only, so the other mounted drives come
// from df while a dock or storage widget is up to show them.
QtObject {
    id: root

    property int _basicSubscribers: 0
    property int _extendedSubscribers: 0
    readonly property int totalSubscribers: _basicSubscribers + _extendedSubscribers
    onTotalSubscribersChanged: Ryoku.Sysinfo.setActive("hakuspace-sysstats", totalSubscribers > 0)
    on_ExtendedSubscribersChanged: Ryoku.StatsFeed.setActive("hakuspace-sysstats", _extendedSubscribers > 0)
    Component.onDestruction: {
        Ryoku.Sysinfo.setActive("hakuspace-sysstats", false)
        Ryoku.StatsFeed.setActive("hakuspace-sysstats", false)
    }

    readonly property var monitor: Ryoku.Sysinfo.monitor
    readonly property int cpu: Math.round(Math.max(0, Math.min(100, monitor.cpuPercent)))
    readonly property int ram: Math.round(Math.max(0, Math.min(100, monitor.memoryPercent)))
    readonly property bool hasCpu: totalSubscribers > 0
    readonly property string error: ""
    readonly property bool hasTemp: monitor.cpuTempAvailable
    readonly property int temp: Math.round(monitor.cpuTemp)
    readonly property string cpuUsedStr: monitor.cpuFrequencyGhz > 0 ? monitor.cpuFrequencyGhz.toFixed(1) + " GHz" : ""
    readonly property string ramUsedStr: monitor.memoryTotalGiB > 0 ? monitor.memoryUsedGiB.toFixed(1) + " GB" : ""

    readonly property bool hasRootFs: monitor.storageTotalGiB > 0
    readonly property int rootFsUsed: hasRootFs ? Math.round(monitor.storageUsedGiB / monitor.storageTotalGiB * 100) : 0
    property var _drives: []
    readonly property var mounts: (hasRootFs ? [{target: "/", source: "root", fstype: "", used: monitor.storageUsedGiB.toFixed(1) + "G",
        size: monitor.storageTotalGiB.toFixed(1) + "G", percent: rootFsUsed}] : []).concat(_drives)
    readonly property bool hasMounts: mounts.length > 0

    // btrfs mounts /swap, /.snapshots and the like off root's own device: those are not drives.
    function parseDrives(df) {
        // A loop device is a drive only where a person mounted it, such as an ISO; the rest are packaged apps.
        const rows = df.split("\n").map(line => line.match(/^(\/dev\/\S+)\s+(\S+)\s+(\S+)\s+(\d+)%\s+(\/.*)$/))
            .filter(m => m && m[5] !== "/efi" && (!m[1].startsWith("/dev/loop") || /^\/(run\/media|media|mnt)\//.test(m[5])))
        const root = (rows.find(m => m[5] === "/") || [])[1]
        return rows.filter(m => m[1] !== root)
            .map(m => ({target: m[5], source: m[1], fstype: "", used: m[3], size: m[2], percent: Number(m[4])}))
    }

    property Process _df: Process {
        command: ["df", "-l", "-h", "--output=source,size,used,pcent,target"]
        stdout: StdioCollector { onStreamFinished: root._drives = root.parseDrives(text) }
    }
    property Timer _dfTimer: Timer {
        interval: 5000
        repeat: true
        triggeredOnStart: true
        running: root._extendedSubscribers > 0
        onTriggered: root._df.running = true
    }

    readonly property bool hasGpu: _extendedSubscribers > 0 && Ryoku.StatsFeed.gpuAvailable
    readonly property int gpu: Math.round(Ryoku.StatsFeed.gpuPct)
    readonly property bool hasGpuMemory: _extendedSubscribers > 0 && monitor.gpuMemoryAvailable && monitor.gpuMemoryTotalGiB > 0
    readonly property int gpuMemoryPercent: hasGpuMemory ? Math.round(monitor.gpuMemoryUsedGiB / monitor.gpuMemoryTotalGiB * 100) : 0
    readonly property int gpuMemory: gpuMemoryPercent
    readonly property string gpuMemoryUsedStr: hasGpuMemory ? monitor.gpuMemoryUsedGiB.toFixed(1) + " GB" : ""
    readonly property string gpuBackend: hasGpu ? "ryoku" : "unsupported"

    function acquire() { _basicSubscribers++ }
    function release() { if (_basicSubscribers > 0) _basicSubscribers-- }
    function acquireExtended() { _extendedSubscribers++ }
    function releaseExtended() { if (_extendedSubscribers > 0) _extendedSubscribers-- }
}
