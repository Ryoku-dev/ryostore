import QtQuick
import QtTest
import Quickshell.Io
import "../qml/drawers"
import "../qml/drawers/categories.js" as Categories

// Categories of tasks, and the row of tabs and the menu both drawers share.
Item {
    id: stage
    width: 412; height: 500
    FakeCtl { id: fakeCtl; own: ({ folder: "", maxRows: 8, sort: "open-first", hideDone: false, showDates: true, dateFormat: "relative", confirmClear: false }) }
    Component { id: stores; TaskStore { stateDir: "/s" } }
    Component { id: bodies; TodoBody { anchors.fill: parent; ctl: fakeCtl; live: true } }
    TestCase {
        id: t
        name: "Categories"
        when: windowShown
        property var store
        property var body: null
        function init() {
            Fake.reset(); fakeCtl.reset();
            Fake.files["/s/todos.json"] = JSON.stringify([{ id: "1", text: "old", done: false, created: 1 }]);
            begin();
        }
        function begin() { store = stores.createObject(stage); for (let i = 0; i < 3; i++) Fake.finishAll(); }
        function cleanup() { if (body) body.destroy(); body = null; wait(0); store.destroy(); wait(0); }
        function show() { body = bodies.createObject(stage, { todos: store }); body.focusInput(); wait(20); }
        function part(name) { const p = findChild(body, name); verify(p, name); return p; }
        function type(text) { for (const c of text) keyClick(c); }
        function texts() { return store.shown.map(i => i.text); }
        function make(...names) { for (const n of names) compare(store.addCategory(n), ""); }

        // ── the list as it is shown ──
        function rows() { return store.items.filter(t => findChild(body, "task-" + t.id)).sort((a, b) => part("task-" + a.id).y - part("task-" + b.id).y).map(t => t.text); }
        function test_the_order_of_the_list_data() {
            return [
                { tag: "open-first", want: ["new", "old", "mid"] }, { tag: "newest", want: ["new", "mid", "old"] }, { tag: "oldest", want: ["old", "mid", "new"] },
                { tag: "open-first", hide: true, want: ["new", "old"] }, { tag: "newest", hide: true, want: ["new", "old"] },
            ];
        }
        function test_the_order_of_the_list(row) {
            store.destroy(); wait(0);
            Fake.files["/s/todos.json"] = JSON.stringify([{ id: "3", text: "new", done: false, created: 300 }, { id: "1", text: "old", done: false, created: 100 }, { id: "2", text: "mid", done: true, created: 200 }]);
            begin(); fakeCtl.changed = { sort: row.tag, hideDone: !!row.hide }; show();
            compare(rows(), row.want);
        }
        function test_how_old_a_task_is_data() {
            const ago = s => Date.now() - s * 1000;
            return [
                { tag: "now", ms: ago(5), want: "now" }, { tag: "minutes", ms: ago(5 * 60 + 5), want: "5m" }, { tag: "hours", ms: ago(3 * 3600 + 5), want: "3h" },
                { tag: "days", ms: ago(2 * 86400 + 5), want: "2d" }, { tag: "long ago", ms: new Date(2024, 2, 9).getTime(), want: "9 Mar" },
                { tag: "as a date", format: "yyyy-MM-dd", ms: new Date(2024, 2, 9).getTime(), want: "2024-03-09" }, { tag: "not known", ms: 0, want: "" },
            ];
        }
        function test_how_old_a_task_is(row) {
            store.destroy(); wait(0);
            Fake.files["/s/todos.json"] = JSON.stringify([{ id: "1", text: "old", done: false, created: row.ms }]);
            begin(); if (row.format) fakeCtl.changed = { dateFormat: row.format }; show();
            compare(part("age").text, row.want);
        }

        // ── its keys ──
        function test_the_keys_of_the_list() {
            store.add("new"); show(); const done = () => store.shown.filter(t => t.done).map(t => t.text);
            fakeCtl.changed = { sort: "newest" }; wait(0);
            keyClick(Qt.Key_Down); keyClick(Qt.Key_J, Qt.ControlModifier); keyClick(Qt.Key_Return); compare(done(), ["old"]);
            keyClick(Qt.Key_K, Qt.ControlModifier); keyClick(Qt.Key_Return); compare(done().sort(), ["new", "old"]);
            keyClick(Qt.Key_Down); keyClick(Qt.Key_Up); keyClick(Qt.Key_Return); compare(done(), ["old"]);
            keyClick(Qt.Key_E, Qt.ControlModifier); wait(0); type("better"); keyClick(Qt.Key_Return); compare(texts().sort(), ["better", "old"]);
        }
        function test_escape_empties_the_field() {
            show(); type("milk"); compare(body.busy, true); keyClick(Qt.Key_Escape); compare(body.busy, false); compare(texts(), ["old"]);
        }
        function test_the_arrows_go_through_categories_only_while_nothing_is_typed() {
            make("Work"); show(); keyClick(Qt.Key_Right); compare(store.category, "Work"); keyClick(Qt.Key_Left); compare(store.category, "");
            type("ab"); keyClick(Qt.Key_Right); keyClick(Qt.Key_Left); compare(store.category, "");
        }

        function test_the_chosen_task_is_changed_though_scrolled_away_data() { return [{ tag: "edit", key: Qt.Key_E }, { tag: "menu", key: Qt.Key_M }]; }
        function test_the_chosen_task_is_changed_though_scrolled_away(row) {
            for (let i = 0; i < 60; i++) store.add("t" + i);
            show(); keyClick(Qt.Key_Down); part("task-" + store.shown[0].id).parent.parent.positionViewAtEnd(); wait(50);
            keyClick(row.key, Qt.ControlModifier); wait(20);
            if (row.tag === "menu") { mouseClick(part("pick-Edit")); wait(20); }
            type("better"); keyClick(Qt.Key_Return); compare(store.items[0].text, "better"); compare(body.busy, false);
        }
        function test_an_edit_goes_on_when_the_list_changes() {
            store.add("x"); show(); keyClick(Qt.Key_Down); keyClick(Qt.Key_E, Qt.ControlModifier); wait(0); type("half");
            store.items = [{ id: "zz", text: "synced", done: false, created: 5 }].concat(store.items); wait(20);
            type(" done"); keyClick(Qt.Key_Return); compare(texts(), ["synced", "half done", "old"]);
        }
        function test_an_edit_ends_when_its_task_is_gone() {
            store.add("x"); show(); keyClick(Qt.Key_Down); keyClick(Qt.Key_E, Qt.ControlModifier); wait(0); type("half");
            store.items = store.items.slice(1); wait(20); compare(body.busy, false);
            type("new"); keyClick(Qt.Key_Return); compare(texts(), ["new", "old"]);
        }
        // ── the store ──
        function test_what_you_had_is_under_all() {
            make("Work"); compare(texts(), ["old"]);
            store.showCategory("Work"); compare(texts(), []);
        }
        function test_a_new_task_goes_where_you_are() {
            make("Work"); store.showCategory("Work"); store.add("report"); compare(texts(), ["report"]);
            store.showCategory(""); store.add("milk"); compare(texts(), ["milk", "report", "old"]);
            store.showCategory("Work"); compare(texts(), ["report"]);
        }
        function test_counts_and_clearing_are_about_the_tab() {
            make("Work"); store.toggle("1"); store.showCategory("Work"); store.add("a"); store.toggle(store.shown[0].id); store.add("b");
            compare([store.openCount, store.doneCount], [1, 1]);
            store.clearDone(); compare(store.items.length, 2); compare(store.items.filter(i => i.done).map(i => i.text), ["old"]);
            store.showCategory(""); compare([store.openCount, store.doneCount], [1, 1]);
        }
        function test_it_is_all_there_after_a_restart() {
            make("Work", "Home"); store.orderCategories(["Home", "Work"]); store.showCategory("Work"); store.add("report");
            store.destroy(); wait(0); begin();
            compare(store.categories, ["Home", "Work"]); compare(store.category, "Work"); compare(texts(), ["report"]);
        }
        function test_renaming_takes_the_tasks_along() {
            make("Work"); store.showCategory("Work"); store.add("report");
            compare(store.renameCategory("Work", " Office "), ""); compare(store.categories, ["Office"]); compare(store.category, "Office"); compare(texts(), ["report"]);
        }
        function test_deleting_one_deletes_no_task() {
            make("Work"); store.showCategory("Work"); store.add("report"); store.dropCategory("Work");
            compare(store.categories, []); compare(store.category, ""); compare(texts(), ["report", "old"]);
        }
        function test_undo_after_its_category_went() {
            make("Work", "Home"); store.showCategory("Work"); store.add("report"); store.remove(store.shown[0].id); store.dropCategory("Work");
            store.showCategory("Home"); store.undo();
            compare(store.categories, ["Home"]); compare(store.category, ""); compare(texts(), ["report", "old"]);
        }
        // the list of names is a file of its own, and may be lost
        function test_a_category_in_use_is_never_hidden() {
            make("Work"); store.place("1", "Work"); store.destroy(); wait(0); delete Fake.files["/s/todo-categories.json"]; begin();
            compare(store.categories, ["Work"]);
        }
        function test_names_data() {
            return [
                { tag: "empty", name: "  ", ok: false }, { tag: "taken, in other letters", name: "work", ok: false }, { tag: "all", name: "All", ok: false },
                { tag: "slash", name: "a/b", ok: false }, { tag: "dot", name: ".git", ok: false }, { tag: "fine", name: "Büro 2", ok: true },
            ];
        }
        function test_names(row) { make("Work"); compare(store.addCategory(row.name) === "", row.ok); compare(store.categories.length, row.ok ? 2 : 1); }
        function test_a_name_can_change_its_letters() { make("work"); compare(store.renameCategory("work", "Work"), ""); compare(store.categories, ["Work"]); }
        function test_moved() {
            const n = ["a", "b", "c"];
            compare([0, 1, 2, 3].map(at => Categories.moved(n, "a", at).join("")), ["abc", "abc", "bac", "bca"]);
            compare([0, 1, 2, 3].map(at => Categories.moved(n, "c", at).join("")), ["cab", "acb", "abc", "abc"]);
        }

        // ── the drawer ──
        function test_no_row_until_there_is_one() {
            show(); const before = body.implicitHeight;
            mouseClick(part("first-category")); wait(0); type("Work"); keyClick(Qt.Key_Return); wait(20);
            compare(store.categories, ["Work"]); compare(store.category, "Work"); compare(part("first-category").visible, false);
            verify(body.implicitHeight > before);
            type("report"); keyClick(Qt.Key_Return); compare(texts(), ["report"]);      // the keyboard is back
        }
        function test_escape_leaves_the_new_name() {
            show(); mouseClick(part("first-category")); wait(0); type("Wo"); keyClick(Qt.Key_Escape); wait(20);
            compare(store.categories, []); type("x"); keyClick(Qt.Key_Return); compare(texts(), ["x", "old"]);
        }
        function test_a_name_that_will_not_do_says_why() {
            make("Work"); show(); mouseClick(part("add-category")); wait(0); type("work"); keyClick(Qt.Key_Return);
            compare(part("category-problem").text, "There is already one"); type("shop"); keyClick(Qt.Key_Return); compare(store.categories, ["Work", "workshop"]);
        }
        function test_keys_switch() {
            make("Work", "Home"); show();
            keyClick(Qt.Key_PageDown, Qt.ControlModifier); compare(store.category, "Work");
            keyClick(Qt.Key_PageUp, Qt.ControlModifier); keyClick(Qt.Key_PageUp, Qt.ControlModifier); compare(store.category, "Home");
            keyClick(Qt.Key_2, Qt.ControlModifier); compare(store.category, "Work"); keyClick(Qt.Key_1, Qt.ControlModifier); compare(store.category, "");
            keyClick(Qt.Key_9, Qt.ControlModifier); compare(store.category, "");
        }
        function test_ctrl_tab_goes_round_the_categories() {
            const back = Qt.ControlModifier | Qt.ShiftModifier;
            show(); keyClick(Qt.Key_Tab, Qt.ControlModifier); compare(store.category, "");     // none yet
            make("Work", "Home"); wait(20);
            for (const want of ["Work", "Home", ""]) { keyClick(Qt.Key_Tab, Qt.ControlModifier); compare(store.category, want); }
            for (const want of ["Home", "Work", ""]) { keyClick(Qt.Key_Backtab, back); compare(store.category, want); }
            type("x"); keyClick(Qt.Key_Return); verify(texts().includes("x"));                 // the field still has the keys
        }
        // ── the menu of a category ──
        function ask(name, byKey) {
            store.showCategory(name); wait(0);
            if (byKey) keyClick(Qt.Key_M, Qt.ControlModifier | Qt.ShiftModifier);
            else mouseClick(part("category-" + name), 8, 10, Qt.RightButton);
            wait(20); verify(part("menu").visible);
        }
        function test_a_category_has_a_menu_data() { return [{ tag: "right click", key: false }, { tag: "Ctrl+Shift+M", key: true }]; }
        function test_a_category_has_a_menu(row) {
            make("Aa", "Bb"); show();
            ask("Bb", row.key); compare(findChild(body, "pick-Move right"), null);
            mouseClick(part("pick-Move left")); wait(20); compare(store.categories, ["Bb", "Aa"]);
            ask("Bb", row.key); mouseClick(part("pick-Rename")); wait(20);
            keyClick(Qt.Key_A, Qt.ControlModifier); type("Work"); keyClick(Qt.Key_Return); wait(20); compare(store.categories, ["Work", "Aa"]);
            ask("Work", row.key); mouseClick(part("pick-Delete…")); wait(20); verify(part("menu").visible); compare(store.categories.length, 2);
            mouseClick(part("pick-Delete category")); wait(20); compare(store.categories, ["Aa"]);
            ask("", row.key); compare(findChild(body, "pick-Rename"), null); mouseClick(part("pick-New category…")); wait(20);
            type("Cc"); keyClick(Qt.Key_Return); wait(20); compare(store.categories, ["Aa", "Cc"]);
            type("x"); keyClick(Qt.Key_Return); verify(texts().includes("x"));
        }
        function test_right_click_does_not_show_or_drag_the_category() {
            make("Aa", "Bb"); show(); const a = part("category-Aa");
            mousePress(a, 10, 10, Qt.RightButton); for (let x = 10; x < 200; x += 10) mouseMove(a, x, 10, -1, Qt.RightButton);
            mouseRelease(a, 200, 10, Qt.RightButton); compare(store.categories, ["Aa", "Bb"]); compare(store.category, "");
        }
        function both(key) { keyClick(key, Qt.ControlModifier | Qt.ShiftModifier); wait(20); }
        function test_ctrl_shift_n_makes_one() {
            show(); both(Qt.Key_M); compare(body.busy, false);     // no menu without one
            both(Qt.Key_N); type("Work"); both(Qt.Key_N); keyClick(Qt.Key_Return); wait(20); compare(store.categories, ["Work"]);
            both(Qt.Key_N); type("Home"); keyClick(Qt.Key_Return); wait(20); compare(store.categories, ["Work", "Home"]); compare(store.category, "Home");
        }
        function test_enter_on_no_name_makes_none() {
            for (const blank of ["", "  "]) {
                if (body) body.destroy(); show();
                both(Qt.Key_N); verify(body.busy); type(blank); keyClick(Qt.Key_Return); wait(20);
                compare(store.categories, []); compare(body.busy, false); compare(part("first-category").visible, true);
                type("x"); compare(body.busy, true); keyClick(Qt.Key_Escape);      // the field has the keyboard
            }
            make("Work"); ask("Work", true); mouseClick(part("pick-Rename")); wait(20);
            keyClick(Qt.Key_Backspace); keyClick(Qt.Key_Return); wait(20); compare(store.categories, ["Work"]); compare(body.busy, false);
        }
        function test_ctrl_n_is_a_new_task_in_the_category() {
            make("Work"); store.showCategory("Work"); store.add("a"); show();
            keyClick(Qt.Key_Down); keyClick(Qt.Key_N, Qt.ControlModifier); keyClick(Qt.Key_Return); compare(store.shown[0].done, false);   // nothing is selected
            type("b"); keyClick(Qt.Key_Return); compare(texts().sort(), ["a", "b"]); compare(store.shown.every(t => t.category === "Work"), true);
        }
        function test_double_click_renames() {
            make("Work"); show(); const tab = part("category-Work"); mouseDoubleClickSequence(tab, 20, 10); wait(20);
            keyClick(Qt.Key_A, Qt.ControlModifier); type("Office"); keyClick(Qt.Key_Return); wait(20); compare(store.categories, ["Office"]);
        }
        // a stray click, or two, must not be the end of it
        function cross(name) { mouseMove(part("category-" + name), 10, 10); wait(20); return part("drop-" + name); }
        function test_the_cross_asks_away_from_the_pointer() {
            make("Work"); store.place("1", "Work"); show(); const x = cross("Work");
            mouseClick(x); wait(20);
            verify(Math.abs(part("menu").mapToItem(stage, 0, 0).x - part("category-Work").mapToItem(stage, 0, 0).x) < 10);
            compare(store.categories, ["Work"]); verify(part("menu").visible); verify(body.busy);
            verify(part("menu").mapToItem(stage, 0, 0).y > x.mapToItem(stage, 0, x.height).y);
            mouseClick(part("pick-Delete category")); wait(20);
            compare(store.categories, []); compare(texts(), ["old"]);
            type("y"); keyClick(Qt.Key_Return); compare(store.items.length, 2);         // the keyboard is back
        }
        function test_deleting_the_tasks_too() {
            make("Work", "Home"); store.showCategory("Work"); store.add("w2"); store.place("1", "Work"); store.showCategory("Home"); store.add("h"); store.showCategory("Work"); show();
            mouseClick(cross("Work")); wait(20); mouseClick(part("pick-Delete category and its tasks")); wait(20);
            compare(store.categories, ["Home"]); compare(store.items.map(t => t.text), ["h"]); compare(store.category, ""); compare(part("hint").text, "Ctrl+Z to undo");
            keyClick(Qt.Key_Z, Qt.ControlModifier); wait(20);
            compare(store.items.map(t => t.text).sort(), ["h", "old", "w2"]); compare(store.categories, ["Home"]); compare(texts().length, 3);
        }
        function test_an_empty_one_has_no_tasks_to_delete() {
            make("Work"); show(); mouseClick(cross("Work")); wait(20); compare(findChild(body, "pick-Delete category and its tasks"), null);
        }
        function test_not_deleting_after_all_data() { return ["double click", "escape", "enter", "beside it", "keep it"].map(how => ({ tag: how })); }
        function test_not_deleting_after_all(row) {
            make("Work"); store.place("1", "Work"); show(); const x = cross("Work");
            mouseClick(x); if (row.tag !== "double click") wait(20);
            if (row.tag === "double click") mouseClick(x);
            else if (row.tag === "escape") keyClick(Qt.Key_Escape);
            else if (row.tag === "enter") keyClick(Qt.Key_Return);
            else if (row.tag === "beside it") mouseClick(body, 5, body.height - 5);
            else mouseClick(part("pick-Keep it"));
            wait(20); compare(store.categories, ["Work"]); compare(store.items.length, 1); compare(part("menu").visible, false);
        }
        function test_dragging_reorders() {
            make("Aa", "Bb", "Cc"); show(); const a = part("category-Aa"), c = part("category-Cc");
            mousePress(a, 10, 10); for (let x = 10; x <= c.x + c.width - a.x; x += 5) mouseMove(a, x, 10, -1, Qt.LeftButton);
            mouseRelease(a, c.x + c.width - a.x, 10); compare(store.categories, ["Bb", "Cc", "Aa"]); compare(store.category, "");
        }
        function test_the_menu_moves_a_task_data() { return [{ tag: "right click", key: false }, { tag: "Ctrl+M", key: true }]; }
        function test_the_menu_moves_a_task(row) {
            make("Work"); show();
            if (row.key) { keyClick(Qt.Key_Down); keyClick(Qt.Key_M, Qt.ControlModifier); }
            else mouseClick(part("task-1"), 80, 10, Qt.RightButton);
            wait(20); verify(body.busy);
            keyClick(Qt.Key_Down); keyClick(Qt.Key_Down);     // past Edit and No category
            keyClick(Qt.Key_Return); wait(20);
            compare(store.items[0].category, "Work"); compare(texts(), ["old"]);
            type("y"); keyClick(Qt.Key_Return); compare(store.items.length, 2);
        }
        function test_the_menu_edits_and_deletes() {
            show(); const ask = () => { mouseClick(part("task-1"), 80, 10, Qt.RightButton); wait(20); };
            ask(); mouseClick(part("pick-Edit")); wait(20); type("new"); keyClick(Qt.Key_Return); wait(20); compare(texts(), ["new"]);
            ask(); mouseClick(part("pick-Delete")); wait(20); compare(texts(), []); keyClick(Qt.Key_Z, Qt.ControlModifier); compare(texts(), ["new"]);
        }
        function test_ctrl_d_deletes_on_the_second_press() {
            show(); const d = () => keyClick(Qt.Key_D, Qt.ControlModifier);
            d(); d(); compare(texts(), ["old"]);                // nothing is selected
            keyClick(Qt.Key_Down); d(); compare(texts(), ["old"]); compare(part("hint").text, "Press again to delete it"); d(); compare(texts(), []);
        }
        function test_moving_between_categories_by_key() {
            make("Work", "Home"); show(); const both_ = Qt.ControlModifier | Qt.ShiftModifier;
            for (const [k, m, want] of [[Qt.Key_L, Qt.ControlModifier, "Work"], [Qt.Key_L, both_, "Home"], [Qt.Key_H, both_, "Work"], [Qt.Key_H, Qt.ControlModifier, ""], [Qt.Key_Right, 0, "Work"], [Qt.Key_Left, 0, ""]]) { keyClick(k, m); compare(store.category, want); }
            type("ab"); keyClick(Qt.Key_Left); compare(store.category, "");      // in the text now
        }
        function test_ctrl_shift_d_is_about_the_category() {
            make("Work"); store.toggle("1"); show(); both(Qt.Key_D); compare(texts(), ["old"]); compare(part("menu").visible, false);
            store.showCategory("Work"); store.add("in"); both(Qt.Key_D); verify(part("menu").visible); keyClick(Qt.Key_Return); wait(20); compare(store.categories, ["Work"]);   // Enter keeps it
            both(Qt.Key_D); mouseClick(part("pick-Delete category and its tasks")); wait(20); compare(store.categories, []); compare(texts(), ["old"]);
        }
        function test_clearing_done_from_the_menu_data() { return [{ tag: "with categories", cats: true, ask: false }, { tag: "without", cats: false, ask: false }, { tag: "asking first", cats: false, ask: true }]; }
        function test_clearing_done_from_the_menu(row) {
            if (row.cats) make("Work"); store.toggle("1"); fakeCtl.set("confirmClear", row.ask); show(); both(Qt.Key_M); verify(part("menu").visible);
            if (row.cats) { keyClick(Qt.Key_Return); wait(20); compare(texts(), ["old"]); keyClick(Qt.Key_Escape); wait(20); both(Qt.Key_M); }   // Enter at once clears nothing
            mouseClick(part("pick-Clear done (1)")); wait(20);
            if (row.ask) { compare(texts(), ["old"]); mouseClick(part("pick-Clear them")); wait(20); }
            compare(texts(), []); type("x"); keyClick(Qt.Key_Return); compare(texts(), ["x"]);
        }
        function test_the_menu_makes_a_new_one() {
            show(); mouseClick(part("task-1"), 80, 10, Qt.RightButton); wait(20); mouseClick(part("pick-New category…")); wait(20);
            type("Work"); keyClick(Qt.Key_Return); wait(20); compare(store.items[0].category, "Work"); compare(store.category, "");
        }
        function test_the_menu_closes_beside_it_or_with_escape() {
            show(); for (const how of ["click", "key"]) {
                mouseClick(part("task-1"), 80, 10, Qt.RightButton); wait(20); verify(part("menu").visible);
                if (how === "key") keyClick(Qt.Key_Escape); else mouseClick(body, 5, body.height - 5);
                compare(part("menu").visible, false);
            }
        }
    }
}
