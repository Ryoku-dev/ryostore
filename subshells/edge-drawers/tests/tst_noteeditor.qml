import QtQuick
import QtTest
import "../qml/drawers"

// One set of notes on two monitors: each has a drawer with editors of its own,
// and only one of them is open at a time.
Item {
    id: stage
    width: 800; height: 440
    FakeCtl { id: fakeCtl; own: ({ folder: "", vim: false, vimEscape: "" }) }
    TextEdit { id: clip; visible: false }
    Component { id: disks; FakeFiles {} }
    Component { id: stores; NoteStore { home: "/h"; stateDir: "/s" } }
    Component { id: bodies; NotesBody { width: 392; height: 440; ctl: fakeCtl } }
    Component { id: spies; SignalSpy { signalName: "textChanged" } }
    TestCase {
        id: t
        name: "NoteEditor"
        when: windowShown
        property var disk
        property var store
        property var a
        property var b
        function init() {
            fakeCtl.reset();
            disk = createTemporaryObject(disks, stage);
            disk.disk = { "/h/a.md": "alpha" };
            store = createTemporaryObject(stores, stage, { files: disk });
            a = createTemporaryObject(bodies, stage, { store: store });
            b = createTemporaryObject(bodies, stage, { store: store, x: 400 });
            open(a);
        }
        // what uses a thing goes before it
        function cleanup() { a.destroy(); b.destroy(); wait(0); store.destroy(); wait(0); }
        // the drawer opens on that monitor, and closes on the other
        function open(body) { close(); body.live = true; body.focusInput(); wait(0); }
        function close() { a.live = false; b.live = false; }
        function edit(body) { return findChild(body.view.editor, "editor"); }
        function type(text) { for (const c of text) keyClick(c); }
        function ctrl(key) { keyClick(key, Qt.ControlModifier); wait(0); }
        function spy(body) { return createTemporaryObject(spies, stage, { target: edit(body) }); }

        function test_a_closed_drawer_leaves_typing_alone() {
            const hidden = spy(b);
            type("twelve keys.");
            compare(hidden.count, 0);
            close(); b.live = true;     // by hover, which gives it no focus
            compare(hidden.count, 1); compare(edit(b).text, "twelve keys.");
        }
        function test_typing_on_each_monitor_in_turn() {
            let all = "";
            for (const part of ["one ", "two "]) {
                for (const body of [a, b]) {
                    open(body); compare(edit(body).text, all);
                    edit(body).cursorPosition = all.length;
                    type(part); all += part;
                    compare(store.note.text, all); compare(edit(body).text, all);
                }
            }
        }
        function test_the_cursor_stays_in_the_text() {
            type("a long line"); open(b); edit(b).cursorPosition = 11;
            open(a); edit(a).selectAll(); type("ab"); open(b);
            compare(edit(b).cursorPosition, 2); type("c"); compare(store.note.text, "abc");
        }
        // it can still get input while it slides away, or before it has focus
        function test_old_text_is_never_written_back() {
            type("one"); open(b); edit(b).cursorPosition = 3; type(" two");
            edit(a).insert(0, "x"); compare(store.note.text, "one two"); compare(edit(a).text, "one two");
            type("!"); compare(store.note.text, "one two!");
            clip.text = "pasted"; clip.selectAll(); clip.copy();
            edit(a).paste(); compare(store.note.text, "one two!");
            type("?"); compare(store.note.text, "one two!?");
            edit(a).forceActiveFocus(); edit(a).cursorPosition = 0; type("x");
            compare(store.note.text, "xone two!?"); compare(edit(b).text, "xone two!?");
        }
        function test_typing_while_it_closes_is_kept() {
            type("one"); a.live = false; type(" two"); clip.text = "!"; clip.selectAll(); clip.copy();
            edit(a).paste(); edit(a).paste();
            compare(store.note.text, "one two!!");
            open(b); compare(edit(b).text, "one two!!");
        }
        function test_changes_from_outside() {
            store.open("/h/a.md"); wait(0);
            disk.disk["/h/a.md"] = "alpha 2"; disk.changed("/h/a.md"); compare(edit(a).text, "alpha 2");
            type("x"); store.revert(); compare(edit(a).text, "alpha 2");
            close(); disk.disk["/h/a.md"] = "alpha 3"; disk.changed("/h/a.md");
            for (const body of [b, a]) { open(body); compare(edit(body).text, "alpha 3"); }
            store.trash.remove(); wait(0); compare(edit(a).text, ""); ctrl(Qt.Key_Z);
            for (const body of [a, b]) { open(body); compare(edit(body).text, "alpha 3"); }
        }
        function test_reopening_keeps_undo() {
            type("one"); close(); wait(0); open(a);
            ctrl(Qt.Key_Z); compare(store.note.text, "");
            keyClick(Qt.Key_Z, Qt.ControlModifier | Qt.ShiftModifier); compare(store.note.text, "one");
        }
        function test_the_other_tabs_catch_up_too() {
            type("one"); ctrl(Qt.Key_N); type("two"); open(b);
            compare(edit(b).text, "two"); ctrl(Qt.Key_L); compare(edit(b).text, "one");
        }
        function test_built_while_open() {
            type("one"); close();
            const c = createTemporaryObject(bodies, stage, { store: store, live: true });
            compare(edit(c).text, "one"); c.focusInput(); type("!"); compare(store.note.text, "one!");
            c.destroy(); wait(0);
        }
        function test_vim_starts_from_the_whole_text() {
            type("one two"); fakeCtl.set("vim", true);
            open(b); compare(b.view.vim.mode, "normal");
            type("$x"); compare(store.note.text, "one tw");
            open(a); compare(a.view.vim.mode, "normal"); compare(edit(a).text, "one tw");
            type("0dw"); compare(store.note.text, "tw");
            // a key that comes before the drawer is open
            edit(b).forceActiveFocus(); type("x"); compare(store.note.text, "t"); compare(b.view.vim.spot, 0);
        }
        function test_text_without_breaks_is_never_wrapped_as_usual() {
            const wraps = [], e = edit(b), long = "x".repeat(5000);
            const note = () => { if (e.length >= 5000) wraps.push(e.wrapMode); };
            e.textChanged.connect(note);
            clip.text = long; clip.selectAll(); clip.copy(); ctrl(Qt.Key_V);
            open(b); e.textChanged.disconnect(note);
            compare(e.text, long); compare(wraps, [TextEdit.WordWrap]);
        }
    }
}
