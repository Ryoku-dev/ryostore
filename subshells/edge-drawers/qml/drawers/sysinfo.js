.pragma library
// What the system drawer shows, from bin/edge-drawers-sysinfo's text. No I/O.
//
// parse(text)        one snapshot: counters, sizes and sensor values
// diff(prev, cur)    what needs two snapshots: CPU %, network speed, top
//                    processes. prev may be null (the first tick after opening).

function _num(v) { const n = Number(v); return isFinite(n) ? n : null; }

function _sections(text) {
    const out = {};
    let cur = null;
    for (const line of text.split("\n")) {
        if (line.charAt(0) === "@") {
            const sp = line.indexOf(" ");
            const name = sp < 0 ? line.slice(1) : line.slice(1, sp);
            cur = { arg: sp < 0 ? "" : line.slice(sp + 1), lines: [] };
            // several batteries: keep the first
            if (!(name in out)) out[name] = cur;
        } else if (cur && line.length > 0) {
            cur.lines.push(line);
        }
    }
    return out;
}

function _cpu(sec) {
    if (!sec || sec.lines.length === 0) return null;
    const f = sec.lines[0].trim().split(/\s+/).slice(1).map(Number);
    // user nice system idle iowait irq softirq steal (guest is inside user)
    const total = f.slice(0, 8).reduce((a, b) => a + (b || 0), 0);
    return { total: total, idle: (f[3] || 0) + (f[4] || 0) };
}

function _mem(sec) {
    if (!sec) return null;
    const kv = {};
    for (const l of sec.lines) { const m = l.match(/^(\w+):\s+(\d+)/); if (m) kv[m[1]] = Number(m[2]) * 1024; }
    return kv.MemTotal ? { total: kv.MemTotal, avail: kv.MemAvailable || 0 } : null;
}

function _net(sec) {
    if (!sec || sec.lines.length === 0) return null;
    let rx = 0, tx = 0;
    for (const l of sec.lines) { const f = l.split(/\s+/); rx += Number(f[1]) || 0; tx += Number(f[2]) || 0; }
    return { rx: rx, tx: tx };
}

// /proc/<pid>/stat: the name is in brackets and may hold spaces and brackets,
// so the fields are counted from the last ")"
function _procs(sec, page) {
    const out = {};
    if (!sec) return out;
    for (const l of sec.lines) {
        const open = l.indexOf(" ("), close = l.lastIndexOf(")");
        if (open < 0 || close < open) continue;
        const f = l.slice(close + 2).split(" ");   // f[0] is field 3, the state
        out[l.slice(0, open)] = {
            name: l.slice(open + 2, close),
            ticks: (Number(f[11]) || 0) + (Number(f[12]) || 0),   // utime + stime
            start: Number(f[19]) || 0,                             // starttime
            rss: (Number(f[21]) || 0) * page
        };
    }
    return out;
}

// one row per block device, at its shortest mount; boot partitions, network
// shares, FUSE mounts, zram and loop devices left out. Null when df took too
// long and there is no section: not known, which is not the same as none
function _disks(sec) {
    if (!sec) return null;
    const byDev = {};
    for (const l of sec.lines) {
        const f = l.trim().split(/\s+/);
        if (f.length < 5) continue;
        const mount = f.slice(4).join(" ");
        if (mount === "/boot" || mount.indexOf("/boot/") === 0 || mount === "/efi") continue;
        const d = { dev: f[0], size: Number(f[2]) || 0, used: Number(f[3]) || 0, mount: mount };
        if (d.size <= 0 || d.dev.indexOf("/dev/") !== 0 || /^\/dev\/(zram|loop)/.test(d.dev)) continue;
        if (!byDev[d.dev] || d.mount.length < byDev[d.dev].mount.length) byDev[d.dev] = d;
    }
    return Object.keys(byDev).map(k => byDev[k]).sort((a, b) => a.mount.length - b.mount.length || (a.mount < b.mount ? -1 : 1));
}

function _battery(sec) {
    if (!sec) return null;
    const kv = {};
    for (const l of sec.lines) { const i = l.indexOf("="); if (i > 0) kv[l.slice(0, i).replace("POWER_SUPPLY_", "")] = l.slice(i + 1).trim(); }
    if (kv.PRESENT === "0") return null;
    // micro-units: uW, uWh, uA, uAh, uV
    const volts = (_num(kv.VOLTAGE_NOW) || 0) / 1e6;
    let watts = _num(kv.POWER_NOW);
    watts = watts !== null ? watts / 1e6 : ((_num(kv.CURRENT_NOW) || 0) / 1e6) * volts;
    const now = _num(kv.ENERGY_NOW) !== null ? kv.ENERGY_NOW / 1e6 : (_num(kv.CHARGE_NOW) || 0) / 1e6 * volts;
    const full = _num(kv.ENERGY_FULL) !== null ? kv.ENERGY_FULL / 1e6 : (_num(kv.CHARGE_FULL) || 0) / 1e6 * volts;
    const status = kv.STATUS || "Unknown";
    let left = null;
    if (watts > 0 && status === "Discharging") left = Math.round(now / watts * 60);
    else if (watts > 0 && status === "Charging") left = Math.round(Math.max(0, full - now) / watts * 60);
    return { charge: _num(kv.CAPACITY), status: status, watts: Math.round(watts * 10) / 10, minutesLeft: left };
}

