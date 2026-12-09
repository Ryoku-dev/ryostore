.pragma library

// The calendar panel's dates. Pure; days are taken at noon so a clock change
// cannot skip one. Keys are "YYYY-MM-DD", as in Ryoku's events and holidays.

function pad(n) {
    return (n < 10 ? "0" : "") + n;
}

function key(date) {
    return date.getFullYear() + "-" + pad(date.getMonth() + 1) + "-" + pad(date.getDate());
}

function fromKey(text) {
    var p = String(text).split("-");
    return new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]), 12);
}

// A month `offset` months from the given one, as its first day.
function month(year, month0, offset) {
    return new Date(year, month0 + (offset || 0), 1, 12);
}

// ISO week number: the week of that week's Thursday.
function week(date) {
    var thursday = new Date(date.getFullYear(), date.getMonth(), date.getDate() + 3 - (date.getDay() + 6) % 7, 12);
    var start = new Date(thursday.getFullYear(), 0, 1, 12);
    return Math.floor(Math.round((thursday - start) / 86400000) / 7) + 1;
}

// The weeks that cover a month, the week starting on `first` (0 Sunday).
// [{ number, days: [{ key, day, out }] }]
function weeks(year, month0, first) {
    var lead = (new Date(year, month0, 1, 12).getDay() - first + 7) % 7;
    var count = Math.ceil((lead + new Date(year, month0 + 1, 0, 12).getDate()) / 7);
    var out = [];
    for (var w = 0; w < count; w++) {
        var days = [];
        var number = 0;
        for (var i = 0; i < 7; i++) {
            var d = new Date(year, month0, 1 - lead + w * 7 + i, 12);
            days.push({ key: key(d), day: d.getDate(), out: d.getMonth() !== month0 });
            if (d.getDay() === 4)
                number = week(d);
        }
        out.push({ number: number, days: days });
    }
    return out;
}

// Whole days from one key to another.
function between(a, b) {
    return Math.round((fromKey(b) - fromKey(a)) / 86400000);
}

// { day, days }: the day of the year and how long the year is.
function yearProgress(date) {
    var y = date.getFullYear();
    var start = new Date(y, 0, 1, 12);
    return {
        day: Math.round((new Date(y, date.getMonth(), date.getDate(), 12) - start) / 86400000) + 1,
        days: Math.round((new Date(y + 1, 0, 1, 12) - start) / 86400000)
    };
}

// The first holiday after `today` in a { key: [{ name }] } index, or null.
function nextHoliday(index, today) {
    var keys = Object.keys(index || {}).filter(function (k) { return k > today && index[k].length > 0; }).sort();
    return keys.length === 0 ? null
        : { key: keys[0], name: String(index[keys[0]][0].name || ""), days: between(today, keys[0]) };
}

// The holidays of one month: [{ day, name }].
function monthHolidays(index, year, month0) {
    var prefix = year + "-" + pad(month0 + 1) + "-";
    var out = [];
    Object.keys(index || {}).sort().forEach(function (k) {
        if (k.indexOf(prefix) !== 0)
            return;
        index[k].forEach(function (h) { out.push({ day: Number(k.slice(8)), name: String(h.name || "") }); });
    });
    return out;
}
