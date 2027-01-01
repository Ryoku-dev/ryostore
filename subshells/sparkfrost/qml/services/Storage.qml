pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Drives and their mounted filesystems, from lsblk and df.
// Each drive: { name, model, size, kind, short, label, fs, mounts, used,
// total, free, percent, isRoot }. short is "NVMe", "SSD", "HDD" or "USB";
// label the name given to its largest filesystem ("Games", "Stocare").
// Looked at closely (inspect), each also has, by its name, a state { temp,
// limit, seen, hours, failing } and, every two seconds, a load { busy 0..1,
// read, write in bytes a second }.
Singleton {
    id: root

    property var drives: []
    property var rootFs: null       // { used, total, free }
    property int watchers: 0

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
        if (on)
            root.refresh();
    }

    // ── Closer: how warm, how busy
    property var states: ({})
    property var loads: ({})
    property int inspectors: 0

    function inspect(on) {
        root.inspectors = Math.max(0, root.inspectors + (on ? 1 : -1));
        root.watch(on);
        if (!on && root.inspectors === 0) {
            root.before = null;
            root.loads = {};
        }
    }
    // The name to call a drive by: what you named it, or its maker's.
    function title(d) {
        return d.label !== "" && !Privacy.on ? d.label : d.model;
    }

    property string stateText: ""
    function readStates() {
        states.run(["sh", String(Qt.resolvedUrl("drives.sh")).replace("file://", "")], text => {
            root.stateText = String(text);
            root.matchStates();
        });
    }
    function matchStates() {
        const hw = {}, noted = [];
        for (const line of root.stateText.split("\n")) {
            const w = line.match(/^hw (\S+) (-?\d+) (-?\d+)$/);
            if (w) {
                hw[w[1]] = {
                    temp: Number(w[2]) / 1000,
                    limit: Number(w[3]) / 1000
                };
                continue;
            }
            if (line === "drive")
                noted.push({});
            const f = line.match(/^(\w+):\s*(.*)$/);
            if (f && noted.length > 0)
                noted[noted.length - 1][f[1]] = f[2].trim();
        }
        const out = {};
        for (const d of root.drives) {
            const n = (d.serial !== "" ? noted.find(x => x.Serial === d.serial) : null) ?? {};
            const kelvin = Number(n.SmartTemperature ?? 0);
            const direct = hw[d.name];
            const sane = v => isFinite(v) && v > 0 && v < 150;
            const temp = direct && sane(direct.temp) ? direct.temp : (kelvin > 0 && sane(kelvin - 273.15) ? kelvin - 273.15 : 0);
            out[d.name] = {
                temp: temp,
                // What makers give for work: 60 degrees with platters, 70 without.
                limit: direct && direct.limit > 40 && direct.limit < 130 ? direct.limit : (d.short === "HDD" ? 60 : 70),
                // Seconds since 1970, or 0 when it was read just now.
                seen: direct ? 0 : Number(n.SmartUpdated ?? 0),
                hours: n.SmartPowerOnHours !== undefined ? Number(n.SmartPowerOnHours) : Math.round(Number(n.SmartPowerOnSeconds ?? 0) / 3600),
                // NVMe drives also warn of being hot, which passes.
                failing: n.SmartFailing === "true" || /spare|degraded|readonly|volatile/.test(n.SmartCriticalWarning ?? "")
            };
        }
        root.states = out;
    }

    property var before: null
    function readLoads() {
        diskstats.reload();
        const now = Date.now(), at = {}, out = {};
        for (const line of diskstats.text().split("\n")) {
            const f = line.trim().split(/\s+/);
            if (f.length < 13 || !root.drives.some(d => d.name === f[2]))
                continue;
            const v = {
                read: Number(f[5]) * 512,
                write: Number(f[9]) * 512,
                busy: Number(f[12])
            };
            at[f[2]] = v;
            const old = root.before?.at[f[2]], ms = now - (root.before?.time ?? now);
            if (old && ms > 200)
                out[f[2]] = {
                    read: Math.max(0, v.read - old.read) * 1000 / ms,
                    write: Math.max(0, v.write - old.write) * 1000 / ms,
                    busy: Math.max(0, Math.min(1, (v.busy - old.busy) / ms))
                };
        }
        root.before = {
            time: now,
            at: at
        };
        root.loads = out;
    }

    FileView {
        id: diskstats
        path: root.inspectors > 0 ? "/proc/diskstats" : ""
        blockAllReads: true
        printErrors: false
    }
    Timer {
        interval: 2000
        repeat: true
        triggeredOnStart: true
        running: root.inspectors > 0 && !root.unseen
        onTriggered: root.readLoads()
    }
    Timer {
        interval: 20000
        repeat: true
        triggeredOnStart: true
        running: root.inspectors > 0 && !root.unseen
        onTriggered: root.readStates()
    }
    Cmd {
        id: states
    }

    function refresh() {
        // BusyBox's df (Alpine) has no --output: the same columns by awk.
        df.run(["sh", "-c", "t=; command -v timeout >/dev/null && t='timeout 10'; $t df -l -B1 --output=size,used,avail,source,target -x tmpfs -x devtmpfs -x efivarfs -x overlay -x squashfs 2>/dev/null || $t df -P -k | awk 'NR == 1 || $1 ~ /^\\//{t = $6; for (i = 7; i <= NF; i++) t = t \" \" $i; printf \"%.0f %.0f %.0f %s %s\\n\", $2 * 1024, $3 * 1024, $4 * 1024, $1, t}'"], dfText => {
            lsblk.run(["lsblk", "-J", "-b", "-o", "NAME,PATH,MODEL,SERIAL,SIZE,TYPE,ROTA,TRAN,FSTYPE,LABEL,MOUNTPOINTS"], lsText => root.build(dfText, lsText));
        });
    }

    function build(dfText, lsText) {
        // df: one entry per filesystem source, keeping the first mount (btrfs
        // subvolumes share one source, so they count once).
        const fsBySource = {};
        for (const line of String(dfText).split("\n")) {
            // The place comes last: it may hold spaces ("/run/media/me/My Passport").
            const p = line.trim().match(/^(\d+)\s+(\d+)\s+(\d+)\s+(\S+)\s+(.+)$/);
            if (!p)
                continue;
            const source = p[4].replace(/\[.*\]$/, "");
            if (!fsBySource[source])
                fsBySource[source] = {
                    target: p[5],
                    total: Number(p[1]),
                    used: Number(p[2]),
                    free: Number(p[3])
                };
            if (p[5] === "/")
                root.rootFs = {
                    total: Number(p[1]),
                    used: Number(p[2]),
                    free: Number(p[3])
                };
        }

        let data;
        try {
            data = JSON.parse(lsText);
        } catch (e) {
            return;
        }
        const out = [];
        for (const disk of data.blockdevices ?? []) {
            if (disk.type !== "disk" || /^(zram|loop|sr|mmcblk\d+boot)/.test(disk.name))
                continue;
            const fs = [], mounts = [], labels = [];
            let used = 0, total = 0, free = 0, isRoot = false, widest = -1;
            const walk = node => {
                const points = (node.mountpoints ?? []).filter(m => m);
                if (node.fstype && points.length > 0) {
                    if (!fs.includes(node.fstype))
                        fs.push(node.fstype);
                    // Named after its largest filesystem, never the boot one.
                    if (node.label && Number(node.size ?? 0) > widest && !points.every(m => /^\/(boot|efi)(\/|$)/.test(m))) {
                        widest = Number(node.size ?? 0);
                        labels[0] = node.label;
                    }
                    for (const m of points) {
                        mounts.push(m);
                        if (m === "/")
                            isRoot = true;
                    }
                    const f = fsBySource[node.path];
                    if (f) {
                        used += f.used;
                        total += f.total;
                        free += f.free;
                        delete fsBySource[node.path];
                    }
                }
                for (const child of node.children ?? [])
                    walk(child);
            };
            walk(disk);
            const tran = String(disk.tran ?? "").toLowerCase();
            const rota = disk.rota === true || disk.rota === "1" || disk.rota === 1;
            // A virtual machine's disk, or a card and the like soldered in.
            const other = /^(vd|xvd)/.test(disk.name) ? "Disk" : (/^mmcblk/.test(disk.name) ? "MMC" : "");
            const kind = other !== "" ? other : tran === "nvme" ? "NVMe SSD" : (tran === "usb" ? "USB" : ((tran === "sata" ? "SATA " : "") + (rota ? "HDD" : "SSD")));
            out.push({
                name: disk.name,
                serial: String(disk.serial ?? "").trim(),
                model: String(disk.model ?? "").trim() || disk.name,
                size: Number(disk.size ?? 0),
                kind: kind,
                short: other !== "" ? other : tran === "nvme" ? "NVMe" : (tran === "usb" ? "USB" : (rota ? "HDD" : "SSD")),
                label: labels.length > 0 ? String(labels[0]) : "",
                percent: total > 0 ? used / total * 100 : 0,
                fs: fs.join(" + ").toUpperCase(),
                mounts: mounts.filter((m, i, a) => !m.startsWith("/.") && a.indexOf(m) === i),
                used: used,
                total: total,
                free: free,
                isRoot: isRoot
            });
        }
        // The system's first, then those in use.
        const rank = d => d.isRoot ? 0 : d.total > 0 ? 1 : 2;
        out.sort((a, b) => rank(a) - rank(b));
        root.drives = out;
        if (root.inspectors > 0)
            root.matchStates();
    }

    Cmd {
        id: df
    }
    Cmd {
        id: lsblk
    }

    // df and lsblk once a minute while the drives are shown and seen; how
    // full a disk is does not change faster than that. Back at the screen,
    // one reading at once.
    readonly property bool unseen: AmbientClock.resting || ShellState.quiet
    onUnseenChanged: if (!root.unseen && root.watchers > 0)
        root.refresh()
    Timer {
        interval: 60000
        repeat: true
        running: root.watchers > 0 && !root.unseen
        onTriggered: root.refresh()
    }
}
