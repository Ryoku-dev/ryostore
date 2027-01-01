pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// GPU readings. NVIDIA through one long-lived nvidia-smi in loop mode, AMD
// and Intel through the kernel's files (gpu.sh). Read only while something
// on screen shows them, and never so that a sleeping card wakes.
Singleton {
    id: root

    property string vendor: ""      // "nvidia" | "amd" | "intel" | ""
    property string name: ""
    property bool named: false
    property real util: 0           // 0..1
    property real temp: 0
    property real tempLimit: 90
    property real memUsed: 0        // MiB
    property real memTotal: 0       // MiB
    property real clock: 0          // MHz
    property real power: 0          // W
    property real powerLimit: 0     // W
    property real fan: -1           // %
    property string pstate: ""
    property string driver: ""
    property string card: ""        // its folder under /sys/class/drm
    property bool dozes: false      // an NVIDIA card that sleeps when unused
    property bool asleep: false
    readonly property string script: String(Qt.resolvedUrl("gpu.sh")).replace("file://", "")
    readonly property bool available: root.vendor !== ""

    property int watchers: 0
    readonly property bool slow: ShellState.quiet && root.watchers === 0
    // With nobody at the screen, or no bar to be seen, only a panel asks.
    readonly property bool active: !ShellState.retired && root.available && (root.watchers > 0 || (!AmbientClock.resting && (Settings.o.statGpu || Settings.o.tempSensor === "gpu"))) && !(root.slow && Settings.o.gameStats === "off")

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
    }

    function num(v, fallback) {
        const n = parseFloat(v);
        return isFinite(n) ? n : fallback;
    }

    function rest() {
        root.asleep = true;
        root.util = root.temp = root.memUsed = root.clock = root.power = 0;
        root.fan = -1;
        root.pstate = "";
    }

    function parseNvidia(line) {
        if (String(line).trim() === "asleep") {
            root.rest();
            return;
        }
        const f = String(line).split(",").map(s => s.trim());
        if (f.length < 11)
            return;
        root.asleep = false;
        root.name = f[0];
        root.util = root.num(f[1], 0) / 100;
        root.temp = root.num(f[2], 0);
        root.memUsed = root.num(f[3], 0);
        root.memTotal = root.num(f[4], 0);
        root.clock = root.num(f[5], 0);
        root.power = root.num(f[6], 0);
        root.powerLimit = root.num(f[7], 0);
        root.fan = root.num(f[8], -1);
        root.pstate = f[9];
        root.driver = f[10];
    }

    // Intel tells how long the card has rested: the last answer, to compare.
    property var before: null
    function pollCard() {
        query.run(["sh", root.script, "read", root.card].concat(root.named ? ["named"] : []), text => {
            const v = {};
            for (const l of String(text).split("\n")) {
                const at = l.indexOf(" ");
                if (at > 0)
                    v[l.slice(0, at)] = l.slice(at + 1).trim();
            }
            // Asked once, and only of a card that is awake.
            if (v.name)
                root.name = v.name;
            else if (root.name === "")
                root.name = root.vendor === "amd" ? "AMD GPU" : "Intel GPU";
            if (!v.asleep && v.at !== undefined)
                root.named = true;
            if (v.asleep) {
                root.before = null;
                root.rest();
                return;
            }
            root.asleep = false;
            root.temp = root.num(v.temp, 0) / 1000;
            const crit = root.num(v.crit, 0) / 1000;
            root.tempLimit = crit > 50 && crit < 130 ? crit : 90;
            root.memUsed = root.num(v.used, 0) / 1048576;
            root.memTotal = root.num(v.total, 0) / 1048576;
            root.clock = v.hz !== undefined ? root.num(v.hz, 0) / 1e6 : root.num(v.mhz, 0);
            root.power = root.num(v.power, 0) / 1e6;
            root.powerLimit = root.num(v.cap, 0) / 1e6;
            root.fan = v.pwm !== undefined ? root.num(v.pwm, 0) / 2.55 : -1;
            if (v.busy !== undefined) {
                root.util = root.num(v.busy, 0) / 100;
            } else if (root.num(v.rested, 0) > 0) {
                // A counter still at nought is one the kernel does not keep.
                const now = {
                    at: root.num(v.at, 0) * 1000,
                    rested: root.num(v.rested, 0)
                }, was = root.before;
                if (was && now.at > was.at)
                    root.util = Math.max(0, Math.min(1, 1 - (now.rested - was.rested) / (now.at - was.at)));
                root.before = now;
            }
        });
    }

    // NVIDIA: one nvidia-smi that opens the driver once and prints a line
    // every two seconds, instead of a new process and a new driver session
    // for every reading. It stops when nothing shows GPU data.
    readonly property bool nvWanted: root.active && root.vendor === "nvidia"
    onNvWantedChanged: nvLoop.running = root.nvWanted
    // A new period needs a new loop: stop it, the retry below starts it.
    onSlowChanged: {
        if (nvLoop.running)
            nvLoop.running = false;
    }

    Process {
        id: nvLoop
        command: root.dozes ? ["sh", root.script, "doze", root.card, "10"] : ["nvidia-smi", "-i", "0", "--query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total,clocks.gr,power.draw,power.limit,fan.speed,pstate,driver_version", "--format=csv,noheader,nounits", "-l", root.slow ? "10" : "2"]
        stdout: SplitParser {
            onRead: line => root.parseNvidia(line)
        }
        onExited: {
            if (root.nvWanted)
                nvRetry.restart();
        }
    }

    // If the driver drops the loop, try again a little later.
    Timer {
        id: nvRetry
        interval: 5000
        onTriggered: {
            if (root.nvWanted && !nvLoop.running)
                nvLoop.running = true;
        }
    }

    Cmd {
        id: query
    }
    Cmd {
        id: detect
    }

    Timer {
        // Every 10 s in game mode.
        interval: root.slow ? 10000 : 2000
        repeat: true
        running: root.active && root.vendor !== "nvidia"
        triggeredOnStart: true
        onTriggered: root.pollCard()
    }

    Component.onCompleted: detect.run(["sh", root.script, "find"], text => {
        const line = String(text).trim(), at = line.indexOf(" ");
        const kind = at > 0 ? line.slice(0, at) : line;
        root.card = at > 0 ? line.slice(at + 1) : "";
        root.dozes = kind === "doze";
        if (kind === "nvidia") {
            // The slowdown temperature is the meaningful limit for the meter.
            namer.run(["nvidia-smi", "-q", "-d", "TEMPERATURE"], t => {
                const m = String(t).match(/GPU Slowdown Temp\s*:\s*(\d+)/);
                if (m)
                    root.tempLimit = Number(m[1]);
            });
        }
        root.vendor = root.dozes ? "nvidia" : kind;
    })

    Cmd {
        id: namer
    }
}
