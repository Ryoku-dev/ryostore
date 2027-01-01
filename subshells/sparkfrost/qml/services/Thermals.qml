pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Temperatures, plus the GPU from Gpu. The bar's reading comes straight from
// the kernel (hwmon files, found once at start), so nothing is started every
// two seconds; lm_sensors (`sensors -j`) runs only while the thermals panel is
// open, for its full list, or where no hwmon sensor is found.
Singleton {
    id: root

    property real cpu: 0
    property real cpuLimit: 95
    property string cpuLabel: ""
    property var drives: []         // [{ name, value, limit }]
    property bool available: true
    // No lm_sensors on this computer: asked once.
    property bool bare: false
    onBareChanged: {
        root.available = root.cpuPath !== "";
        root.readQuick();
    }

    property int watchers: 0
    readonly property bool active: root.watchers > 0 || Settings.o.statTemp

    readonly property var drive: root.drives.find(d => d.name.startsWith("NVMe")) ?? root.drives[0] ?? null
    // The reading the bar shows, picked in Settings: cpu | gpu | nvme
    readonly property real barValue: {
        const s = Settings.o.tempSensor;
        if (s === "gpu" && Gpu.temp > 0)
            return Gpu.temp;
        if (s === "nvme" && root.drive)
            return root.drive.value;
        return root.cpu;
    }
    readonly property real barLimit: {
        const s = Settings.o.tempSensor;
        if (s === "gpu" && Gpu.temp > 0)
            return Gpu.tempLimit;
        if (s === "nvme" && root.drive)
            return root.drive.limit;
        return root.cpuLimit;
    }

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
        Gpu.watch(on);
    }

    function firstTemp(feature) {
        for (const k in feature) {
            if (/^temp\d+_input$/.test(k))
                return feature[k];
        }
        return NaN;
    }
    function tempField(feature, suffix) {
        for (const k in feature) {
            if (new RegExp("^temp\\d+_" + suffix + "$").test(k))
                return feature[k];
        }
        return NaN;
    }

    function parse(text) {
        let data;
        try {
            data = JSON.parse(text);
        } catch (e) {
            root.available = false;
            return false;
        }
        root.available = true;
        // Whether a chip we know tells the processor's: else the kernel's file.
        let told = false;
        const drives = [];
        let nvmeIndex = 0;
        for (const chip in data) {
            const c = data[chip];
            if (/^(k10temp|zenpower)/.test(chip)) {
                const f = c["Tctl"] ?? c["Tdie"] ?? c["Tccd1"];
                if (f) {
                    told = true;
                    root.cpu = root.firstTemp(f);
                    root.cpuLimit = 95;
                    root.cpuLabel = "Tctl";
                }
            } else if (/^coretemp/.test(chip)) {
                const f = c["Package id 0"];
                if (f) {
                    told = true;
                    root.cpu = root.firstTemp(f);
                    const crit = root.tempField(f, "crit");
                    root.cpuLimit = isFinite(crit) ? crit : 100;
                    root.cpuLabel = "Package";
                }
            } else if (/^nvme/.test(chip)) {
                const f = c["Composite"];
                if (f) {
                    const crit = root.tempField(f, "crit");
                    const max = root.tempField(f, "max");
                    drives.push({
                        name: "NVMe" + (nvmeIndex > 0 ? " " + (nvmeIndex + 1) : ""),
                        value: root.firstTemp(f),
                        limit: isFinite(crit) && crit > 0 && crit < 200 ? crit : (isFinite(max) && max > 0 && max < 200 ? max : 80)
                    });
                    nvmeIndex++;
                }
            } else if (/^drivetemp/.test(chip)) {
                const f = c[Object.keys(c).find(k => typeof c[k] === "object")];
                if (f)
                    drives.push({
                        name: "SATA",
                        value: root.firstTemp(f),
                        limit: 60
                    });
            }
        }
        root.drives = drives;
        root.vain = root.cpu <= 0;
        return told;
    }
    // lm_sensors knows no processor either: only a panel's list is worth it.
    property bool vain: false

    Cmd {
        id: sensors
    }

    // ── The bar's reading, from hwmon
    property string cpuPath: ""
    property string nvmePath: ""
    Cmd {
        id: finder
    }
    Component.onCompleted: finder.run(["sh", "-c", 'for h in /sys/class/hwmon/hwmon*; do n=$(cat "$h/name" 2>/dev/null); for t in "$h"/temp*_input; do [ -f "$t" ] || continue; l=$(cat "${t%_input}_label" 2>/dev/null); echo "$n|$l|$t"; done; done'], text => root.pickPaths(String(text)))
    function pickPaths(text) {
        const rows = text.split("\n").filter(l => l.indexOf("|") > 0).map(l => {
            const p = l.split("|");
            return {
                name: p[0],
                label: p[1],
                path: p.slice(2).join("|")
            };
        });
        const cpu = rows.find(r => r.name === "k10temp" && /Tctl|Tdie/.test(r.label)) ?? rows.find(r => r.name === "coretemp" && /Package/.test(r.label)) ?? rows.find(r => r.name === "zenpower" && /Tdie|Tctl/.test(r.label)) ?? rows.find(r => ["k10temp", "coretemp", "zenpower", "cpu_thermal", "acpitz"].includes(r.name));
        const nvme = rows.find(r => r.name === "nvme" && /Composite/.test(r.label)) ?? rows.find(r => r.name === "nvme");
        root.cpuPath = cpu ? cpu.path : "";
        root.nvmePath = nvme ? nvme.path : "";
    }
    // Never waited for: a sleeping NVMe drive takes some 30 ms to answer, and
    // the whole shell stood still for that long. It is asked only while its
    // temperature shows somewhere, and sleeps on otherwise.
    readonly property bool wantsNvme: root.watchers > 0 || Settings.o.tempSensor === "nvme"
    FileView {
        id: cpuFile
        path: root.cpuPath
        onLoaded: {
            const v = Number(String(cpuFile.text()).trim()) / 1000;
            if (isFinite(v) && v > 0)
                root.cpu = v;
        }
    }
    FileView {
        id: nvmeFile
        path: root.wantsNvme ? root.nvmePath : ""
        onLoaded: {
            const v = Number(String(nvmeFile.text()).trim()) / 1000;
            if (!isFinite(v) || v <= 0)
                return;
            const d = root.drives.slice();
            // A SATA drive may come first in the list.
            const at = d.findIndex(x => x.name.startsWith("NVMe"));
            if (at >= 0)
                d[at] = Object.assign({}, d[at], {
                    value: v
                });
            else
                d.unshift({
                    name: "NVMe",
                    value: v,
                    limit: 70
                });
            root.drives = d;
        }
    }
    function readQuick() {
        if (root.cpuPath !== "")
            cpuFile.reload();
        if (root.nvmePath !== "" && root.wantsNvme)
            nvmeFile.reload();
    }

    readonly property bool slow: ShellState.quiet && root.watchers === 0
    Timer {
        // Every 10 s in game mode, and where the bar's reading takes a program
        // of its own; not at all while nobody sees the bar.
        interval: root.watchers === 0 && (root.slow || root.cpuPath === "") ? 10000 : 2000
        repeat: true
        running: root.active && !ShellState.retired && !(root.slow && Settings.o.gameStats === "off") && (root.watchers > 0 || (!AmbientClock.resting && !(root.vain && root.cpuPath === "" && !root.wantsNvme)))
        triggeredOnStart: true
        onTriggered: {
            // Without lm_sensors the kernel's files have to do.
            if (!root.bare && (root.watchers > 0 || root.cpuPath === ""))
                sensors.run(["sh", "-c", "command -v sensors >/dev/null 2>&1 && exec sensors -j; echo none"], text => {
                    if (String(text).trim() === "none")
                        root.bare = true;
                    else if (!root.parse(text))
                        root.readQuick();
                });
            else
                root.readQuick();
        }
    }
}
