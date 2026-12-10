.pragma library

// Numbers, times and the month grid. No translation here: callers wrap the
// parts in their own strings.

function clamp01(v) {
    var n = Number(v);
    return isFinite(n) ? Math.max(0, Math.min(1, n)) : 0;
}

function percent(v) {
    return Math.round(clamp01(v) * 100);
}

// Track time: "2:14", "1:02:03".
function duration(seconds) {
    var s = Math.max(0, Math.floor(Number(seconds) || 0));
    var h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), r = s % 60;
    var two = function(n) { return (n < 10 ? "0" : "") + n; };
    return h > 0 ? h + ":" + two(m) + ":" + two(r) : m + ":" + two(r);
}

// Uptime as { text, args } for the catalog: "%1 d %2 h", "%1 h %2" or "%1 min".
function uptime(seconds) {
    var t = Math.max(0, Math.floor(Number(seconds) || 0));
    var d = Math.floor(t / 86400), h = Math.floor(t % 86400 / 3600), m = Math.floor(t % 3600 / 60);
    if (d > 0)
        return { text: "up %1 d %2 h", args: [d, h] };
    if (h > 0)
        return { text: "up %1 h %2", args: [h, (m < 10 ? "0" : "") + m] };
    return { text: "up %1 min", args: [m] };
}

// How long ago, as { text, args } for the catalog.
function ago(then, now) {
    var s = Math.max(0, Math.floor((Number(now) - Number(then)) / 1000));
    if (!isFinite(s) || s < 60)
        return { text: "now", args: [] };
    if (s < 3600)
        return { text: "%1 min", args: [Math.floor(s / 60)] };
    if (s < 86400)
        return { text: "%1 h", args: [Math.floor(s / 3600)] };
    return { text: "%1 d", args: [Math.floor(s / 86400)] };
}

// One decimal with the language's separator, without a trailing zero for whole
// numbers when `trim` is set.
function decimal(value, point, trim) {
    var out = (Math.round((Number(value) || 0) * 10) / 10).toFixed(1);
    if (trim && out.slice(-2) === ".0")
        out = out.slice(0, -2);
    return point && point !== "." ? out.replace(".", point) : out;
}

// Memory from KiB: "190 MB", "2.1 GB".
function memory(kib, point) {
    var mb = (Number(kib) || 0) / 1024;
    return mb >= 1000 ? decimal(mb / 1024, point) + " GB" : Math.round(mb) + " MB";
}

// Network rate from bytes per second.
function rate(bytes, point) {
    var b = Math.max(0, Number(bytes) || 0);
    if (b >= 1048576)
        return decimal(b / 1048576, point) + " MB/s";
    if (b >= 1024)
        return Math.round(b / 1024) + " KB/s";
    return Math.round(b) + " B/s";
}

// Six weeks of day numbers (0 for a blank), the week starting on `first`
// (0 Sunday, 1 Monday ...). Trailing empty weeks are left out.
function monthGrid(year, month, first) {
    var lead = (new Date(year, month, 1).getDay() - first + 7) % 7;
    var days = new Date(year, month + 1, 0).getDate();
    var cells = [];
    for (var i = 0; i < lead; i++)
        cells.push(0);
    for (var d = 1; d <= days; d++)
        cells.push(d);
    while (cells.length % 7 !== 0)
        cells.push(0);
    return cells;
}

// Weekday numbers of the grid's columns.
function weekdays(first) {
    var out = [];
    for (var i = 0; i < 7; i++)
        out.push((first + i) % 7);
    return out;
}

// The date `offset` days after `from`, at noon so a clock change cannot skip one.
function dayAfter(from, offset) {
    return new Date(from.getFullYear(), from.getMonth(), from.getDate() + offset, 12);
}

// "sex." and "sexta-feira" read as "sex" and "sexta" in the design.
function shortDayName(name) {
    return String(name || "").replace(/\.$/, "").replace(/-feira$/i, "");
}

// A history with one more point, at most `limit` long.
function push(history, value, limit) {
    var out = (history || []).slice(-(limit - 1));
    out.push(clamp01(value));
    return out;
}
