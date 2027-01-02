.pragma library

// Calendar rules, no I/O. A day is a "YYYY-MM-DD" key, so days compare and
// sort as text. Dates are made at noon: midnight does not exist on some days
// when the clocks change.

function _two(n) { return (n < 10 ? "0" : "") + n; }
function key(d) { return d.getFullYear() + "-" + _two(d.getMonth() + 1) + "-" + _two(d.getDate()); }
function date(key) {
    const p = key.split("-").map(Number);
    return new Date(p[0], p[1] - 1, p[2], 12);
}

function isKey(s) { return typeof s === "string" && /^\d{4}-\d{2}-\d{2}$/.test(s) && key(date(s)) === s; }

function addDays(from, n) {
    const d = date(from);
    d.setDate(d.getDate() + n);
    return key(d);
}
// the same day n months on, or that month's last day
function addMonths(from, n) {
    const d = date(from);
    const last = new Date(d.getFullYear(), d.getMonth() + n + 1, 0, 12);
    last.setDate(Math.min(d.getDate(), last.getDate()));
    return key(last);
}

// The month `day` is in, as six weeks so its height never changes.
// firstDay: the week's first day, 0 for Sunday.
function month(day, firstDay) {
    const first = day.slice(0, 8) + "01";
    const start = addDays(first, -((date(first).getDay() - firstDay + 7) % 7));
    const out = [];
    for (let i = 0; i < 42; i++) {
        const k = addDays(start, i);
        out.push({ key: k, day: Number(k.slice(8)), inMonth: k.slice(0, 7) === day.slice(0, 7) });
    }
    return out;
}

// what parseEntry would read as this event
function entryLine(e) { return (e.time ? e.time + (e.endTime ? "-" + e.endTime : "") + " " : "") + e.text; }

// "14:00 dentist", "14:00-15:00 dentist" or just "dentist" (all day)
function parseEntry(line) {
    const s = line.trim();
    const m = s.match(/^(\d{1,2}):(\d{2})(?:\s*[-\u2013]\s*(\d{1,2}):(\d{2}))?\s+(.+)$/);
    const ok = (h, min) => h === undefined || h === "" || (Number(h) < 24 && Number(min) < 60);
    if (!m || !ok(m[1], m[2]) || !ok(m[3], m[4])) return { time: "", endTime: "", text: s };
    return { time: _two(Number(m[1])) + ":" + m[2], endTime: m[3] ? _two(Number(m[3])) + ":" + m[4] : "", text: m[5] };
}
