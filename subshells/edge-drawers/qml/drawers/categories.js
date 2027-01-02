.pragma library
// Rules for the names of categories, no I/O. TaskStore and NoteStore both hold a
// list of them, and CategoryRow and its menu work with either:
//
//   categories                      the names, in order
//   category                        the one shown, "" for all
//   showCategory(name)
//   addCategory(name, done)         done() once it is there
//   renameCategory(name, to)
//   dropCategory(name)              what is in it goes back to having none
//   holds(name)                     whether anything is in it
//   dropContents(name)              deletes it with what is in it, for one undo
//   orderCategories(names)
//
// Those that take a typed name return what is wrong with it, or "".

var MAX = 32;

// what is wrong with `typed`, as a new name or as another one for `was`
function problem(typed, names, was) {
    const s = typed.trim(), low = s.toLowerCase();
    if (s === "") return "Type a name";
    if (s.startsWith(".")) return "It can't start with a dot";
    if (/[\/\x00-\x1f]/.test(s)) return "It can't have a / in it";
    if (low === "all" || names.some(n => n !== was && n.toLowerCase() === low)) return "There is already one";
    return "";
}

// `names` with `name` before the one at `at`
function moved(names, name, at) {
    const out = names.slice(), from = names.indexOf(name);
    if (from < 0) return out;
    out.splice(from, 1);
    out.splice(at > from ? at - 1 : at, 0, name);
    return out;
}

// what there is, in the order that was kept; new ones come last, by name
function ordered(there, kept) {
    const known = kept.filter((n, i) => there.indexOf(n) >= 0 && kept.indexOf(n) === i);
    return known.concat(there.filter(n => known.indexOf(n) < 0).sort((a, b) => a.localeCompare(b)));
}
