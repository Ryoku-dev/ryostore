.pragma library

// Readers for the command output and files the panels use.

// RES of top: KiB, or a number with an m, g or t suffix.
function kib(text) {
    var m = /^([\d.]+)([kmgt]?)$/i.exec(String(text || ""));
    if (!m)
        return 0;
    var scale = { "": 1, k: 1, m: 1024, g: 1048576, t: 1073741824 };
    return Number(m[1]) * scale[m[2].toLowerCase()];
}

// The busiest processes of the last frame of `top -b -n 2` (LC_ALL=C). Rows of
// the same program are added up. CPU is a share of the whole machine.
function processes(text, cores, limit) {
    var lines = String(text || "").split("\n");
    var head = -1;
    for (var i = lines.length - 1; i >= 0; i--)
        if (/^\s*PID\s/.test(lines[i])) {
            head = i;
            break;
        }
    if (head < 0)
        return [];
    var columns = lines[head].trim().split(/\s+/);
    var cpuAt = columns.indexOf("%CPU"), resAt = columns.indexOf("RES"), nameAt = columns.indexOf("COMMAND");
    if (cpuAt < 0 || resAt < 0 || nameAt < 0)
        return [];
    var byName = {};
    for (var j = head + 1; j < lines.length; j++) {
        var cells = lines[j].trim().split(/\s+/);
        if (cells.length <= nameAt)
            continue;
        var name = cells.slice(nameAt).join(" ");
        if (name === "top")
            continue;
        var row = byName[name] || (byName[name] = { name: name, cpu: 0, mem: 0 });
        row.cpu += (Number(cells[cpuAt]) || 0) / Math.max(1, cores || 1);
        row.mem += kib(cells[resAt]);
    }
    return Object.keys(byName).map(function(k) { return byName[k]; })
        .sort(function(a, b) { return b.cpu - a.cpu || b.mem - a.mem; })
        .slice(0, limit);
}

// Logical CPUs, from /proc/cpuinfo.
function cores(cpuinfo) {
    var found = String(cpuinfo || "").match(/^processor\s*:/gm);
    return found ? found.length : 1;
}

// `ip -j route get <address>`: the interface and source address in use.
function route(json) {
    try {
        var row = JSON.parse(json)[0];
        return { device: String(row.dev || ""), address: String(row.prefsrc || "") };
    } catch (e) {
        return { device: "", address: "" };
    }
}

function counts(text) {
    try {
        var data = JSON.parse(text);
        return data !== null && typeof data === "object" && !Array.isArray(data) ? data : {};
    } catch (e) {
        return {};
    }
}

// The apps opened most, from the launchers' usage files ({ "<id>": count }).
// `apps` is [{id, name, ...}]; apps never opened are left out.
function mostUsed(apps, usages, limit) {
    var total = {};
    for (var i = 0; i < usages.length; i++)
        for (var id in usages[i])
            total[id] = (total[id] || 0) + (Number(usages[i][id]) || 0);
    return (apps || []).filter(function(a) { return total[a.id] > 0; })
        .sort(function(a, b) { return total[b.id] - total[a.id] || a.name.localeCompare(b.name); })
        .slice(0, limit);
}

// The window title without the app name at its end ("Page - Firefox").
function subtitle(title, app) {
    var t = String(title || "").trim();
    var a = String(app || "").trim().toLowerCase();
    if (!a)
        return t;
    var cut = t.replace(/\s+[-–—|·]\s+[^-–—|·]*$/, "");
    if (cut !== t && t.slice(cut.length).toLowerCase().indexOf(a) >= 0)
        t = cut;
    return t.toLowerCase() === a ? "" : t;
}

// Wi-Fi networks to offer: one per name, without the one in use, strongest first.
function networks(accessPoints, activeSsid, limit) {
    var best = {};
    for (var i = 0; accessPoints && i < accessPoints.length; i++) {
        var p = accessPoints[i];
        if (!p || !p.ssid || p.ssid === activeSsid)
            continue;
        if (!best[p.ssid] || (p.strength || 0) > (best[p.ssid].strength || 0))
            best[p.ssid] = p;
    }
    return Object.keys(best).map(function(k) {
        var p = best[k];
        var secured = !!(p.security && p.security !== "None");
        return {
            ssid: String(p.ssid), bssid: String(p.bssid || ""), strength: p.strength || 0,
            secured: secured, saved: p.saved === true, needsPassword: secured && p.saved !== true
        };
    }).sort(function(a, b) { return b.strength - a.strength; }).slice(0, limit);
}

// WMO weather code -> condition, as an English catalog key.
function condition(code) {
    if (code === 0)
        return "Clear";
    if (code === 45 || code === 48)
        return "Fog";
    if (code >= 95)
        return "Thunder";
    if ((code >= 71 && code <= 77) || code === 85 || code === 86)
        return "Snow";
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82))
        return "Rain";
    return "Cloudy";
}
