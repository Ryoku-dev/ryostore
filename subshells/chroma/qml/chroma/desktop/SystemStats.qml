import QtQuick
import Quickshell
import shell.services as Ryoku

// CHROMA's system widget feed. Upstream ran backend/chroma-widget-stats every
// 2.2 s (a bash script reading /proc/stat, /proc/meminfo, nvidia-smi or
// gpu_busy_percent and the first thermal zone). On Ryoku the readings come
// from the shell's shared samplers: Sysinfo (CPU, memory, CPU temperature) and
// StatsFeed (GPU load and temperature), claimed only while `enabled` (the
// SYSTEM widget is on screen), so nothing samples for CHROMA otherwise.
// Same properties and units as upstream (percent, °C, -1 = no sensor).
Scope {
    id: stats

    property bool enabled: true
    readonly property real cpuUsage: stats.enabled ? Ryoku.Sysinfo.cpu * 100 : 0
    readonly property real gpuUsage: stats.enabled && Ryoku.StatsFeed.gpuAvailable ? Ryoku.StatsFeed.gpuPct : 0
    readonly property real memoryUsage: stats.enabled ? Ryoku.Sysinfo.mem * 100 : 0
    readonly property real cpuTemperature: stats.enabled && Ryoku.Sysinfo.hasTemp ? Ryoku.Sysinfo.tempC : -1
    readonly property real gpuTemperature: stats.enabled && Ryoku.StatsFeed.gpuAvailable && Ryoku.StatsFeed.gpuTempC > 0
        ? Ryoku.StatsFeed.gpuTempC : -1
    // Upstream read the name from nvidia-smi and showed "GPU" otherwise; the
    // widget never draws it. Ryoku's feed does not publish it.
    readonly property string gpuName: "GPU"
    readonly property bool available: stats.enabled

    function claim(on) {
        Ryoku.Sysinfo.setActive(stats, on)
        Ryoku.StatsFeed.setActive(stats, on)
    }

    onEnabledChanged: stats.claim(stats.enabled)
    Component.onCompleted: stats.claim(stats.enabled)
    Component.onDestruction: stats.claim(false)
}
