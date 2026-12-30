import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi
import shell.services as Ryoku
import ".."
import "."
pragma Singleton

// Ryoku adapter for minflair's SystemStats. Upstream ran python helpers for a
// fastfetch-style read-out and a stats daemon. In Ryoku the readings come from
// Ryoku's shared sampler (Ryoku.Sysinfo: CPU, memory, storage, identity) and
// Ryoku.StatsFeed (GPU), claimed only while the System Usage widget or the dashboard is open,
// plus one short Sysinfo claim at startup so the identity fields (user, host, CPU
// model, totals) the settings page and lock screen show are known; those are
// kept once read. The session itself names the compositor (RyokuUi.Wm), the
// screens (Quickshell.screens) and the login shell ($SHELL). Kernel, package
// count and host model have no Ryoku source and read "Not available".
Item {
    id: root

    readonly property string unavailable: "Not available"
    readonly property var monitor: Ryoku.Sysinfo.monitor
    readonly property bool widgetOpen: AppState.isWidgetOpen("systemUsage") || AppState.isWidgetOpen("dashboard")
    readonly property bool sampling: root.widgetOpen || bootstrap.running

    property string osName: "Ryoku"
    property string hostModel: root.unavailable
    property string kernel: root.unavailable
    property string hostname: ""
    property string username: Quickshell.env("USER") || ""
    property string shell: {
        const sh = Quickshell.env("SHELL") || "";
        return sh !== "" ? sh.replace(/^.*\//, "") : root.unavailable;
    }
    readonly property string wm: RyokuUi.Wm.provider !== "" ? RyokuUi.Wm.provider.charAt(0).toUpperCase() + RyokuUi.Wm.provider.slice(1) + " (Wayland)" : "Wayland"
    property string packages: root.unavailable
    readonly property string display: {
        const screens = Quickshell.screens || [];
        let out = [];
        for (let i = 0; i < screens.length; i++)
            out.push(screens[i].width + "x" + screens[i].height);
        return out.length > 0 ? out.join(", ") : root.unavailable;
    }
    property string cpuModel: ""
    property string cpuCores: ""
    property string memTotal: "0 GB"
    property string diskTotal: "0 GB"
    property string gpuName: "None"
    property bool hasGpu: false
    readonly property var gpus: Ryoku.StatsFeed.gpuAvailable ? [{
        "name": root.gpuName,
        "temp": root.gpuTemp,
        "usage": root.gpuUsage,
        "vram": root.gpuVram
    }] : []
    readonly property real cpuUsage: root.monitor ? root.monitor.cpuPercent : 0
    readonly property string cpuTemp: (root.monitor && root.monitor.cpuTempAvailable) ? Math.round(root.monitor.cpuTemp) + "°C" : "N/A"
    readonly property string cpuFreq: (root.monitor && root.monitor.cpuFrequencyGhz > 0) ? root.monitor.cpuFrequencyGhz.toFixed(2) + " GHz" : "N/A"
    readonly property real memUsage: root.monitor ? root.monitor.memoryPercent : 0
    readonly property real memUsed: root.monitor ? root.monitor.memoryUsedGiB : 0
    readonly property string memSizeText: root.memUsed.toFixed(1) + " / " + root.memTotal
    readonly property real memTotalGib: root.monitor ? root.monitor.memoryTotalGiB : 0
    // The sampler reads one disk and one GPU, so there is nothing to pick.
    property string selectedDiskMount: "/"
    property string selectedGpuPci: ""
    readonly property real gpuUsage: Ryoku.StatsFeed.gpuPct
    readonly property string gpuTemp: Ryoku.StatsFeed.gpuTempC > 0 ? Math.round(Ryoku.StatsFeed.gpuTempC) + "°C" : "N/A"
    readonly property string gpuVram: root.monitor && root.monitor.gpuMemoryAvailable
        ? root.monitor.gpuMemoryUsedGiB.toFixed(1) + " / " + root.monitor.gpuMemoryTotalGiB.toFixed(1) + " GiB"
        : "None"
    readonly property var disks: {
        const total = root.monitor ? root.monitor.storageTotalGiB : 0;
        if (!(total > 0))
            return [];

        const used = root.monitor.storageUsedGiB;
        return [{
            "name": "/",
            "mount": "/",
            "usage": Math.round(used / total * 100),
            "sizeText": used.toFixed(1) + " / " + total.toFixed(1) + " GiB",
            "usedGib": used,
            "totalGib": total
        }];
    }

    // Identity and totals do not change while the session runs; keep the
    // first real reading so they stay shown once the sampler is released.
    function latch() {
        const m = root.monitor;
        if (!m)
            return ;

        if (m.hostName)
            root.hostname = m.hostName;

        if (m.userName)
            root.username = m.userName;

        if (m.cpuName)
            root.cpuModel = m.cpuName;

        if (m.coreCount > 0)
            root.cpuCores = String(m.coreCount);

        if (m.memoryTotalGiB > 0)
            root.memTotal = m.memoryTotalGiB.toFixed(1) + " GiB";

        if (m.storageTotalGiB > 0)
            root.diskTotal = m.storageTotalGiB.toFixed(1) + " GiB";

        if (m.gpuName)
            root.gpuName = m.gpuName;

        if (Ryoku.StatsFeed.gpuAvailable) {
            root.hasGpu = true;
            if (root.gpuName === "None")
                root.gpuName = "GPU";

        }
    }

    onSamplingChanged: Ryoku.Sysinfo.setActive("minflair-stats", root.sampling)
    // The GPU sampler loads the vendor libraries, so only the open widget
    // claims it.
    onWidgetOpenChanged: Ryoku.StatsFeed.setActive("minflair-stats", root.widgetOpen)
    Component.onCompleted: {
        Ryoku.Sysinfo.setActive("minflair-stats", root.sampling);
        Ryoku.StatsFeed.setActive("minflair-stats", root.widgetOpen);
    }
    Component.onDestruction: {
        Ryoku.Sysinfo.setActive("minflair-stats", false);
        Ryoku.StatsFeed.setActive("minflair-stats", false);
    }

    // One short claim at startup reads the identity fields.
    Timer {
        id: bootstrap

        interval: 4000
        running: true
        repeat: false
    }

    Connections {
        function onSamplesChanged() {
            root.latch();
        }

        target: root.monitor
    }

    Connections {
        function onGpuAvailableChanged() {
            root.latch();
        }

        target: Ryoku.StatsFeed
    }

}