// the best CPU temperature the machine offers, in degrees C
function _cpuTemp(sec) {
    if (!sec) return null;
    const rank = [["coretemp", /^Package/], ["k10temp", /^Tctl|^Tdie/], ["zenpower", /^Tctl|^Tdie/],
                  ["k10temp", null], ["coretemp", null], ["cpu_thermal", null], ["acpitz", null]];
    const rows = sec.lines.map(l => l.split("|"));
    for (const r of rank) {
        const hit = rows.find(f => f[0] === r[0] && (r[1] === null || r[1].test(f[1] || "")) && _num(f[2]) !== null);
        if (hit) return Number(hit[2]) / 1000;
    }
    return null;
}

// the first discrete GPU that can report: NVIDIA or AMD
function _gpu(sec) {
    if (!sec || sec.lines.length === 0) return null;
    const f = sec.lines[0].split("|");
    const nums = (f[2] || "").split(",").map(v => v.trim() === "" ? null : _num(v.trim()));
    // runtime power management off ("unsupported") means the GPU is always on
    const awake = f[1] !== "suspended" && f[1] !== "suspending";
    return {
        kind: f[0],
        state: awake ? "awake" : "asleep",
        usage: awake && nums.length > 0 ? nums[0] : null,
        temp: awake && nums.length > 1 ? nums[1] : null
    };
}

function parse(text) {
    const s = _sections(text || "");
    const conf = s.conf ? s.conf.arg.split(" ").map(Number) : [100, 1, 4096];
    return {
        clk: conf[0] || 100, cpus: conf[1] || 1,
        uptime: s.uptime ? Number(s.uptime.arg) : 0,
        cpu: _cpu(s.stat), mem: _mem(s.mem), net: _net(s.net),
        procs: _procs(s.procs, conf[2] || 4096),
        disks: _disks(s.df), battery: _battery(s.battery),
        cpuTemp: _cpuTemp(s.temps), gpu: _gpu(s.gpu)
    };
}

function _round(v) { return Math.round(v * 10) / 10; }

// what needs two snapshots. Rates are null on the first tick, and when no
// time has passed; counters that went down (a reset) count as no traffic.
function diff(prev, cur) {
    const dt = prev ? cur.uptime - prev.uptime : 0;
    const out = { cpu: null, down: null, up: null, top: [] };
    if (!prev || !(dt > 0)) return out;
    if (prev.cpu && cur.cpu) {
        const total = cur.cpu.total - prev.cpu.total;
        const idle = cur.cpu.idle - prev.cpu.idle;
        if (total > 0) out.cpu = _round(Math.max(0, Math.min(100, (total - idle) / total * 100)));
    }
    if (prev.net && cur.net) {
        out.down = Math.max(0, cur.net.rx - prev.net.rx) / dt;
        out.up = Math.max(0, cur.net.tx - prev.net.tx) / dt;
    }
    // share of the whole machine; a pid only counts against the same process
    // (same start time) seen last tick
    const capacity = dt * cur.clk * cur.cpus;
    const rows = [];
    for (const pid in cur.procs) {
        const a = prev.procs[pid], b = cur.procs[pid];
        if (!a || a.start !== b.start) continue;
        const d = b.ticks - a.ticks;
        if (d > 0) rows.push({ pid: pid, name: b.name, cpu: _round(Math.min(100, d / capacity * 100)), rss: b.rss });
    }
    rows.sort((x, y) => y.cpu - x.cpu || y.rss - x.rss);
    out.top = rows.slice(0, 3);
    return out;
}

// whether to warn about the battery: nearly empty, and nothing fills it
function batteryLow(b) {
    return !!b && b.charge !== null && b.charge < 15 && b.status !== "Charging";
}

// ── graphs ──
var SPAN = 30;      // readings in a graph, one a second
function push(list, v) { return list.concat([v === null ? 0 : v]).slice(-SPAN); }
// how much of the line from before still fits beside what was read since
function before(old, now) { return now.length >= SPAN ? [] : old.slice(now.length - SPAN); }
// the percentage at the top of a graph: the lowest step that all of it fits under,
// so that an idle machine is not a flat line on the floor
function top(values) {
    const most = Math.max(0, ...values);
    return [10, 25, 50].find(step => most <= step) || 100;
}
