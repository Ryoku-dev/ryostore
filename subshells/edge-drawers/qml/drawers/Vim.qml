import QtQuick
import "notes.js" as Notes
import "vim.js" as V

// Vim's everyday keys for one TextEdit. Each key comes to key() before the
// editor sees it; in insert mode most are left to the editor. Every change goes
// through the editor, so undo is the editor's own.
//
// Not here on purpose: macros, registers, marks, search, `.` and a config.
QtObject {
    id: vim

    required property var edit
    required property var shared         // { reg, line, found }: the same for every note
    property bool on: false
    property string leaveKeys: ""         // two characters that leave insert mode, such as jk
    signal command(string line)          // what was typed after `:`

    property string mode: "insert"       // insert | normal | visual | lines | command
    readonly property bool visual: vim.mode === "visual" || vim.mode === "lines"
    property string line: ""             // being typed after `:`
    property string pending: ""          // a half-typed command, to show
    // the character under the cursor
    readonly property int spot: vim.visual ? vim.head : vim.edit.cursorPosition

    property int anchor: 0
    property int head: 0
    property int col: 0                  // that j and k keep to
    property string op: ""               // d c y
    property string wait: ""             // g f F t T i a: needs one more key
    property string count: ""
    property string opCount: ""

    onOnChanged: vim.reset()
    // a new note is ready for typing
    function reset() {
        vim.edit.deselect();
        vim.clear();
        vim.mode = vim.on && vim.edit.length > 0 ? "normal" : "insert";
        if (vim.mode === "normal") vim.go(vim.edit.cursorPosition);
    }
    function clear() { vim.op = ""; vim.wait = ""; vim.count = ""; vim.opCount = ""; vim.pending = ""; }
    function text() { return vim.edit.text; }

    // ── moving ──
    function go(at, keepCol) {
        const t = vim.text();
        // a selection may reach the line's break
        at = vim.visual ? Math.max(0, Math.min(at, t.length)) : V.rest(t, at);
        if (vim.visual) { vim.head = at; vim.select(); }
        else vim.edit.cursorPosition = at;
        if (!keepCol) vim.col = at - V.lineStart(t, at);
    }
    function select() {
        const t = vim.text(), a = Math.min(vim.anchor, vim.head), b = Math.max(vim.anchor, vim.head);
        const from = vim.mode === "lines" ? V.lineStart(t, a) : a, to = vim.mode === "lines" ? V.lineEnd(t, b) : Math.min(b + 1, t.length);
        // the cursor's end goes last, so that the page follows it
        if (vim.head < vim.anchor) vim.edit.select(to, from); else vim.edit.select(from, to);
    }
    function normal(at) { vim.mode = "normal"; vim.edit.deselect(); vim.clear(); vim.go(at); }
    function insert(at) { vim.mode = "insert"; vim.edit.deselect(); vim.clear(); vim.edit.cursorPosition = at; }

    // ── changing ──
    function keep(from, to, line, clipboard) {
        const t = vim.text();
        if (from === to && !line) return;
        vim.shared.reg = t.slice(from, to);
        vim.shared.line = line;
        if (clipboard && to > from) { vim.edit.select(from, to); vim.edit.copy(); vim.edit.deselect(); }
    }
    // from..to without `to`; `line` for the whole lines that they touch
    // `at` is where the cursor goes after y
    function apply(op, from, to, line, at) {
        const t = vim.text();
        if (at === undefined) at = from;
        if (line) { from = V.lineStart(t, from); to = V.lineEnd(t, to); }
        vim.keep(from, to, line, op === "y");
        if (op === "y") {
            vim.normal(at);
        } else if (op === "c") {
            vim.edit.deselect();
            vim.edit.remove(from, to);
            vim.insert(from);
        } else {
            if (line) { if (to < t.length) to++; else if (from > 0) from--; }
            vim.edit.deselect();
            vim.edit.remove(from, to);
            vim.normal(from);
            if (line) vim.go(V.firstWord(vim.text(), vim.edit.cursorPosition));
        }
    }
    function put(after, n) {
        const s = vim.shared;
        if (!s.reg && !s.line) return;
        // no more copies than a large note holds, or the shell would hang
        n = Math.max(1, Math.min(n, Math.floor(Notes.LARGE / (s.reg.length + 1))));
        let at = vim.edit.cursorPosition, t = vim.text();
        if (vim.visual) {
            const lines = vim.mode === "lines", reg = s.reg, was = s.line;
            const from = lines ? V.lineStart(t, vim.edit.selectionStart) : vim.edit.selectionStart, to = vim.edit.selectionEnd;
            vim.keep(from, to, lines, false);
            vim.edit.deselect();
            const split = was && !lines, put = (split ? "\n" : "") + Array(n).fill(reg).join(was ? "\n" : "") + (split && to < V.lineEnd(t, to) ? "\n" : "");
            vim.edit.remove(from, to);
            vim.edit.insert(from, put);
            vim.normal(was || lines ? V.firstWord(vim.text(), split ? from + 1 : from) : put.indexOf("\n") >= 0 ? from : from + put.length - 1);
        } else if (s.line) {
            const put = Array(n).fill(s.reg).join("\n");
            at = after ? V.lineEnd(t, at) : V.lineStart(t, at);
            vim.edit.insert(at, after ? "\n" + put : put + "\n");
            vim.normal(V.firstWord(vim.text(), after ? at + 1 : at));
        } else {
            const put = s.reg.repeat(n);
            if (after && at < V.lineEnd(t, at)) at++;
            vim.edit.insert(at, put);
            vim.normal(put.indexOf("\n") >= 0 ? at : at + put.length - 1);
        }
    }

    // Removing the first of `leaveKeys` is a step of its own for the editor.
    // These are the texts just before it, for undo and redo to pass over.
    property var slips: ({})
    function undo(n) { vim.steps(n, () => vim.edit.canUndo, () => vim.edit.undo()); }
    function redo(n) { vim.steps(n, () => vim.edit.canRedo, () => vim.edit.redo()); }
    function steps(n, can, step) {
        const typing = vim.mode === "insert";
        let was = null;
        while (n-- > 0 && can()) {
            was = vim.text();
            step();
            while (vim.slips[Qt.md5(vim.text())] && can()) step();
        }
        if (typing || was === null) return;
        // to where the last change starts
        const now = vim.text();
        let same = 0, all = Math.min(was.length, now.length);
        while (same < all) {
            const mid = Math.ceil((same + all) / 2);
            if (was.slice(0, mid) === now.slice(0, mid)) same = mid; else all = mid - 1;
        }
        vim.normal(same);
    }

    // ── keys ──
    property string last: ""             // typed just before, in insert mode
    property real lastWhen: 0
    property int lastAt: 0
    function typed(c) {
        const e = vim.edit, now = Date.now();
        if (vim.leaveKeys.length === 2 && c === vim.leaveKeys[1] && vim.last === vim.leaveKeys[0] && now - vim.lastWhen < 500
                && e.cursorPosition === vim.lastAt + 1 && e.selectionStart === e.selectionEnd && e.getText(vim.lastAt, vim.lastAt + 1) === vim.last) {
            vim.slips[Qt.md5(e.text)] = true;
            vim.last = "";
            e.remove(vim.lastAt, vim.lastAt + 1);
            vim.leave();
            return true;
        }
        vim.last = c; vim.lastWhen = now; vim.lastAt = e.selectionStart;
        return false;
    }
    function leave() {
        const at = vim.edit.cursorPosition;
        vim.normal(at > V.lineStart(vim.text(), at) ? at - 1 : at);
    }

    // True when the key was vim's.
    function key(event) {
        if (!vim.on || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return false;
        const esc = event.key === Qt.Key_Escape, c = event.text;
        if (vim.mode === "insert") {
            if (esc) { vim.leave(); return true; }
            return vim.typed(c);
        }
        if (vim.mode === "command") {
            if (esc || (event.key === Qt.Key_Backspace && vim.line === "")) vim.normal(vim.edit.cursorPosition);
            else if (event.key === Qt.Key_Backspace) vim.line = vim.line.slice(0, -1);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                const line = vim.line.trim();
                vim.normal(vim.edit.cursorPosition);
                vim.command(line);
            } else if (c >= " " && c !== "\x7f") vim.line += c;
            return true;
        }
        // selected with the mouse
        if (vim.mode === "normal" && vim.edit.selectionStart !== vim.edit.selectionEnd) {
            vim.anchor = vim.edit.selectionStart;
            vim.head = vim.edit.selectionEnd - 1;
            vim.mode = "visual";
        }
        if (esc) {
            if (vim.visual) vim.normal(vim.head);
            else if (vim.pending) vim.clear();
            else return false;
            return true;
        }
        if (vim.mode === "normal") {
            const at = V.rest(vim.text(), vim.edit.cursorPosition);
            if (at !== vim.edit.cursorPosition) vim.edit.cursorPosition = at;
        }
        const named = { [Qt.Key_Left]: "h", [Qt.Key_Backspace]: "h", [Qt.Key_Right]: "l", [Qt.Key_Down]: "j", [Qt.Key_Up]: "k",
            [Qt.Key_Home]: "0", [Qt.Key_End]: "$", [Qt.Key_Delete]: "x", [Qt.Key_Return]: "j", [Qt.Key_Enter]: "j" }[event.key];
        const k = named && !vim.wait ? named : c;
        if (!k) return false;                // Shift by itself, F5
        if (k >= " ") vim.press(k); else vim.clear();
        return true;
    }

    function press(k) {
        const t = vim.text(), at = vim.spot;
        if (!vim.wait && (/[1-9]/.test(k) || (k === "0" && vim.count))) { vim.count = (vim.count + k).slice(0, 5); vim.pending += k; return; }
        const n = Number(vim.count || 1) * Number(vim.opCount || 1), counted = vim.count !== "" || vim.opCount !== "";
        const wait = vim.wait;
        vim.wait = "";
        if (wait === "i" || wait === "a") {
            const r = V.object(t, at, wait === "a", k);
            if (!r) vim.clear();
            else if (vim.op) vim.apply(vim.op, r.from, r.to, false);
            else if (r.to > r.from) { vim.mode = "visual"; vim.anchor = r.from; vim.clear(); vim.go(r.to - 1); }
            return;
        }
        if (wait === "g") { if (k === "g") vim.moved(V.move(t, at, "gg", n, 0), k, n); else vim.clear(); return; }
        if (wait) {
            vim.shared.found = { key: wait, c: k };
            vim.look(wait, k, n, false);
            return;
        }
        if (k === "g" || "fFtT".indexOf(k) >= 0 || ((k === "i" || k === "a") && (vim.op || vim.visual))) { vim.wait = k; vim.pending += k; return; }
        if (k === ";" || k === ",") {
            const f = vim.shared.found;
            if (!f) { vim.clear(); return; }
            const swap = { f: "F", F: "f", t: "T", T: "t" };
            vim.look(k === ";" ? f.key : swap[f.key], f.c, n, true);
            return;
        }
        if ("dcy".indexOf(k) >= 0) {
            if (vim.visual) vim.applySelection(k);
            else if (!vim.op) { vim.op = k; vim.opCount = vim.count; vim.count = ""; vim.pending += k; }
            else if (vim.op !== k) vim.clear();
            else {
                const to = n > 1 ? V.move(t, V.lineStart(t, at), "j", n - 1, 0) : { to: at };
                if (to) vim.apply(k, at, to.to, true, at); else vim.clear();
            }
            return;
        }
        if (k === "G" && !counted) { vim.moved(V.move(t, at, "G", t.length + 1, 0), k, n); return; }
        if ("hl0^$webjkG".indexOf(k) >= 0) { vim.moved(V.move(t, at, k, n, vim.col), k, n); return; }
        if (vim.op) { vim.clear(); return; }

        const end = V.lineEnd(t, at);
        if (k === "v" || k === "V") {
            const mode = k === "v" ? "visual" : "lines";
            if (vim.mode === mode) { vim.normal(at); return; }
            if (!vim.visual) vim.anchor = at;
            vim.mode = mode;
            vim.clear();
            vim.go(at);
        }
        else if (k === ":") { vim.normal(at); vim.line = ""; vim.mode = "command"; }
        else if (k === "p" || k === "P") vim.put(k === "p", n);
        else if (k === "x" && vim.visual) vim.applySelection("d");
        else if (vim.visual) vim.clear();
        else if (k === "x") { if (end > at) vim.apply("d", at, Math.min(end, at + n), false); else vim.clear(); }
        else if (k === "D" || k === "C") vim.apply(k.toLowerCase(), at, V.move(t, at, "$", n, 0).to, false);
        else if (k === "i") vim.insert(at);
        else if (k === "a") vim.insert(Math.min(end, at + 1));
        else if (k === "I") { let i = V.lineStart(t, at); while (i < end && /\s/.test(t[i])) i++; vim.insert(i); }
        else if (k === "A") vim.insert(end);
        else if (k === "o") { vim.edit.insert(end, "\n"); vim.insert(end + 1); }
        else if (k === "O") { const s = V.lineStart(t, at); vim.edit.insert(s, "\n"); vim.insert(s); }
        else if (k === "u") vim.undo(n);
        else if (k === "U") vim.redo(n);
        else vim.clear();
    }
    function applySelection(op) {
        const lines = vim.mode === "lines", from = vim.edit.selectionStart, to = vim.edit.selectionEnd;
        vim.apply(op, from, to, lines, lines ? V.lineStart(vim.text(), from) : from);
    }
    function look(key, c, n, again) {
        const to = V.find(vim.text(), vim.spot, key, c, n, again);
        if (to < 0) vim.clear();
        else vim.moved({ to: to, on: key === "f" || key === "t" }, key, n);
    }
    function moved(m, key, n) {
        const t = vim.text(), at = vim.spot, op = vim.op;
        if (!m) { vim.clear(); return; }
        if (!op) {
            const updown = key === "j" || key === "k";
            vim.clear();
            vim.go(m.to, updown);
            if (key === "$") vim.col = 1e9;
            return;
        }
        if (m.line) { vim.apply(op, Math.min(at, m.to), Math.max(at, m.to), true); return; }
        let to = m.to + (m.on ? 1 : 0);
        if (key === "w") {
            // cw leaves the space after the word, and no dw reaches into the next line
            if (op === "c" && /\S/.test(t[at] || " ")) {
                let i = at - 1;
                const k = V.kind(t[at]);
                // the end of this word, even when on its last letter
                i = at; while (i + 1 < t.length && V.kind(t[i + 1]) === k) i++;
                to = V.times(V.endWord, t, i, n - 1) + 1;
            } else {
                const over = /\n\s*$/.exec(t.slice(at, to));
                if (over && over.index > 0) to = at + over.index;
            }
        }
        const from = Math.min(at, to);
        to = Math.min(Math.max(at, to), t.length);
        if (from === to && op !== "c") { vim.clear(); return; }
        // over several lines: one that ends before a line leaves that line be,
        // and one that covers whole lines takes them
        const indent = /^\s*$/.test(t.slice(V.lineStart(t, from), from));
        let lines = false;
        if (t.slice(from, to).indexOf("\n") >= 0) {
            if (!m.on && key !== "$" && to === V.lineStart(t, to) && !(key === "w" && to === t.length)) { to--; lines = indent; }
            if (op === "d" && indent && t.slice(from, to).indexOf("\n") >= 0 && /^\s*$/.test(t.slice(to, V.lineEnd(t, to)))) lines = true;
        }
        vim.apply(op, from, lines ? Math.max(from, to) : to, lines);
    }
}
