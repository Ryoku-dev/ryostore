.pragma library

// App filtering, ranking and categories. Pure functions: an app here is a plain
// object {id, name, generic, comment, keywords, categories}.
// A label is the English key of lib/strings.js: whoever shows it translates it.
var CATEGORIES = [
    { id: "all", label: "All", match: [] },
    { id: "dev", label: "Dev", match: ["Development"] },
    { id: "media", label: "Media", match: ["AudioVideo", "Audio", "Video", "Graphics"] },
    { id: "games", label: "Games", match: ["Game"] },
    { id: "system", label: "System", match: ["System", "Settings", "Utility"] }
];

// Lower case without accents, same length as the input for Latin text, so a
// match position is valid on the original string.
function fold(s) {
    return String(s || "").toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
}

function inCategory(app, categoryId) {
    const cat = CATEGORIES.find(c => c.id === categoryId);
    if (!cat || cat.match.length === 0)
        return true;
    const own = app.categories || [];
    return cat.match.some(m => own.indexOf(m) >= 0);
}

function counts(apps) {
    const out = {};
    for (const c of CATEGORIES)
        out[c.id] = apps.filter(a => inCategory(a, c.id)).length;
    return out;
}

// 0 means no match. Name matches beat keyword and description matches.
function score(app, q) {
    const name = fold(app.name);
    const at = name.indexOf(q);
    if (at === 0)
        return 100;
    if (at > 0)
        return /[\s\-_.]/.test(name.charAt(at - 1)) ? 80 : 60;
    if (fold(app.generic).indexOf(q) >= 0)
        return 40;
    if ((app.keywords || []).some(k => fold(k).indexOf(q) === 0))
        return 30;
    if (fold(app.id).indexOf(q) >= 0)
        return 20;
    if (q.length > 2 && fold(app.comment).indexOf(q) >= 0)
        return 10;
    return 0;
}

// Apps in a category, filtered by the query. Usage breaks ties, then the name.
function rank(apps, query, categoryId, usage) {
    const q = fold(String(query || "").trim());
    const used = a => (usage && usage[a.id]) || 0;
    return apps.filter(a => inCategory(a, categoryId))
        .map(a => ({ app: a, score: q ? score(a, q) : 1 }))
        .filter(r => r.score > 0)
        .sort((x, y) => y.score - x.score || used(y.app) - used(x.app)
            || x.app.name.localeCompare(y.app.name))
        .map(r => r.app);
}

// Where the query sits in a title: {start, length}, length 0 for none.
function matchRange(title, query) {
    const q = fold(String(query || "").trim());
    const at = q ? fold(title).indexOf(q) : -1;
    return at < 0 ? { start: 0, length: 0 } : { start: at, length: q.length };
}

function escapeHtml(s) {
    return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

// StyledText with the match wrapped: coloured when a colour is given, else
// underlined.
function highlight(title, query, color) {
    const t = String(title);
    const r = matchRange(t, query);
    if (r.length === 0)
        return escapeHtml(t);
    const open = color ? "<font color=\"" + color + "\">" : "<u>";
    const close = color ? "</font>" : "</u>";
    return escapeHtml(t.slice(0, r.start)) + open
        + escapeHtml(t.slice(r.start, r.start + r.length)) + close
        + escapeHtml(t.slice(r.start + r.length));
}

// File paths, best first: names that start with the query, then shallow ones.
function rankFiles(paths, query, limit) {
    const q = fold(String(query || "").trim());
    return paths.filter(p => p.length > 0)
        .map(p => {
            const name = fold(p.slice(p.lastIndexOf("/") + 1));
            return { path: p, late: name.indexOf(q) === 0 ? 0 : 1, depth: p.split("/").length };
        })
        .sort((a, b) => a.late - b.late || a.depth - b.depth || a.path.localeCompare(b.path))
        .slice(0, limit)
        .map(r => r.path);
}

// Keyboard travel over `tiles` grid cells followed by full-width rows.
// Returns the new index, clamped.
function move(index, dx, dy, tiles, cols, total) {
    if (total <= 0)
        return 0;
    let next = index;
    if (dx !== 0)
        next = index + dx;
    else if (dy > 0)
        next = index >= tiles ? index + 1
            : index + cols < tiles ? index + cols
            : Math.floor(index / cols) < Math.floor((tiles - 1) / cols) ? tiles - 1
            : tiles;
    else if (dy < 0)
        next = index > tiles ? index - 1
            : index === tiles ? Math.max(0, tiles - 1)
            : index - cols >= 0 ? index - cols : index;
    if (next >= total)
        return dy > 0 && index < tiles ? index : total - 1;
    return Math.max(0, next);
}
