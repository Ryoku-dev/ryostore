import QtQuick
import QtTest
import "../qml/drawers"

// Vim's keys on a real TextEdit. `|` marks the cursor. What each should do is
// checked against vim itself by tests/run-vim.
Item {
    id: stage
    width: 400; height: 300
    TextEdit {
        id: edit
        anchors.fill: parent
        Keys.onPressed: event => { if (vim.key(event)) event.accepted = true; }
    }
    TextEdit { id: clip; visible: false }
    Vim { id: vim; edit: edit; shared: ({ reg: "", line: false, found: null }); on: true; leaveKeys: "jk"; onCommand: line => stage.said = line }
    property string said: ""
    TestCase {
        id: t
        name: "Vim"
        when: windowShown
        function start(marked) {
            const at = marked.indexOf("|");
            vim.shared.reg = ""; vim.shared.line = false; vim.shared.found = null;
            edit.text = marked.replace("|", "");
            edit.forceActiveFocus();
            vim.mode = "normal"; vim.clear();
            vim.go(at);
        }
        function keys(s) {
            for (const c of s) if (c === "\x1b") keyClick(Qt.Key_Escape); else if (c === "\n") keyClick(Qt.Key_Return); else keyClick(c);
        }
        function now() { const at = vim.spot; return edit.text.slice(0, at) + "|" + edit.text.slice(at); }

        function test_keys_data() {
            return [
                ["|one two", "w", "one |two"], ["one two|", "b", "one |two"], ["|one two", "e", "on|e two"],
                ["|one, two", "w", "one|, two"], ["|a\n\nb", "w", "a\n|\nb"],
                ["  one |two", "0", "|  one two"], ["  one |two", "^", "  |one two"], ["|one two", "$", "one tw|o"],
                ["|a\nbb\nc", "G", "a\nbb\n|c"], ["a\nbb\n|c", "gg", "|a\nbb\nc"], ["|a\nbb\nc", "2G", "a\n|bb\nc"],
                ["lon|g\na\nlong", "jj", "long\na\nlon|g"], ["|a.b.c", "2f.", "a.b|.c"], ["|a.b.c", "f.;", "a.b|.c"], ["|a.b.c", "t.;", "a.|b.c"],
                ["a.b.|c", "F.", "a.b|.c"], ["|a.b.c", "f.;,", "a|.b.c"],
                ["|one two", "dw", "|two"], ["one |two\nx", "dw", "one| \nx"], ["|one two three", "d2w", "|three"], ["|one two three", "2dw", "|three"],
                ["a\n|b\nc", "dd", "a\n|c"], ["a\n|b", "dd", "|a"], ["|a\nb\nc\nd", "3dd", "|d"], ["|a", "dd", "|"], ["a\n|b\nc", "dk", "|c"],
                ["one |two", "D", "one| "], ["|abc", "x", "|bc"], ["ab|c", "x", "a|b"], ["|a.b", "df.", "|b"], ["|a.b", "dt.", "|.b"],
                ["one t|wo x", "diw", "one | x"], ["one t|wo x", "daw", "one |x"], ["say(\"h|i\")", "di\"", "say(\"|\")"], ["f(a, |b)", "di(", "f(|)"], ["f(a, |b)", "da(", "|f"],
                ["one t|wo x", "ciwnew\x1b", "one ne|w x"], ["|one two", "cwX\x1b", "|X two"], ["on|e two", "cwX\x1b", "on|X two"], ["a\n|  b\nc", "ccx\x1b", "a\n|x\nc"],
                ["one |two", "Cx\x1b", "one |x"], ["|ab", "ax\x1b", "a|xb"], ["a|b", "Ix\x1b", "|xab"], ["|ab", "Ax\x1b", "ab|x"],
                ["|a\nb", "ox\x1b", "a\n|x\nb"], ["a\n|b", "Ox\x1b", "a\n|x\nb"],
                ["|a\nb", "yyp", "a\n|a\nb"], ["a\n|b", "yyP", "a\n|b\nb"], ["|a\nb", "ddp", "b\n|a"], ["|ab", "xp", "b|a"], ["|one two", "yw$p", "one twoone| "], ["|a", "yy3p", "a\n|a\na\na"],
                ["|abcd", "vld", "|cd"], ["ab|cd", "vhd", "a|d"], ["|a\nb\nc", "Vjd", "|c"], ["|one two", "vey$p", "one twoon|e"], ["|one two", "viwd", "| two"], ["|a b", "ywwviwp", "a a| "],
                ["|abc", "ixjk", "|xabc"], ["|", "ihi jk", "hi| "],
                ["|one two", "dwu", "|one two"], ["|one two", "dwuU", "|two"],
                ["|abc", "d\x1bx", "|bc"], ["|abc", "dzx", "|bc"], ["|abc", "fzx", "|bc"]
            ].map(r => ({ tag: JSON.stringify(r[0]) + " " + JSON.stringify(r[1]), from: r[0], keys: r[1], to: r[2] }));
        }
        function test_keys(d) { start(d.from); keys(d.keys); compare(now(), d.to); }

        // the two counts of an operator multiply: ten billion steps, if all were taken
        function test_a_huge_count_ends_with_the_text_data() {
            return [
                ["|one two", "99999d99999w", "|"], ["|one two", "99999d99999e", "|"], ["one tw|o", "99999d99999b", "|o"],
                ["|one two", "99999c99999wX\x1b", "|X"], ["|one two", "99999w", "one tw|o"]
            ].map(r => ({ tag: r[1], from: r[0], keys: r[1], to: r[2] }));
        }
        function test_a_huge_count_ends_with_the_text(d) {
            start(d.from);
            const since = Date.now();
            keys(d.keys);
            compare(now(), d.to);
            verify(Date.now() - since < 2000, "took " + (Date.now() - since) + " ms");
        }
        function test_a_huge_paste_stays_within_a_large_note() {
            const line = "x".repeat(999);
            start("|" + line); keys("yy99999p");
            verify(edit.length > 100000 && edit.length <= 1100000, "" + edit.length);
            start("|" + line); keys("yy3p");
            compare(edit.length, 4 * 1000 - 1);
        }

        function test_undo_passes_over_the_escape_alias() {
            start("|end"); keys("iabcjk"); compare(edit.text, "abcend");
            keys("u"); compare(edit.text, "end");
            keys("U"); compare(edit.text, "abcend");
        }
        function test_the_alias_shows_its_first_key_and_needs_the_second_soon() {
            start("|"); keys("ij"); compare(edit.text, "j");
            wait(600); keys("k"); compare(edit.text, "jk"); compare(vim.mode, "insert");
        }
        function test_only_y_goes_to_the_clipboard() {
            start("|one two"); keys("yw"); clip.text = ""; clip.paste(); compare(clip.text, "one ");
            keys("dw"); clip.text = ""; clip.paste(); compare(clip.text, "one ");
        }
        function test_commands() {
            start("|a"); keys(":wq"); compare(vim.line, "wq"); keys("\n"); compare(stage.said, "wq"); compare(vim.mode, "normal"); compare(edit.text, "a");
        }
        function test_escape_in_normal_mode_is_left_to_the_drawer() {
            start("|a");
            compare(vim.key({ key: Qt.Key_Escape, modifiers: 0, text: "\x1b" }), false);
        }
        function test_nothing_is_typed_in_normal_mode() { start("|abc"); keys("qzQZ!@"); compare(edit.text, "abc"); }
        function test_off_leaves_every_key() {
            vim.on = false; edit.text = ""; edit.forceActiveFocus(); keys("dd"); compare(edit.text, "dd"); vim.on = true;
        }
    }
}
