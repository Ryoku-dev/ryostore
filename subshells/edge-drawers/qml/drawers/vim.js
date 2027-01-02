.pragma library

// Where vim's keys go in a text. No state and no I/O: Vim.qml asks, and does.
// A place is an offset; in normal mode it is that of the character under the
// cursor.

function lineStart(t, at) { return at <= 0 ? 0 : t.lastIndexOf("\n", at - 1) + 1; }
function lineEnd(t, at) { const i = t.indexOf("\n", at); return i < 0 ? t.length : i; }
// the last place the cursor can rest on in this line
function lastIn(t, at) { return Math.max(lineStart(t, at), lineEnd(t, at) - 1); }
function rest(t, at) { return Math.min(Math.max(0, at), lastIn(t, Math.max(0, Math.min(at, t.length)))); }
function firstWord(t, at) {
    let i = lineStart(t, at);
    const end = lineEnd(t, at);
    while (i < end && /\s/.test(t[i])) i++;
    return i < end ? i : lastIn(t, at);
}

// 0 space, 1 word, 2 other
function kind(c) {
    if (c === undefined || /\s/.test(c)) return 0;
    // Qt's engine knows no \p{L}: beyond ASCII all are letters but the marks
    return /[A-Za-z0-9_]/.test(c) || (c >= "\u00c0" && !/[\u00d7\u00f7\u2000-\u2bff\u3000-\u303f\uff00-\uff0f]/.test(c)) ? 1 : 2;
}
function emptyLine(t, i) { return t[i] === "\n" && (i === 0 || t[i - 1] === "\n"); }

function nextWord(t, at) {
    let i = at;
    const k = kind(t[i]);
    if (k) while (i < t.length && kind(t[i]) === k) i++;
    else i++;
    while (i < t.length && kind(t[i]) === 0 && !emptyLine(t, i)) i++;
    return Math.min(i, t.length);
}
function backWord(t, at) {
    let i = at - 1;
    while (i > 0 && kind(t[i]) === 0 && !emptyLine(t, i)) i--;
    if (i <= 0) return 0;
    const k = kind(t[i]);
    if (k) while (i > 0 && kind(t[i - 1]) === k) i--;
    return i;
}
function endWord(t, at) {
    let i = at + 1;
    while (i < t.length && kind(t[i]) === 0) i++;
    if (i >= t.length) return t.length;
    const k = kind(t[i]);
    while (i + 1 < t.length && kind(t[i + 1]) === k) i++;
    return i;
}

// One of the three above, n times, or until it gets no further: n can be billions.
function times(step, t, at, n) {
    for (let next; n > 0 && (next = step(t, at)) !== at; n--) at = next;
    return at;
}

// The nth `c` in this line for f F t T, or -1. `again` is a repeat with ; or ,
// where t must not stay stuck before the same one.
function find(t, at, key, c, n, again) {
    const ahead = key === "f" || key === "t", till = key === "t" || key === "T", step = ahead ? 1 : -1;
    const from = lineStart(t, at), end = lineEnd(t, at);
    let i = at + (again && till && t[at + step] === c ? step : 0);
    while (n > 0) {
        i += step;
        if (i < from || i >= end) return -1;
        if (t[i] === c) n--;
    }
    return till ? i - step : i;
}

// Where a move goes: { to, line: takes whole lines, on: takes the character it
// lands on }, or null. `col` is the column that j and k keep to.
function move(t, at, key, n, col) {
    const start = lineStart(t, at), end = lineEnd(t, at);
    let i = at;
    switch (key) {
    case "h": return { to: Math.max(start, at - n) };
    case "l": return { to: Math.min(end, at + n) };
    case "0": return { to: start };
    case "^": return { to: firstWord(t, at) };
    case "$":
        if (n > 1 && end >= t.length) return null;
        for (i = end; n > 1 && i < t.length; n--) i = lineEnd(t, i + 1);
        return { to: i };
    case "w": return { to: times(nextWord, t, i, n) };
    case "b": return { to: times(backWord, t, i, n) };
    case "e": return { to: times(endWord, t, i, n), on: true };
    case "j":
    case "k":
        i = start;
        for (; n > 0; n--) {
            // as far as there are lines
            const next = key === "j" ? lineEnd(t, i) + 1 : i === 0 ? t.length + 1 : lineStart(t, i - 1);
            if (next > t.length) break;
            i = next;
        }
        if (i === start) return null;
        return { to: Math.min(i + col, lineEnd(t, i)), line: true };
    case "gg":
    case "G":
        for (i = 0; n > 1; n--) { const e = lineEnd(t, i); if (e >= t.length) break; i = e + 1; }
        return { to: firstWord(t, i), line: true };
    }
    return null;
}

// iw aw, i" a" and so on: { from, to } without `to`, or null.
function object(t, at, around, c) {
    const start = lineStart(t, at), end = lineEnd(t, at);
    if (c === "w") {
        const same = i => i >= start && i < end && kind(t[i]) === kind(t[at]);
        let a = at, b = at;
        if (at >= end) return { from: at, to: at };
        while (same(a - 1)) a--;
        while (same(b)) b++;
        if (around) {
            const space = i => i >= start && i < end && kind(t[i]) === 0;
            if (kind(t[at]) === 0) { const k = kind(t[b]); while (b < end && kind(t[b]) === k) b++; }
            else if (space(b)) while (space(b)) b++;
            else while (space(a - 1)) a--;
        }
        return { from: a, to: b };
    }
    if ("\"'`".indexOf(c) >= 0) {
        // pairs are counted from the start of the line
        const marks = [];
        for (let i = start; i < end; i++) if (t[i] === "\\") i++; else if (t[i] === c) marks.push(i);
        for (let i = 0; i + 1 < marks.length; i += 2)
            if (at <= marks[i + 1]) return around ? { from: marks[i], to: marks[i + 1] + 1 } : { from: marks[i] + 1, to: marks[i + 1] };
        return null;
    }
    const pair = ["()b", "[]", "{}B", "<>"].find(p => p.indexOf(c) >= 0);
    if (!pair) return null;
    const open = pair[0], close = pair[1];
    let a = at, b, deep = 0;
    if (t[a] === close) a--;
    for (; a >= 0; a--) { if (t[a] === close) deep++; else if (t[a] === open && deep-- === 0) break; }
    // around nothing: the next one in this line
    if (a < 0) { a = t.indexOf(open, at); if (a < 0 || a >= end) return null; }
    for (b = a + 1, deep = 0; b < t.length; b++) { if (t[b] === open) deep++; else if (t[b] === close && deep-- === 0) break; }
    if (b >= t.length) return null;
    return around ? { from: a, to: b + 1 } : { from: a + 1, to: b };
}
