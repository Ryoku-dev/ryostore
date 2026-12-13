pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: readings come from Ryoku's shared sampler (Ryoku.Sysinfo,
// which also carries the disk and swap figures Ryoku.StatsFeed re-exports).
// The upstream `consumers` counter decides when the sampler is claimed, so
// nothing samples while no resource widget is on screen. Sizes stay in KB like
// upstream.

import "../modules/common"
import QtQuick
import Quickshell
import shell.services as Ryoku

Singleton {
    id: root

    readonly property real kbPerGiB: 1024 * 1024
    readonly property var monitor: Ryoku.Sysinfo.monitor

    property real memoryTotal: Math.max(1, Ryoku.Sysinfo.memTotalGiB * root.kbPerGiB)
    property real memoryUsed: Ryoku.Sysinfo.memUsedGiB * root.kbPerGiB
    property real memoryFree: Math.max(0, memoryTotal - memoryUsed)
    property real memoryUsedPercentage: memoryUsed / memoryTotal
    property real swapTotal: root.monitor.swapTotalGiB * root.kbPerGiB
    property real swapUsed: root.monitor.swapUsedGiB * root.kbPerGiB
    property real swapFree: Math.max(0, swapTotal - swapUsed)
    property real swapUsedPercentage: swapTotal > 0 ? (swapUsed / swapTotal) : 0
    property real cpuUsage: Ryoku.Sysinfo.cpu
    property var previousCpuStats

    property string maxAvailableMemoryString: kbToGbString(root.memoryTotal)
    property string maxAvailableSwapString: kbToGbString(root.swapTotal)
    property string maxAvailableCpuString: root.monitor.cpuFrequencyGhz > 0
        ? root.monitor.cpuFrequencyGhz.toFixed(1) + " GHz" : "--"

    readonly property int historyLength: Config?.options.resources.historyLength ?? 60
    property list<real> cpuUsageHistory: []
    property list<real> memoryUsageHistory: []
    property list<real> swapUsageHistory: []

    property real cpuTemp: Ryoku.Sysinfo.hasTemp ? Ryoku.Sysinfo.tempC : 0

    property int diskTick: 0
    property int consumers: 0
    property real diskTotal: Math.max(1, root.monitor.storageTotalGiB * root.kbPerGiB)
    property real diskUsed: root.monitor.storageUsedGiB * root.kbPerGiB
    property real diskFree: Math.max(0, diskTotal - diskUsed)
    property real diskUsedPercentage: diskTotal > 0 ? diskUsed / diskTotal : 0
    property list<real> diskUsageHistory: []
    property string maxAvailableDiskString: kbToGbString(diskTotal)

    property string thermalPath: ""

    function kbToGbString(kb) {
        return (kb / (1024 * 1024)).toFixed(1) + " GB"
    }

    function updateMemoryUsageHistory() {
        memoryUsageHistory = [...memoryUsageHistory, memoryUsedPercentage]
        if (memoryUsageHistory.length > historyLength) memoryUsageHistory.shift()
    }
    function updateSwapUsageHistory() {
        swapUsageHistory = [...swapUsageHistory, swapUsedPercentage]
        if (swapUsageHistory.length > historyLength) swapUsageHistory.shift()
    }
    function updateCpuUsageHistory() {
        cpuUsageHistory = [...cpuUsageHistory, cpuUsage]
        if (cpuUsageHistory.length > historyLength) cpuUsageHistory.shift()
    }
    function updateDiskUsageHistory() {
        diskUsageHistory = [...diskUsageHistory, diskUsedPercentage]
        if (diskUsageHistory.length > historyLength) diskUsageHistory.shift()
    }
    function updateHistories() {
        updateMemoryUsageHistory()
        updateSwapUsageHistory()
        updateCpuUsageHistory()
        updateDiskUsageHistory()
    }

    // One history point per sampler tick, only while someone is watching.
    Connections {
        target: root.monitor
        enabled: root.consumers > 0
        function onSamplesChanged() {
            root.diskTick++
            root.updateHistories()
        }
    }

    onConsumersChanged: Ryoku.Sysinfo.setActive(root, root.consumers > 0)
    Component.onDestruction: Ryoku.Sysinfo.setActive(root, false)
}
