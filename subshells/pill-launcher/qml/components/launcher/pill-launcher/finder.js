.pragma library

// The search behind the field: sums, apps and files.

// A sum knows + - * / ^ %, brackets and decimals. Returns null for anything that is
// not a finished sum, so names never match.
function evaluate(text) {
    var src = String(text).replace(/\s+/g, "").replace(/,/g, ".").replace(/[×x]/g, "*").replace(/[÷:]/g, "/");
    if (!/^[-+*\/^%().0-9]+$/.test(src) || !/[0-9].*[-+*\/^%]|\^/.test(src))
        return null;
    var at = 0;
    function fail() { throw new Error("unfinished"); }
    function atom() {
        if (src[at] === "(") {
            at++;
            var inner = sum();
            if (src[at++] !== ")") fail();
            return inner;
        }
        var number = /^(\d+\.?\d*|\.\d+)/.exec(src.slice(at));
        if (!number) fail();
        at += number[0].length;
        return Number(number[0]);
    }
    function percent() {
        var value = atom();
        // "20%" is 0.2, but "20%3" is a remainder
        while (src[at] === "%" && !/[0-9.(]/.test(src[at + 1] || "")) { at++; value /= 100; }
        return value;
    }
    function unary() {
        if (src[at] === "-") { at++; return -unary(); }
        if (src[at] === "+") { at++; return unary(); }
        var base = percent();
        if (src[at] === "^") { at++; return Math.pow(base, unary()); }
        return base;
    }
    function product() {
        var value = unary();
        while (src[at] === "*" || src[at] === "/" || src[at] === "%") {
            var op = src[at++], right = unary();
            value = op === "*" ? value * right : op === "/" ? value / right : value % right;
        }
        return value;
    }
    function sum() {
        var value = product();
        while (src[at] === "+" || src[at] === "-")
            value = src[at++] === "+" ? value + product() : value - product();
        return value;
    }
    try {
        var result = sum();
        return at === src.length && isFinite(result) ? Number(result.toPrecision(12)) : null;
    } catch (e) {
        return null;
    }
}

function words(text) { return String(text || "").toLowerCase(); }

// Lower is better, -1 is no match.
function rank(app, query) {
    var name = words(app.name);
    if (name === query) return 0;
    if (name.indexOf(query) === 0) return 1;
    if (name.split(/[\s\-_.]+/).some(function (w) { return w.indexOf(query) === 0; })) return 2;
    if (name.indexOf(query) >= 0) return 3;
    if (words(app.genericName).indexOf(query) >= 0) return 4;
    var keys = Array.from(app.keywords || []);
    return keys.some(function (k) { return words(k).indexOf(query) === 0; }) ? 5 : -1;
}

function search(apps, text) {
    var query = words(text).trim();
    return apps.map(function (app) { return { app: app, rank: query ? rank(app, query) : 0 }; })
        .filter(function (hit) { return hit.rank >= 0; })
        .sort(function (a, b) { return a.rank - b.rank || a.app.name.localeCompare(b.app.name); })
        .map(function (hit) { return hit.app; });
}

var KINDS = [
    ["description", /\.(pdf|docx?|odt|rtf|txt|md|tex|epub|pages)$/i],
    ["table_chart", /\.(xlsx?|ods|csv|numbers)$/i],
    ["slideshow", /\.(pptx?|odp|key)$/i],
    ["image", /\.(png|jpe?g|gif|webp|svg|bmp|avif|heic)$/i],
    ["movie", /\.(mp4|mkv|webm|mov|avi|m4v)$/i],
    ["music_note", /\.(mp3|flac|ogg|opus|wav|m4a)$/i],
    ["folder_zip", /\.(zip|tar|gz|xz|zst|7z|rar)$/i]
];

function parts(text) { return words(text).trim().split(/\s+/).filter(Boolean); }

// The longest word goes to fd, the others narrow its answer. Sums and single
// letters would match half the home folder.
function needle(text) {
    if (evaluate(text) !== null) return "";
    var best = parts(text).sort(function (a, b) { return b.length - a.length; })[0] || "";
    return best.length < 2 || best.indexOf("/") >= 0 ? "" : best;
}

// Names that start with the text first, documents before other files, folders last.
function files(paths, text, limit) {
    var wanted = parts(text);
    if (needle(text) === "") return [];
    return paths.map(function (raw) {
        var folder = raw.slice(-1) === "/", path = folder ? raw.slice(0, -1) : raw, cut = path.lastIndexOf("/");
        var name = path.slice(cut + 1), kind = -1;
        for (var i = 0; !folder && i < KINDS.length && kind < 0; i++)
            if (KINDS[i][1].test(name)) kind = i;
        return { name: name, path: path, parent: path.slice(0, cut) || "/",
            icon: folder ? "folder" : kind < 0 ? "draft" : KINDS[kind][0],
            rank: (words(name).indexOf(wanted[0]) === 0 ? 0 : 4) + (folder ? 3 : kind < 0 ? 2 : kind < 3 ? 0 : 1) };
    }).filter(function (file) {
        var name = words(file.name);
        return wanted.every(function (word) { return name.indexOf(word) >= 0; });
    }).sort(function (a, b) { return a.rank - b.rank || a.name.length - b.name.length || a.name.localeCompare(b.name); })
        .slice(0, limit);
}
