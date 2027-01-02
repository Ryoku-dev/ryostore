import QtQuick
import QtTest
import "../qml/drawers"

// The notes drawer as it is used.
Item {
    id: stage
    width: 392; height: 440
    FakeCtl { id: fakeCtl; own: ({ folder: "", vim: false, vimEscape: "" }) }
    TextEdit { id: clip; visible: false; wrapMode: TextEdit.NoWrap }
    Component { id: disks; FakeFiles {} }
    Component { id: stores; NoteStore { home: "/h"; stateDir: "/s" } }
    Component { id: bodies; NotesBody { anchors.fill: parent; ctl: fakeCtl; live: true; Keys.onEscapePressed: fakeCtl.close() } }
    TestCase {
        id: t
        name: "NotesBody"
        when: windowShown
        property var disk
        property var store
        property var body
        function init() {
            fakeCtl.reset();
            disk = createTemporaryObject(disks, stage);
            disk.disk = { "/h/Obsidian/a.md": "alpha", "/h/Obsidian/ab.txt": "beta", "/h/Obsidian/conf.json": "{}" };
            store = createTemporaryObject(stores, stage, { files: disk });
            body = createTemporaryObject(bodies, stage, { store: store });
            body.focusInput(); wait(0);
        }
        // what uses a thing goes before it
        function cleanup() { body.destroy(); wait(0); store.destroy(); wait(0); }
        function type(text) { for (const c of text) keyClick(c); }
        function ctrl(key) { keyClick(key, Qt.ControlModifier); wait(0); }
        function both(key) { keyClick(key, Qt.ControlModifier | Qt.ShiftModifier); wait(0); }
        function path() { return findChild(body, "path"); }
        function typePath(text) { path().text = text; path().edited(); }

        function test_write_and_save() {
            type("milk"); compare(disk.disk["/s/notes/milk.md"], undefined);
            verify(findChild(body, "unsaved").visible);
            ctrl(Qt.Key_S);
            compare(disk.disk["/s/notes/milk.md"], "milk");
            verify(!findChild(body, "unsaved").visible);
        }
        function test_undo_is_the_editors_own_and_per_tab() {
            type("one"); ctrl(Qt.Key_N); type("two");
            ctrl(Qt.Key_L); compare(store.note.text, "one");
            ctrl(Qt.Key_Z); compare(store.note.text, "");
            both(Qt.Key_Z); compare(store.note.text, "one");
            ctrl(Qt.Key_H); compare(store.note.text, "two");
        }
        function test_delete_then_undo() {
            type("gone"); ctrl(Qt.Key_S); ctrl(Qt.Key_D); compare(store.note.text, "gone"); ctrl(Qt.Key_D);
            compare(store.note.text, "");
            ctrl(Qt.Key_Z);
            compare(store.note.text, "gone");
        }
        function test_undo_is_the_editors_again_once_you_type() {
            type("gone"); ctrl(Qt.Key_S); ctrl(Qt.Key_D); compare(store.note.text, "gone"); ctrl(Qt.Key_D);
            type("x"); ctrl(Qt.Key_Z);
            compare(store.note.text, "");
        }
        function test_open_completes_paths() {
            ctrl(Qt.Key_O); typePath("~/Obsidian/a");
            compare(findChild(body, "path-box").matches.map(m => m.name), ["a.md", "ab.txt"]);
            typePath("~/Obsidian/ab"); keyClick(Qt.Key_Tab);
            compare(path().text, "~/Obsidian/ab.txt");
            keyClick(Qt.Key_Return); wait(0);
            compare(store.note.text, "beta");
            compare(body.view.page, "note");
        }
        function test_config_files_cannot_be_opened() {
            ctrl(Qt.Key_O); typePath("~/Obsidian/conf.json"); keyClick(Qt.Key_Return);
            compare(body.view.page, "path");
        }
        function test_a_large_file_warns_then_opens() {
            disk.disk["/h/Obsidian/big.md"] = "x".repeat(1200000);
            ctrl(Qt.Key_O); typePath("~/Obsidian/big.md"); keyClick(Qt.Key_Return);
            compare(body.view.page, "path");
            verify(/1\.2 MB/.test(store.message));
            keyClick(Qt.Key_Return); wait(0);
            compare(store.note.path, "/h/Obsidian/big.md");
        }
        function test_a_huge_run_without_spaces_does_not_freeze_it() {
            disk.disk["/h/Obsidian/key.txt"] = "x".repeat(300000);
            verify(store.open("/h/Obsidian/key.txt")); wait(0);
            const from = Date.now();
            type("abc");
            verify(Date.now() - from < 5000, "took " + (Date.now() - from) + " ms");
            compare(store.note.text.length, 300003);
            store.closeTab(store.current); wait(0);
            verify(Date.now() - from < 5000, "closing took " + (Date.now() - from) + " ms");
        }
        function test_pasting_a_huge_run_does_not_freeze_it() {
            clip.text = "y".repeat(300000); clip.selectAll(); clip.copy();
            const from = Date.now();
            ctrl(Qt.Key_V);
            compare(store.note.text.length, 300000);
            verify(Date.now() - from < 5000, "took " + (Date.now() - from) + " ms");
        }
        function test_save_elsewhere() {
            type("Idea"); both(Qt.Key_S); typePath("~/Obsidian/"); keyClick(Qt.Key_Return); wait(0);
            compare(disk.disk["/h/Obsidian/Idea.md"], "Idea");
            compare(body.view.page, "note");
        }
        function test_the_list_opens_a_closed_note() {
            type("first"); ctrl(Qt.Key_S); ctrl(Qt.Key_W);
            compare(store.note.text, "");
            ctrl(Qt.Key_I); keyClick(Qt.Key_Return); wait(0);
            compare(store.note.text, "first");
        }
        function test_ctrl_i_shows_the_list_and_goes_back() {
            type("one"); ctrl(Qt.Key_I); compare(body.view.page, "list"); ctrl(Qt.Key_I); compare(body.view.page, "note");
            type("!"); compare(store.note.text, "one!");
            // clearing the line of a path does not leave it
            ctrl(Qt.Key_O); compare(body.view.page, "path"); ctrl(Qt.Key_U); compare(body.view.page, "path"); compare(body.view.reading, false);
        }
        function test_deleting_the_category_shown_asks_what_to_do_data() { return [{ tag: "keep it", pick: "Keep it", left: 1 }, { tag: "its notes stay", pick: "Delete category", left: 0 }]; }
        function test_deleting_the_category_shown_asks_what_to_do(row) {
            type("keep"); ctrl(Qt.Key_S); both(Qt.Key_D); compare(store.note.text, "keep");       // All is no category
            store.addCategory("Work", () => {}); wait(20); both(Qt.Key_L); wait(20); compare(store.category, "Work");
            type("in"); ctrl(Qt.Key_S); both(Qt.Key_D); wait(20); mouseClick(part("pick-" + row.pick)); wait(20);
            compare(store.categories.length, row.left);
            verify(Object.keys(disk.disk).some(p => p.endsWith("/in.md")));
        }
        function test_h_and_l_in_the_list_go_through_categories() {
            store.addCategory("Work", () => {}); wait(20); ctrl(Qt.Key_I); ctrl(Qt.Key_L); wait(20); compare(store.category, "Work");
            if (body.view.page !== "list") ctrl(Qt.Key_I);
            keyClick(Qt.Key_Left); wait(20); compare(store.category, "");
        }
        function test_ctrl_tab_is_for_categories() {
            type("one"); ctrl(Qt.Key_Tab); both(Qt.Key_Backtab); compare(store.note.text, "one");     // none yet, and no tab typed
            store.addCategory("Work", () => {}); wait(20);
            ctrl(Qt.Key_Tab); wait(20); compare(store.category, "Work"); ctrl(Qt.Key_N); type("in"); compare(store.note.category, "Work");
            both(Qt.Key_Backtab); wait(20); compare(store.category, "");
        }
        function test_ctrl_l_goes_on_while_reading() {
            type("one"); ctrl(Qt.Key_N); type("two"); ctrl(Qt.Key_U); ctrl(Qt.Key_L); compare(store.note.text, "one"); compare(body.view.reading, true);
        }
        function test_ctrl_j_and_k_scroll_the_note_data() { return [{ tag: "writing" }, { tag: "vim's normal mode", vim: true }, { tag: "reading", reading: true }]; }
        function test_ctrl_j_and_k_scroll_the_note(row) {
            store.edit(store.current, Array(200).fill("line").join("\n\n")); store.addTab(store.make({ text: "other" })); ctrl(Qt.Key_L); wait(20);
            const long = store.note.text; verify(long.length > 500);
            if (row.vim) vimOn();
            if (row.reading) ctrl(Qt.Key_U);
            wait(20); const text = findChild(row.reading ? body : body.view.editor, row.reading ? "rendered" : "editor"), page = text.parent.parent;
            for (let i = 0; i < 300; i++) keyClick(Qt.Key_K, Qt.ControlModifier);
            compare(page.contentY, 0); ctrl(Qt.Key_J); compare(page.contentY, 40); ctrl(Qt.Key_K); compare(page.contentY, 0); ctrl(Qt.Key_K); compare(page.contentY, 0);
            compare(store.note.text, long);
        }
        function test_ctrl_j_and_k_move_in_the_list() {
            type("first"); ctrl(Qt.Key_S); ctrl(Qt.Key_N); type("second"); ctrl(Qt.Key_S); ctrl(Qt.Key_I);
            const list = findChild(body, "notes"), at = list.currentIndex, there = at === 0 ? Qt.Key_J : Qt.Key_K, back = at === 0 ? Qt.Key_K : Qt.Key_J;
            ctrl(there); compare(list.currentIndex, 1 - at); ctrl(back); compare(list.currentIndex, at);
        }
        function test_the_keys_while_reading() {
            store.edit(store.current, Array(200).fill("line").join("\n\n")); store.addTab(store.make({ text: "other" })); ctrl(Qt.Key_L); wait(20); ctrl(Qt.Key_U); wait(20);
            const long = store.note.text, page = findChild(body, "rendered").parent.parent; verify(long.length > 500);
            keyClick(Qt.Key_Down); compare(page.contentY, 40); keyClick(Qt.Key_Up); compare(page.contentY, 0);
            keyClick(Qt.Key_Space); const far = page.contentY; verify(far > 100); keyClick(Qt.Key_PageUp); compare(page.contentY, 0); keyClick(Qt.Key_PageDown); compare(page.contentY, far);
            keyClick(Qt.Key_Right); compare(store.note.text, "other"); keyClick(Qt.Key_Left); compare(store.note.text, long);
        }
        function test_another_key_in_the_list_calls_a_delete_off() {
            type("first"); ctrl(Qt.Key_S); ctrl(Qt.Key_N); type("second"); ctrl(Qt.Key_S); ctrl(Qt.Key_I);
            ctrl(Qt.Key_D); keyClick(Qt.Key_Down); keyClick(Qt.Key_Up); ctrl(Qt.Key_D);
            compare(store.entries.length, 2);
        }
        function titles() { return store.entries.map(e => e.title); }
        function test_deleting_from_the_list() {
            type("first"); ctrl(Qt.Key_S); ctrl(Qt.Key_W);
            type("second"); ctrl(Qt.Key_S);
            ctrl(Qt.Key_I); compare(titles().sort(), ["first", "second"]);
            // one that is not open, with its button
            const b = findChild(body, "delete-first"); mouseMove(b.parent, 20, 10); mouseClick(b); wait(0);
            compare(titles(), ["second"]); compare(disk.disk["/s/notes/first.md"], undefined); compare(body.view.page, "list");
            ctrl(Qt.Key_Z); compare(titles().sort(), ["first", "second"]);
            compare(disk.disk["/s/notes/first.md"], "first"); compare(store.tabs.count, 1); compare(store.note.text, "second");
            // the open one, with the key
            while (store.entries[findListIndex()].title !== "second") keyClick(Qt.Key_Down);
            keyClick(Qt.Key_Delete); keyClick(Qt.Key_Delete); wait(0);
            compare(titles(), ["first"]); compare(store.note.text, "");
            ctrl(Qt.Key_Z); compare(store.note.text, "second");
        }
        function findListIndex() { return findChild(body, "notes").currentIndex; }
        function test_deleting_a_closed_unsaved_note_from_the_list() {
            type("draft only"); ctrl(Qt.Key_W); ctrl(Qt.Key_I);
            compare(store.entries[0].uid !== undefined, true);
            keyClick(Qt.Key_Delete); keyClick(Qt.Key_Delete); wait(0); compare(titles(), []); compare(store.notes.length, 1);
            ctrl(Qt.Key_Z); compare(titles(), ["draft only"]);
        }
        function test_reading_mode() {
            type("# Hi"); ctrl(Qt.Key_U);
            verify(findChild(body, "rendered").visible);
            type("x"); compare(store.note.text, "# Hi");
            ctrl(Qt.Key_U); type("!"); compare(store.note.text, "# Hi!");
        }
        function test_vim_is_off_until_its_button_is_clicked() {
            type("dd"); compare(store.note.text, "dd"); verify(!findChild(body, "mode").visible);
            mouseClick(findChild(body, "vim")); wait(0);
            compare(findChild(body, "mode").text, "NORMAL");
            type("dd"); compare(store.note.text, "");
            mouseClick(findChild(body, "vim")); wait(0);
            type("dd"); compare(store.note.text, "dd");
        }
        function vimOn() { fakeCtl.set("vim", true); fakeCtl.set("vimEscape", "jk"); wait(0); }
        function test_vim_escape_closes_only_from_normal_mode() {
            type("a"); vimOn();
            type("i"); keyClick(Qt.Key_Escape); compare(fakeCtl.calls.length, 0); compare(body.view.vim.mode, "normal");
            keyClick(Qt.Key_Escape); compare(fakeCtl.calls.length, 1);
        }
        function test_vim_starting_modes() {
            vimOn(); compare(body.view.vim.mode, "insert");          // empty
            store.open("/h/Obsidian/a.md"); wait(0); compare(body.view.vim.mode, "normal");
            ctrl(Qt.Key_N); compare(body.view.vim.mode, "insert");
        }
        function test_vim_commands() {
            vimOn(); type("milk"); type("jk"); type(":w"); compare(findChild(body, "mode").text.slice(0, 2), ":w");
            keyClick(Qt.Key_Return); compare(disk.disk["/s/notes/milk.md"], "milk");
            type("x:wq"); keyClick(Qt.Key_Return); wait(0);
            compare(disk.disk["/s/notes/milk.md"], "mil"); compare(store.note.text, "");
            keyClick(Qt.Key_Escape); type(":set escape=qq"); keyClick(Qt.Key_Return); compare(fakeCtl.cfg.vimEscape, "qq");
            type(":set escape=q"); keyClick(Qt.Key_Return); compare(fakeCtl.cfg.vimEscape, "qq");
            type(":nope"); keyClick(Qt.Key_Return); compare(store.message, "There is no :nope");
        }
        function test_vim_leaves_the_ctrl_keys() {
            vimOn(); type("one"); type("jk"); ctrl(Qt.Key_S); compare(disk.disk["/s/notes/one.md"], "one");
            type("x"); ctrl(Qt.Key_Z); compare(store.note.text, "one");
        }
        function test_vim_copies_between_notes() {
            type("one"); ctrl(Qt.Key_N); type("two"); vimOn();
            type("yy"); ctrl(Qt.Key_L); type("p"); compare(store.note.text, "one\ntwo");
        }
        // ── names and categories ──
        function test_deleting_a_category_keeps_its_notes() {
            store.addCategory("Work"); store.showCategory("Work"); wait(20); body.focusInput(); type("report"); ctrl(Qt.Key_S); wait(20);
            mouseMove(findChild(body, "category-Work"), 10, 10); wait(20); const x = findChild(body, "drop-Work");
            mouseClick(x); mouseClick(x); wait(20); compare(store.categories, ["Work"]);
            mouseMove(findChild(body, "category-Work"), 12, 10); wait(20); mouseClick(x); wait(20);
            mouseClick(findChild(body, "pick-Delete category")); wait(20);
            compare(store.categories, []); compare(disk.disk["/s/notes/report.md"], "report");
        }
        function test_deleting_a_category_and_its_notes() {
            store.addCategory("Work"); store.showCategory("Work"); wait(20); body.focusInput(); type("report"); ctrl(Qt.Key_S); type("!"); wait(20);
            mouseMove(findChild(body, "category-Work"), 10, 10); wait(20); const x = findChild(body, "drop-Work");
            mouseClick(x); mouseClick(x); wait(20); compare(store.categories, ["Work"]);
            mouseMove(findChild(body, "category-Work"), 12, 10); wait(20); mouseClick(x); wait(20); keyClick(Qt.Key_Return); wait(20); compare(store.categories, ["Work"]);
            mouseClick(x); wait(20); mouseClick(findChild(body, "pick-Delete category and its notes")); wait(20);
            compare(store.categories, []); compare(disk.disk["/s/notes/Work/report.md"], undefined);
            ctrl(Qt.Key_Z); wait(20); compare(disk.disk["/s/notes/report.md"], "report"); compare(store.note.text, "report!");
        }
        function part(name) { const p = findChild(body, name); verify(p, name); return p; }
        function test_double_click_or_F2_names_a_note() {
            type("milk"); mouseDoubleClickSequence(part("tab-" + store.current), 20, 10); wait(20); verify(body.busy);
            type("Shopping"); keyClick(Qt.Key_Return); wait(20); ctrl(Qt.Key_S); compare(store.note.path, "/s/notes/Shopping.md");
            type("!"); compare(store.note.text, "milk!");             // the keyboard is back
            keyClick(Qt.Key_F2); wait(20); type("List"); keyClick(Qt.Key_Escape); wait(20); compare(store.note.path, "/s/notes/Shopping.md");
            keyClick(Qt.Key_F2); wait(20); type("List"); keyClick(Qt.Key_Return); wait(20); compare(store.note.path, "/s/notes/List.md");
        }
        function test_F2_in_the_list() {
            type("first"); ctrl(Qt.Key_S); ctrl(Qt.Key_W); ctrl(Qt.Key_I); keyClick(Qt.Key_F2); wait(20); type("Other"); keyClick(Qt.Key_Return); wait(20);
            compare(titles(), ["Other"]); compare(body.view.page, "list"); keyClick(Qt.Key_Return); wait(20); compare(store.note.text, "first");
        }
        function test_the_menu_on_a_tab() {
            type("report"); ctrl(Qt.Key_S); mouseClick(part("tab-" + store.current), 20, 10, Qt.RightButton); wait(20);
            mouseClick(part("pick-New category…")); wait(20); type("Work"); keyClick(Qt.Key_Return); wait(20);
            compare(store.note.path, "/s/notes/Work/report.md"); compare(store.categories, ["Work"]);
            ctrl(Qt.Key_M); mouseClick(part("pick-Rename")); wait(20); type("Plan"); keyClick(Qt.Key_Return); wait(20); compare(store.note.path, "/s/notes/Work/Plan.md");
        }
        function test_one_with_closed_notes_shows_them() {
            disk.disk["/s/notes/Work/report.md"] = "r"; store.refresh(); wait(0);
            keyClick(Qt.Key_2, Qt.ControlModifier); wait(20); compare(store.category, "Work"); compare(body.view.page, "list"); compare(titles(), ["report"]);
            keyClick(Qt.Key_Return); wait(20); compare(store.note.text, "r");
            keyClick(Qt.Key_PageUp, Qt.ControlModifier); wait(20); compare(store.category, ""); compare(body.view.page, "note");
        }
        // the list that comes by itself is only being looked at; one asked for is in use
        function test_the_list_that_came_by_itself_lets_the_drawer_close() {
            disk.disk["/s/notes/Work/report.md"] = "r"; store.refresh(); wait(0); keyClick(Qt.Key_2, Qt.ControlModifier); wait(20);
            body.live = false; wait(0); body.live = true; wait(20);      // as hovering does
            compare(body.view.page, "list"); compare(body.busy, false);
            ctrl(Qt.Key_I); ctrl(Qt.Key_I); compare(body.view.page, "list"); compare(body.busy, true);
        }
        function test_the_plus_after_the_tabs_makes_a_note_in_the_category_shown() {
            disk.disk["/s/notes/Work/report.md"] = "r"; store.refresh(); wait(0); keyClick(Qt.Key_2, Qt.ControlModifier); wait(20); keyClick(Qt.Key_Return); wait(20);
            const tab = part("tab-" + store.current), plus = part("add-note");
            verify(plus.mapToItem(body, 0, 0).x >= tab.mapToItem(body, tab.width, 0).x);
            mouseClick(plus); wait(20);
            compare(body.view.page, "note"); compare(store.shownTabs.length, 2); compare(store.note.text, ""); compare(store.categoryOf(store.note), "Work");
            type("x"); compare(store.note.text, "x");
        }
        function test_a_folder_made_elsewhere_shows_when_it_opens() {
            body.live = false; disk.disk["/s/notes/Home/a.md"] = "a"; body.live = true; wait(20); verify(part("category-Home").visible);
        }
        function test_escape_steps_back_then_closes() {
            ctrl(Qt.Key_I); keyClick(Qt.Key_Escape); wait(0);
            compare(body.view.page, "note"); compare(fakeCtl.calls.length, 0);
            keyClick(Qt.Key_Escape); compare(fakeCtl.calls.length, 1);
        }
        function test_closing_the_drawer_writes_the_draft_at_once() {
            type("quick"); body.live = false;
            compare(Object.keys(disk.disk).filter(p => p.startsWith("/s/drafts/")).length, 1);
        }
        // the note changes under the settings page when a folder is chosen
        function test_the_settings_keep_the_keyboard() {
            fakeCtl.page = "settings"; wait(20);
            store.create(); store.addTab(store.make({ text: "x" })); wait(20);
            type("abc"); compare(store.note.text, "x");
        }
    }
}
