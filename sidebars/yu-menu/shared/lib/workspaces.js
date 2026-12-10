.pragma library

// The workspace row of one monitor, from the window manager's list
// ({id, name, index, active, occupied, urgent, special, output}).

var KANJI = ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"];
var RUNES = ["ᚠ", "ᚢ", "ᚦ", "ᚨ", "ᚱ", "ᚲ", "ᚷ", "ᚹ", "ᚺ", "ᚾ"];
var MINIMUM = 5;

function numberOf(w) {
    var named = Number(w.name);
    if (Number.isInteger(named) && named > 0)
        return named;
    var index = Number(w.index);
    return Number.isInteger(index) && index > 0 ? index : 0;
}

// The slots of `output`. With workspaces on several monitors only this
// monitor's are shown. With one monitor the row is padded to `count` numbers
// (five, as the design has it), since a window manager may only report the used
// ones. With fewer than five asked for, empty workspaces past that are left out.
function slots(list, output, count) {
    var most = count > 0 ? count : MINIMUM;
    var all = [];
    var outputs = {};
    for (var i = 0; list && i < list.length; i++) {
        var w = list[i];
        if (!w || w.special === true)
            continue;
        all.push(w);
        if (w.output)
            outputs[w.output] = true;
    }
    var mine = all.filter(function(w) { return !output || !w.output || w.output === output; });
    var out = mine.map(function(w) {
        return {
            id: String(w.id !== undefined && w.id !== "" ? w.id : w.name),
            number: numberOf(w),
            name: String(w.name || ""),
            active: w.active === true,
            occupied: w.occupied === true,
            urgent: w.urgent === true
        };
    });
    if (Object.keys(outputs).length <= 1) {
        var seen = {};
        out.forEach(function(s) { seen[s.number] = true; });
        for (var n = 1; n <= most; n++)
            if (!seen[n])
                out.push({ id: String(n), number: n, name: String(n), active: false, occupied: false, urgent: false });
    }
    out.sort(function(a, b) {
        if (a.number && b.number)
            return a.number - b.number;
        if (a.number || b.number)
            return a.number ? -1 : 1;
        return a.name.localeCompare(b.name);
    });
    // asked for fewer than the design's five: empty ones past that many go
    if (most >= MINIMUM)
        return out;
    return out.filter(function(s, i) { return i < most || s.active || s.occupied || s.urgent; });
}

function active(list) {
    for (var i = 0; list && i < list.length; i++)
        if (list[i].active)
            return list[i];
    return null;
}

// The slot one step (wheel notch) away from the active one, wrapping around.
function neighbour(list, step) {
    if (!list || list.length === 0)
        return null;
    var at = 0;
    for (var i = 0; i < list.length; i++)
        if (list[i].active)
            at = i;
    var n = list.length;
    return list[((at + step) % n + n) % n];
}

// "kanji" or "runes"; past ten, or for a named workspace, the plain label.
function glyph(set, slot) {
    var table = set === "runes" ? RUNES : KANJI;
    if (slot.number >= 1 && slot.number <= table.length)
        return table[slot.number - 1];
    return slot.number ? String(slot.number) : slot.name.slice(0, 2);
}

// "02"
function label(slot) {
    if (!slot)
        return "";
    if (!slot.number)
        return slot.name;
    return (slot.number < 10 ? "0" : "") + slot.number;
}

// Window rectangles as fractions of the monitor, for the miniature. Without
// geometry the windows share the width in equal columns.
function miniature(windows, screen) {
    var list = windows || [];
    var usable = screen && screen.width > 0 && screen.height > 0
        && list.every(function(w) { return w.width > 0 && w.height > 0; });
    return list.map(function(w, i) {
        if (!usable)
            return { id: w.id, title: w.title, x: i / list.length, y: 0, width: 1 / list.length, height: 1 };
        var x = Math.max(0, Math.min(1, (w.x - screen.x) / screen.width));
        var y = Math.max(0, Math.min(1, (w.y - screen.y) / screen.height));
        return {
            id: w.id, title: w.title, x: x, y: y,
            width: Math.max(0.04, Math.min(1 - x, w.width / screen.width)),
            height: Math.max(0.04, Math.min(1 - y, w.height / screen.height))
        };
    });
}
