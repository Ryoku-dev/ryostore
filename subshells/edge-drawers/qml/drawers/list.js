.pragma library
// What the task and event lists have in common, with no I/O, so it can be
// tested on its own.

// Reads a list's file. `clean(item)` gives an item with every field it needs, or
// null for one that makes no sense. `damaged` means something in the file could
// not be kept, so it must be backed up before anything is written over it.
function parse(raw, clean) {
    if (String(raw || "").trim() === "") return { items: [], damaged: false, unreadable: false };
    let data;
    try { data = JSON.parse(raw); } catch (e) { data = null; }
    if (!Array.isArray(data)) return { items: [], damaged: true, unreadable: true };
    const good = data.map(e => e && typeof e === "object" && typeof e.text === "string" ? clean(e) : null).filter(e => e);
    return { items: good, damaged: good.length !== data.length, unreadable: false };
}

function newId() { return Date.now().toString(36) + Math.floor(Math.random() * 1e6).toString(36); }

// Splits out the items `drop` matches, remembering where each one was.
function take(items, drop) {
    const kept = [], taken = [];
    items.forEach((t, i) => { if (drop(t)) taken.push({ item: t, index: i }); else kept.push(t); });
    return { kept: kept, taken: taken };
}

// Puts taken items back where they were, or as near as the list now allows.
function putBack(items, taken) {
    const out = items.slice();
    for (const e of taken)
        if (!out.some(t => t.id === e.item.id)) out.splice(Math.min(e.index, out.length), 0, e.item);
    return out;
}

// The row to select after moving by `delta`; -1 is the text field above the list.
function step(index, delta, count) {
    if (index < 0 && delta < 0) return -1;
    return Math.max(-1, Math.min(index + delta, count - 1));
}
