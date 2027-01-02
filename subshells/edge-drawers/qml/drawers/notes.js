.pragma library

// a path as the address of its file
function url(path) { return path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/"); }

// Rules for notes, no I/O.

var LARGE = 1000000;   // typing starts to lag above this

function isNote(path) { return /\.(md|txt)$/i.test(path); }
function dirOf(path) { return path.slice(0, path.lastIndexOf("/")) || "/"; }
// whether it is in a hidden folder somewhere below `dir`
function hidden(path, dir) { return path.slice(dir.length).split("/").slice(0, -1).some(p => p.startsWith(".")); }
function nameOf(path) { return path.slice(path.lastIndexOf("/") + 1); }
function stemOf(path) { return nameOf(path).replace(/\.(md|txt)$/i, ""); }
function expand(path, home) { return path === "~" || path.startsWith("~/") ? home + path.slice(1) : path; }
function folder(typed, home) { return expand(typed, home).replace(/(.)\/+$/, "$1"); }
// what is wrong with a folder the user typed, or ""
function folderProblem(typed) { return typed === "" || /^(\/|~\/|~$)/.test(typed) ? "" : "A folder starts with / or ~/"; }
// what is wrong with the keys that are to leave vim's insert mode, or ""
function escapeProblem(keys) { return /^([!-~]{2})?$/.test(keys) ? "" : "It takes two characters, such as jk"; }
function shorten(path, home) { return home && path.startsWith(home + "/") ? "~" + path.slice(home.length) : path; }

// a note's first line with something on it, without Markdown's marks
function title(text) {
    const m = text.slice(0, 2000).match(/^.*[^\s#>*+\-=].*$/m);
    return m ? m[0].replace(/^[\s#>*+\-]+(?:\[[ xX]\]\s*)?/, "").trim().slice(0, 60) : "";
}
// A file name from it. Leaves out what Linux, Windows or Obsidian refuse.
function fileName(text) {
    return cleanName(title(text)) || "Note";
}
// one the user typed, as a file name without its ending; "" if nothing is left
function cleanName(typed) {
    return typed.replace(/\.(md|txt)$/i, "").replace(/[\/\\:*?"<>|#^\[\]\x00-\x1f\x7f]/g, " ").replace(/\s+/g, " ").slice(0, 100).replace(/^[. ]+|[. ]+$/g, "");
}
function endOf(path) { return path.slice(dirOf(path).length).replace(/^.*(\.[^.]*)$/, "$1"); }
// `stem` in `dir`, numbered if `taken(path)` says it is; a .md unless told
function freePath(dir, stem, taken, end) {
    for (let n = 1; ; n++) {
        const p = dir + "/" + stem + (n > 1 ? " " + n : "") + (end || ".md");
        if (!taken(p)) return p;
    }
}

// Where a typed path points: { path } or { error }. A folder (ends in "/")
// gets the note's own name; a name without an ending gets .md.
function target(typed, home, text) {
    let p = expand(typed.trim(), home);
    if (!p.startsWith("/")) return { error: "Start the path with / or ~/" };
    if (p.endsWith("/")) p += fileName(text);
    if (!/\.[a-z0-9]{1,5}$/i.test(nameOf(p))) p += ".md";
    return isNote(p) ? { path: p } : { error: "Notes are .md or .txt files" };
}

// Markdown as it is shown. Images become links: loading one could tell a
// website that the note was opened.
function readable(text) { return text.replace(/!\[/g, "[").replace(/<(?=\/?[a-z])/gi, "&lt;"); }

function size(bytes) { return (bytes / 1000000).toFixed(1) + " MB"; }

// Holds a very long run without a space. Breaking one into lines takes time
// that grows with its square (seconds a key at 200 KB), so it is left whole.
function solid(text) { return /\S{4000}/.test(text); }
