pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// CPU, memory, network throughput and uptime from /proc, once a second.
// No shell forks: FileView reloads the files in place.
Singleton {
    id: root

    property real cpu: 0
    property real memTotal: 1
    property real memUsed: 0
    readonly property real memRatio: root.memTotal > 0 ? root.memUsed / root.memTotal : 0
    property real swapTotal: 0
    property real swapUsed: 0
    property real rxRate: 0
    property real txRate: 0
    property real uptime: 0
    property string hostname: ""
    readonly property string user: Quickshell.env("USER") ?? ""

    property var prevCpu: null
    property var prevNet: null
    property real prevNetTime: 0

    function formatRate(bytes) {
        if (bytes >= 1e9)
            return (bytes / 1e9).toFixed(1) + " GB/s";
        if (bytes >= 1e6)
            return (bytes / 1e6).toFixed(1) + " MB/s";
        if (bytes >= 1e3)
            return Math.round(bytes / 1e3) + " KB/s";
        return Math.round(bytes) + " B/s";
    }
    function formatBytes(bytes, binary) {
        const base = binary ? 1024 : 1000;
        const units = binary ? ["B", "KiB", "MiB", "GiB", "TiB"] : ["B", "KB", "MB", "GB", "TB"];
        let i = 0, v = bytes;
        while (v >= base && i < units.length - 1) {
            v /= base;
            i++;
        }
        return (i === 0 ? Math.round(v) : v.toFixed(v >= 100 ? 0 : 1)) + " " + units[i];
    }
    function formatUptime(sec) {
        const d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60);
        return (d > 0 ? d + " d " : "") + h + " h " + m + " min";
    }

    property string netNames: ""
    property var netCards: []
    Cmd {
        id: cards
    }
    function tick() {
        stat.reload();
        meminfo.reload();
        netdev.reload();
        uptimeFile.reload();

        const s = stat.text().match(/^cpu\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)/);
        if (s) {
            const v = s.slice(1).map(Number);
            const idle = v[3] + v[4];
            const total = v.reduce((a, b) => a + b, 0);
            if (root.prevCpu) {
                const dt = total - root.prevCpu.total;
                root.cpu = dt > 0 ? Math.max(0, Math.min(1, 1 - (idle - root.prevCpu.idle) / dt)) : 0;
            }
            root.prevCpu = {
                total: total,
                idle: idle
            };
        }

        const m = meminfo.text();
        const kb = key => Number(m.match(new RegExp("^" + key + ":\\s+(\\d+)", "m"))?.[1] ?? 0) * 1024;
        root.memTotal = kb("MemTotal") || 1;
        root.memUsed = root.memTotal - kb("MemAvailable");
        root.swapTotal = kb("SwapTotal");
        root.swapUsed = root.swapTotal - kb("SwapFree");

        const names = netdev.text().split("\n").slice(2).map(l => l.trim().split(":")[0]).join(" ");
        if (names !== root.netNames) {
            root.netNames = names;
            root.prevNet = null;
            cards.run(["sh", "-c", "for d in /sys/class/net/*/device; do [ -e \"$d\" ] && d=${d%/device} && echo \"${d##*/}\"; done"], t => {
                root.netCards = String(t).split("\n").filter(n => n !== "");
                root.prevNet = null;
            });
        }
        let rx = 0, tx = 0;
        for (const line of netdev.text().split("\n").slice(2)) {
            const parts = line.trim().split(/[:\s]+/);
            const name = parts[0] ?? "";
            if (name === "" || name === "lo" || /^(veth|docker|br-|virbr|vnet|tun|tap|tailscale|wg|podman|bond|macv|ipvl|ifb|dummy|cni|lxc|zt)|^br\d|\./.test(name))
                continue;
            // Only what is a card: a bridge or a tunnel counts it again.
            if (root.netCards.length > 0 && !root.netCards.includes(name))
                continue;
            rx += Number(parts[1] ?? 0);
            tx += Number(parts[9] ?? 0);
        }
        const now = Date.now();
        if (root.prevNet) {
            const dt = (now - root.prevNetTime) / 1000;
            if (dt > 0) {
                root.rxRate = Math.max(0, (rx - root.prevNet.rx) / dt);
                root.txRate = Math.max(0, (tx - root.prevNet.tx) / dt);
            }
        }
        root.prevNet = {
            rx: rx,
            tx: tx
        };
        root.prevNetTime = now;

        root.uptime = Number(uptimeFile.text().split(" ")[0] ?? 0);
    }

    // In game mode (ShellState.quiet) every 10 s, or not at all with
    // gameStats "off", unless a panel that shows the numbers is open. Not at
    // all while nobody is at the screen or every screen is covered
    // (AmbientClock resting); the first look after that reads at once, and
    // the rates are measured over the real time between two readings.
    readonly property bool slow: ShellState.quiet && !ShellState.panelOpen
    readonly property bool wanted: ShellState.panelOpen || (!AmbientClock.resting && !(root.slow && Settings.o.gameStats === "off"))
    Timer {
        interval: root.slow ? 10000 : 1000
        running: root.wanted
        repeat: true
        triggeredOnStart: true
        onTriggered: root.tick()
    }

    FileView {
        id: stat
        // reload() then text() must give this moment's numbers, not the
        // last tick's: rates are bytes over the time between two ticks.
        blockAllReads: true
        path: "/proc/stat"
    }
    FileView {
        id: meminfo
        // reload() then text() must give this moment's numbers, not the
        // last tick's: rates are bytes over the time between two ticks.
        blockAllReads: true
        path: "/proc/meminfo"
    }
    FileView {
        id: netdev
        // reload() then text() must give this moment's numbers, not the
        // last tick's: rates are bytes over the time between two ticks.
        blockAllReads: true
        path: "/proc/net/dev"
    }
    FileView {
        id: uptimeFile
        // reload() then text() must give this moment's numbers, not the
        // last tick's: rates are bytes over the time between two ticks.
        blockAllReads: true
        path: "/proc/uptime"
    }
    FileView {
        id: hostFile
        path: "/proc/sys/kernel/hostname"
        onLoaded: root.hostname = hostFile.text().trim()
    }
}
