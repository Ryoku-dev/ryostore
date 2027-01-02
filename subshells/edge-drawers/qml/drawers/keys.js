.pragma library
// The keys of a page. What is matched is the text the help shows, so the two cannot
// differ. A page's `keys` is [[title, [entry, ...]], ...]; an entry is
//
//   keys    "Ctrl+L / Ctrl+H, Right / Left": alternatives, each one key or several that
//           differ in what they do. "Ctrl+1 to 9" is nine
//   does    what the help says of it
//   run     gets which of the several it was, from 0
//   when    for the keys that only count at times
//   twice   gives what is at stake, or "" for nothing: run only on the second press (Twice.qml)
//   also    what else does it, for the help: the mouse, or a field that takes the key itself

const NAMES = { "/": "Slash", ",": "Comma", Enter: "Return" };
const MODS = { Ctrl: Qt.ControlModifier, Shift: Qt.ShiftModifier, Alt: Qt.AltModifier };

function read(text) {
    const held = text.split("+"), name = held.pop();
    return { key: Qt["Key_" + (NAMES[name] || name.replace(" ", ""))], mods: held.reduce((sum, m) => sum | MODS[m], 0) };
}
function several(text) {
    const range = /^(.*)(\d) to (\d)$/.exec(text);
    if (!range) return text.split(" / ");
    const out = [];
    for (let n = Number(range[2]); n <= Number(range[3]); n++) out.push(range[1] + n);
    return out;
}
function all(entry) { return (entry.keys || "").split(", ").filter(t => t).map(t => several(t).map(read)); }
function shown(entry) { return [entry.keys && entry.twice ? entry.keys + " twice" : entry.keys, entry.also].filter(t => t).join(", "); }

// Does what `event` is for, and says if there was anything. A key written alone also
// counts with others held, unless those have an entry of their own.
function handle(event, sections, sure) {
    if (sure) sure.seen(event);
    const back = event.key === Qt.Key_Backtab;
    const key = back ? Qt.Key_Tab : event.key === Qt.Key_Enter ? Qt.Key_Return : event.key;
    const held = event.modifiers & (MODS.Ctrl | MODS.Shift | MODS.Alt) | (back ? MODS.Shift : 0);
    const entries = [].concat(...sections.map(s => s[1])).filter(e => e.run);
    for (const mods of held ? [held, 0] : [0]) {
        for (const e of entries) {
            const at = all(e).map(some => some.findIndex(k => k.key === key && k.mods === mods)).find(i => i >= 0);
            if (at === undefined || (e.when && !e.when())) continue;
            event.accepted = true;
            const what = e.twice ? e.twice() : "";
            if (!e.twice || (what && sure.press(what, event))) e.run(at);
            return true;
        }
    }
    return false;
}
