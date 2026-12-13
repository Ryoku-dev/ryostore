pragma Singleton
import QtQuick
import Quickshell
import shell.services as Platform

Singleton {
    id: root
    property bool open: false
    readonly property bool wanted: Runtime.barUsers > 0 && open
    readonly property int cpu: Math.round(Platform.Sysinfo.cpu * 100)
    readonly property int cpuTemp: Platform.Sysinfo.hasTemp ? Math.round(Platform.Sysinfo.tempC) : -1
    readonly property bool hasGpu: Platform.StatsFeed.gpuAvailable
    readonly property int gpu: Math.round(Platform.StatsFeed.gpuPct)
    readonly property int gpuTemp: hasGpu ? Math.round(Platform.StatsFeed.gpuTempC) : -1
    readonly property bool hasVram: Platform.Sysinfo.monitor.gpuMemoryAvailable
    readonly property real vramUsedGb: Platform.Sysinfo.monitor.gpuMemoryUsedGiB
    readonly property real vramTotalGb: Platform.Sysinfo.monitor.gpuMemoryTotalGiB
    readonly property real memUsedGb: Platform.Sysinfo.memUsedGiB
    readonly property real memTotalGb: Platform.Sysinfo.memTotalGiB
    readonly property int memPct: Math.round(Platform.Sysinfo.mem * 100)
    readonly property real swapUsedGb: Platform.Sysinfo.monitor.swapUsedGiB
    readonly property real netDown: Platform.StatsFeed.downBps / 1048576
    readonly property real netUp: Platform.StatsFeed.upBps / 1048576
    readonly property int diskPct: Platform.StatsFeed.diskTotalGiB > 0 ? Math.round(100 * Platform.StatsFeed.diskUsedGiB / Platform.StatsFeed.diskTotalGiB) : 0
    readonly property string uptime: Platform.Session.uptimeText
    property bool sessionClaimed: false
    function claims() {
        Platform.Sysinfo.setActive(root, wanted);
        Platform.StatsFeed.setActive(root, wanted);
        if (wanted !== sessionClaimed) {
            Platform.Session.watchers += wanted ? 1 : -1;
            sessionClaimed = wanted;
        }
    }
    onWantedChanged: claims()
    Component.onCompleted: claims()
    Component.onDestruction: {
        Platform.Sysinfo.setActive(root, false);
        Platform.StatsFeed.setActive(root, false);
        if (sessionClaimed) Platform.Session.watchers = Math.max(0, Platform.Session.watchers - 1);
    }
}
