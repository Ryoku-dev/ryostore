pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as ShellServices
import inir.modules.common

// iNiR's resource readings over Ryoku's shared samplers: Sysinfo for CPU, memory,
// swap, disk and CPU temperature, StatsFeed for the GPU. Nothing here spawns a
// process or reads /proc. A consumer's keepAlive() is what wakes the samplers, and
// the histories grow one point per sample while anyone holds them.
Singleton {
    id: root

    property int _consumers: 0
    readonly property bool active: root._consumers > 0

    function keepAlive(): void { root._consumers++ }
    function releaseKeepAlive(): void { root._consumers = Math.max(0, root._consumers - 1) }
    onActiveChanged: ShellServices.StatsFeed.setActive(root, root.active)

    readonly property var _cpu: ShellServices.Sysinfo
    readonly property var _sample: ShellServices.Sysinfo.monitor
    readonly property var _gpu: ShellServices.StatsFeed
    readonly property real _kbPerGiB: 1024 * 1024

    // Memory and swap in kB, as /proc/meminfo reports them.
    readonly property real memoryTotal: root._sample.memoryTotalGiB * root._kbPerGiB
    readonly property real memoryUsed: root._sample.memoryUsedGiB * root._kbPerGiB
    readonly property real memoryFree: root.memoryTotal - root.memoryUsed
    readonly property real memoryUsedPercentage: root._cpu.mem
    readonly property real swapTotal: root._sample.swapTotalGiB * root._kbPerGiB
    readonly property real swapUsed: root._sample.swapUsedGiB * root._kbPerGiB
    readonly property real swapFree: root.swapTotal - root.swapUsed
    readonly property real swapUsedPercentage: root.swapTotal > 0 ? root.swapUsed / root.swapTotal : 0
    readonly property real cpuUsage: root._cpu.cpu
    readonly property real cpuFrequencyGhz: root._sample.cpuFrequencyGhz
    readonly property int cpuCoreCount: root._sample.coreCount
    readonly property real gpuUsage: Math.max(0, Math.min(1, root._gpu.gpuPct / 100))
    readonly property bool gpuAvailable: (Config.options?.resources?.monitorGpu ?? true) && root._gpu.gpuAvailable

    readonly property int cpuTemp: root._cpu.hasTemp ? Math.round(root._cpu.tempC) : 0
    readonly property int gpuTemp: Math.round(root._gpu.gpuTempC)
    readonly property int maxTemp: Math.max(root.cpuTemp, root.gpuTemp)
    readonly property real tempPercentage: Math.min(root.maxTemp / 100, 1)
    readonly property real gpuTempPercentage: Math.min(root.gpuTemp / 100, 1)
    readonly property int tempWarningThreshold: 80

    readonly property real diskTotalGiB: root._gpu.diskTotalGiB
    readonly property real diskUsedGiB: root._gpu.diskUsedGiB
    readonly property bool diskAvailable: Number.isFinite(root.diskTotalGiB) && root.diskTotalGiB > 0
        && Number.isFinite(root.diskUsedGiB) && root.diskUsedGiB >= 0
    readonly property real diskFreeGiB: root.diskAvailable ? Math.max(0, root.diskTotalGiB - root.diskUsedGiB) : 0
    readonly property real diskUsedPercentage: root.diskAvailable ? Math.min(1, root.diskUsedGiB / root.diskTotalGiB) : 0

    readonly property string maxAvailableMemoryString: root.kbToGbString(root.memoryTotal)
    readonly property string maxAvailableSwapString: root.kbToGbString(root.swapTotal)
    readonly property string maxAvailableCpuString: root._sample.cpuFrequencyGhz > 0
        ? root._sample.cpuFrequencyGhz.toFixed(1) + " GHz" : "--"
    readonly property string maxAvailableGpuString: "100%"

    function kbToGbString(kb: real): string {
        return (kb / root._kbPerGiB).toFixed(1) + " GB"
    }

    readonly property int historyLength: Config.options?.resources?.historyLength ?? 60
    property list<real> cpuUsageHistory: []
    property list<real> gpuUsageHistory: []
    property list<real> gpuTempHistory: []
    property list<real> cpuTempHistory: []
    property list<real> memoryUsageHistory: []
    property list<real> swapUsageHistory: []

    function _pushed(history, value) {
        const next = [...history, value]
        if (next.length > root.historyLength) next.shift()
        return next
    }

    Connections {
        target: root._sample
        enabled: root.active
        function onSamplesChanged(): void {
            root.cpuUsageHistory = root._pushed(root.cpuUsageHistory, root.cpuUsage)
            root.memoryUsageHistory = root._pushed(root.memoryUsageHistory, root.memoryUsedPercentage)
            root.swapUsageHistory = root._pushed(root.swapUsageHistory, root.swapUsedPercentage)
            root.gpuUsageHistory = root._pushed(root.gpuUsageHistory, root.gpuUsage)
            root.gpuTempHistory = root._pushed(root.gpuTempHistory, root.gpuTempPercentage)
            root.cpuTempHistory = root._pushed(root.cpuTempHistory, Math.min(root.cpuTemp / 100, 1))
        }
    }
}
