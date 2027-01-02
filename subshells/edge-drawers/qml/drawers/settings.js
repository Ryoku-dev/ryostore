.pragma library
// How settings combine. No I/O: Main.qml owns the stored copy and the writer.
//
// defaults: { layout: {...}, shared: { key: v }, drawers: { <id>: { key: v } } }
// stored:   the settings file: the layout whole under "layout" (see
//           layout.js), the settings every drawer shares as flat keys,
//           and each drawer's own as one object under its id
// pending:  unsaved edits: "layout" for the whole layout, "key" for a shared
//           setting, "<id>/key" for one of a drawer's

// one value: of another type than the default it is a mistake in the file, except a
// number written as a text
function _pick(def, v) {
    if (v === undefined || v === null) return def;
    if (typeof def === "number" && typeof v === "string") return v.trim() === "" || !isFinite(Number(v)) ? def : Number(v);
    return typeof v === typeof def ? v : def;
}

// { layout, shared, <id>: {...} } with every known key filled; a drawer's
// settings include the shared ones. `given` are shared ones that are not ours to store
function resolve(defaults, stored, pending, given) {
    const out = { layout: _pick(defaults.layout, "layout" in pending ? pending.layout : stored.layout), shared: Object.assign({}, given) };
    for (const k in defaults.shared || {})
        out.shared[k] = _pick(defaults.shared[k], k in pending ? pending[k] : stored[k]);
    for (const id in defaults.drawers) {
        const s = stored[id] && typeof stored[id] === "object" ? stored[id] : {};
        const pre = id + "/";
        const cfg = {};
        for (const k in defaults.drawers[id]) {
            const v = (pre + k) in pending ? pending[pre + k] : s[k];
            cfg[k] = _pick(defaults.drawers[id][k], v);
        }
        out[id] = Object.assign(cfg, out.shared);
    }
    return out;
}

function _storedValue(stored, key) {
    const i = key.indexOf("/");
    if (i < 0) return stored[key];
    const obj = stored[key.slice(0, i)];
    return obj && typeof obj === "object" ? obj[key.slice(i + 1)] : undefined;
}
function _same(a, b) {
    return typeof a === "object" || typeof b === "object" ? JSON.stringify(a) === JSON.stringify(b) : String(a) === String(b);
}

// what to change in the stored settings: the layout and shared settings that
// changed, and each changed drawer's whole object (it carries the rest along)
function changes(stored, pending) {
    const out = {};
    for (const k in pending) {
        if (_same(_storedValue(stored, k), pending[k])) continue;
        const i = k.indexOf("/");
        if (i < 0) { out[k] = pending[k]; continue; }
        const id = k.slice(0, i);
        if (!out[id]) out[id] = Object.assign({}, stored[id] && typeof stored[id] === "object" ? stored[id] : {});
        out[id][k.slice(i + 1)] = pending[k];
    }
    return out;
}

// the edits the stored copy does not carry yet
function settle(stored, pending) {
    const out = {};
    for (const k in pending)
        if (!_same(_storedValue(stored, k), pending[k])) out[k] = pending[k];
    return out;
}
