.pragma library
// The keys as the panes write them in their lower line ("⏎ Copy  ^p Pin  n/p Month"), read back so they can be pressed.
var named = { "⏎": Qt.Key_Return, "␣": Qt.Key_Space, "space": Qt.Key_Space, "⇥": Qt.Key_Tab, "tab": Qt.Key_Tab, "esc": Qt.Key_Escape,
    "←": Qt.Key_Left, "→": Qt.Key_Right, "↑": Qt.Key_Up, "↓": Qt.Key_Down, "+": Qt.Key_Plus, "-": Qt.Key_Minus, "/": Qt.Key_Slash,
    "[": Qt.Key_BracketLeft, "]": Qt.Key_BracketRight, "|": Qt.Key_Bar }

// The keys in one word: "←→" and "n/p" are two, "a-z" is none.
function split(word) {
    var ctrl = word.length > 1 && word[0] === "^" ? 1 : 0
    var rest = word.slice(ctrl)
    var one = function (i) { return { sign: word.slice(0, ctrl) + rest[i], at: i > 0 ? ctrl + i : 0, long: i > 0 ? 1 : ctrl + 1 } }
    if (rest.length > 1 && /^[←→↑↓]+$/.test(rest)) return rest.split("").map(function (c, i) { return one(i) })
    if (/^.\/.$/.test(rest)) return [one(0), one(2)]
    return rest.length === 1 || named[rest.toLowerCase()] ? [{ sign: word, at: 0, long: word.length }] : []
}
// Where each key of a line stands, in cells. What a key does presses it too: of two, the one that goes on.
function pieces(line) {
    var out = [], from = 0
    line.split("  ").forEach(function (hint) {
        var words = hint.trim(), start = from + hint.indexOf(words), space = words.indexOf(" ")
        var head = space < 0 ? words : words.slice(0, space)
        var keys = split(head)
        if (keys.length === 1) out.push({ at: start, text: words, words: words, sign: keys[0].sign })
        else if (keys.length > 1) {
            keys.forEach(function (key) { out.push({ at: start + key.at, text: head.slice(key.at, key.at + key.long), words: words, sign: key.sign }) })
            var on = keys.find(function (key) { return key.sign.endsWith("→") }) || keys[0]
            if (space > 0) out.push({ at: start + space + 1, text: words.slice(space + 1), words: words, sign: on.sign })
        }
        from += hint.length + 2
    })
    return out
}
// The press itself, for whoever answers a key event.
function event(sign) {
    var ctrl = sign.length > 1 && sign[0] === "^"
    var name = (ctrl ? sign.slice(1) : sign).toLowerCase()
    var letter = /^[a-z0-9]$/.test(name)
    if (!letter && !named[name]) return null
    return { key: letter ? name.toUpperCase().charCodeAt(0) : named[name], text: ctrl ? "" : name === "space" || name === "␣" ? " " : name.length === 1 && !/[←→↑↓⏎⇥]/.test(name) ? name : "",
        modifiers: ctrl ? Qt.ControlModifier : Qt.NoModifier, accepted: false }
}
