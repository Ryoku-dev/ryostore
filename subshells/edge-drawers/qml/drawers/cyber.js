.pragma library
// The marks the Cyber style is made of: armour plates with a circuit on them. Each is
// a list of lines, each line a list of [x, y], so that a strip can turn them to its edge.

// a solder pad, closed
function pad(x, y, r) {
    const out = [];
    for (let i = 0; i <= 12; i++) out.push([x + r * Math.cos(i * Math.PI / 6), y + r * Math.sin(i * Math.PI / 6)]);
    return out;
}
function box(x, y, w, h) { return [[x, y], [x + w, y], [x + w, y + h], [x, y + h], [x, y]]; }
// slanted bars from `x` to `end`, `h` high; `lean` is which way the top goes
function hatch(x, end, y, h, lean) {
    const out = [], slant = h * 0.6, from = lean > 0 ? x : x + slant;
    for (let i = from; i + 3.5 + (lean > 0 ? slant : 0) <= end; i += 7)
        out.push([[i, y + h], [i + lean * slant, y], [i + lean * slant + 3.5, y], [i + 3.5, y + h], [i, y + h]]);
    return out;
}
