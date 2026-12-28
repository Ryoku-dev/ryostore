.pragma library

// A keyboard as Settings draws it, and the shortcuts of the compositor as keys of it. A key is [what the compositor calls
// it, what is written on it, its width in cells, its code (xkb)]; a modifier has no code, and a key with no name is only drawn.
var rows = [
    [["Escape", "esc", 3, 9], ["F1", "f1", 3, 67], ["F2", "f2", 3, 68], ["F3", "f3", 3, 69], ["F4", "f4", 3, 70], ["F5", "f5", 3, 71], ["F6", "f6", 3, 72], ["F7", "f7", 3, 73], ["F8", "f8", 3, 74], ["F9", "f9", 3, 75], ["F10", "f10", 3, 76], ["F11", "f11", 3, 95], ["F12", "f12", 3, 96]],
    [["grave", "`", 3, 49], ["1", "1", 3, 10], ["2", "2", 3, 11], ["3", "3", 3, 12], ["4", "4", 3, 13], ["5", "5", 3, 14], ["6", "6", 3, 15], ["7", "7", 3, 16], ["8", "8", 3, 17], ["9", "9", 3, 18], ["0", "0", 3, 19], ["Minus", "-", 3, 20], ["Equal", "=", 3, 21], ["BackSpace", "←", 7, 22]],
    [["Tab", "tab", 5, 23], ["Q", "q", 3, 24], ["W", "w", 3, 25], ["E", "e", 3, 26], ["R", "r", 3, 27], ["T", "t", 3, 28], ["Y", "y", 3, 29], ["U", "u", 3, 30], ["I", "i", 3, 31], ["O", "o", 3, 32], ["P", "p", 3, 33], ["BracketLeft", "[", 3, 34], ["BracketRight", "]", 3, 35], ["Backslash", "\\", 5, 51]],
    [["", "caps", 6, 66], ["A", "a", 3, 38], ["S", "s", 3, 39], ["D", "d", 3, 40], ["F", "f", 3, 41], ["G", "g", 3, 42], ["H", "h", 3, 43], ["J", "j", 3, 44], ["K", "k", 3, 45], ["L", "l", 3, 46], ["Semicolon", ";", 3, 47], ["Apostrophe", "'", 3, 48], ["Return", "enter", 8, 36]],
    [["Shift", "shift", 8, 0], ["Z", "z", 3, 52], ["X", "x", 3, 53], ["C", "c", 3, 54], ["V", "v", 3, 55], ["B", "b", 3, 56], ["N", "n", 3, 57], ["M", "m", 3, 58], ["Comma", ",", 3, 59], ["Period", ".", 3, 60], ["Slash", "/", 3, 61], ["Shift", "shift", 10, 0]],
    [["Ctrl", "ctrl", 5, 0], ["Mod", "super", 6, 0], ["Alt", "alt", 4, 0], ["Space", "space", 41, 65]]
]
var beside = [["Print", "print", 5, 107, 62, 0], ["Insert", "ins", 5, 118, 62, 1], ["Home", "home", 5, 110, 68, 1], ["Page_Up", "pgup", 5, 112, 74, 1], ["Delete", "del", 5, 119, 62, 2], ["End", "end", 5, 115, 68, 2], ["Page_Down", "pgdn", 5, 117, 74, 2],
    ["Up", "↑", 5, 111, 68, 4], ["Left", "←", 5, 113, 62, 5], ["Down", "↓", 5, 116, 68, 5], ["Right", "→", 5, 114, 74, 5]]
// Where the letters of a layout are not where English has them.
var moved = { fr: { Q: "A", W: "Z", A: "Q", Z: "W", Semicolon: "M", M: "Comma" }, de: { Y: "Z", Z: "Y" } }
var like = { fr: "fr", be: "fr", de: "de", at: "de", ch: "de", cz: "de", sk: "de", hu: "de", si: "de", hr: "de", rs: "de", ba: "de" }
function keys(layout) {
    var turned = moved[like[String(layout || "").split(",")[0]]] || {}, out = []
    rows.forEach(function (row, line) {
        var x = 0
        row.forEach(function (key) {
            var name = turned[key[0]] || key[0]
            out.push({ name: name, says: name === key[0] ? key[1] : name === "Comma" ? "," : name.toLowerCase(), wide: key[2], code: key[3], x: x, line: line, mod: key[3] === 0 })
            x += key[2] + 1
        })
    })
    beside.forEach(function (key) { out.push({ name: key[0], says: key[1], wide: key[2], code: key[3], x: key[4], line: key[5], mod: false, away: true }) })
    return out
}

var order = ["Mod", "Super", "Ctrl", "Alt", "Shift"]
// `mod` is what Mod stands for: a key that names it by its own name is a Mod one.
function parts(combo, mod) {
    var list = String(combo || "").split("+").filter(function (part) { return part.length > 0 }), key = list.pop() || ""
    var mods = list.map(function (part) {
        var name = part === "Control" ? "Ctrl" : part === "Win" || part === "Logo" ? "Super" : part
        return name === "Mod" || name === mod ? "Mod" : name
    }).filter(function (name, i, all) { return all.indexOf(name) === i })
    mods.sort(function (a, b) { return order.indexOf(a) - order.indexOf(b) })
    return { mods: mods, key: key }
}
function id(combo, mod) { var one = parts(combo, mod); return one.mods.join("+") + "|" + one.key.toLowerCase() }
function join(mods, key) { return mods.slice().sort(function (a, b) { return order.indexOf(a) - order.indexOf(b) }).concat([key]).join("+") }
// An action as written: spacing and Niri's closing semicolon say nothing.
function plain(action) { return String(action || "").trim().replace(/;$/, "").replace(/\s+/g, " ") }

var signs = { grave: "`", minus: "-", equal: "=", bracketleft: "[", bracketright: "]", backslash: "\\", semicolon: ";", apostrophe: "'", comma: ",", period: ".", slash: "/", page_up: "PgUp", page_down: "PgDn", up: "↑", down: "↓", left: "←", right: "→",
    xf86audioraisevolume: "Vol +", xf86audiolowervolume: "Vol -", xf86audiomute: "Mute", xf86audiomicmute: "Mic", xf86audioplay: "Play", xf86audiopause: "Pause", xf86audionext: "Next", xf86audioprev: "Prev", xf86audiostop: "Stop",
    xf86monbrightnessup: "Light +", xf86monbrightnessdown: "Light -", wheelscrolldown: "Wheel ↓", wheelscrollup: "Wheel ↑", wheelscrollleft: "Wheel ←", wheelscrollright: "Wheel →" }
function says(key) { return signs[String(key).toLowerCase()] || String(key).replace(/^XF86/, "").replace(/_/g, " ") }
