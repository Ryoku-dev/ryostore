import QtQuick
import QtTest
import "../qml/drawers"
import "../qml/drawers/notes.js" as Notes

Item {
    Component { id: disks; FakeFiles {} }
    Component { id: stores; NoteStore { home: "/h"; stateDir: "/s" } }
    TestCase {
        id: t
        name: "NoteStore"
        property var disk
        property var store
        function start() { store = createTemporaryObject(stores, t, { files: disk }); }
        function cleanup() { if (store) store.destroy(); wait(0); }
        function init() { disk = createTemporaryObject(disks, t); start(); }
        function type(text) { store.edit(store.current, text); }
        // the drawers stop, killed or not, and start again
        function restart() { store.destroy(); wait(0); start(); }
        function drafts() { return Object.keys(disk.disk).filter(p => p.startsWith("/s/drafts/")); }
        function saved(text) { type(text); verify(store.save()); return store.note.path; }

        function test_typing_goes_to_a_draft_and_not_to_the_file() {
            const p = saved("Shopping\nmilk");
            compare(p, "/s/notes/Shopping.md");
            type("oops");
            tryVerify(() => drafts().length === 1, 1500);
            compare(disk.disk[p], "Shopping\nmilk");
            verify(store.note.unsaved);
        }
        function test_nonstop_typing_is_in_a_draft_within_two_seconds() {
            const end = Date.now() + 2300;
            for (let i = 0; Date.now() < end; i++) { type("word " + i); wait(100); }
            compare(drafts().length, 1);
        }
        // ── a folder on a drive that is not there yet ──
        function away(dir) {
            const all = {}, kept = {};
            for (const p in disk.disk) (p.startsWith(dir + "/") ? all : kept)[p] = disk.disk[p];
            const dirs = disk.dirs; disk.disk = kept; disk.dirs = dirs.filter(d => d !== dir && !d.startsWith(dir + "/"));
            return () => { Object.assign(disk.disk, all); disk.dirs = dirs; };
        }
        function onDrive() { store.destroy(); wait(0); store = createTemporaryObject(stores, t, { files: disk, chosen: "/mnt/notes" }); }
        function test_a_folder_that_is_missing_is_waited_for() {
            onDrive(); store.addCategory("Work", () => {}); store.showCategory("Work"); saved("one"); store.create(); saved("two"); store.create(); type("not saved"); store.writeDrafts();
            const back = away("/mnt/notes"); onDrive();
            compare(disk.exists("/mnt/notes"), false); verify(store.message.indexOf("/mnt/notes") >= 0);
            compare(store.addCategory("More", () => {}) !== "", true); compare(disk.exists("/mnt/notes"), false);
            compare(store.note.text, "not saved"); verify(!store.save()); compare(store.note.text, "not saved");
            onDrive(); back();       // and once more without it
            tryCompare(store.tabs, "count", 3, 4000); compare(store.category, "Work"); compare(store.categories, ["Work"]); compare(store.message, "");
            compare(store.entries.map(e => e.title).sort(), ["not saved", "one", "two"]);
            verify(store.save()); compare(store.note.path, "/mnt/notes/Work/not saved.md");
        }
        function test_text_typed_before_the_drive_went_can_be_saved_when_it_is_back() {
            onDrive(); const p = saved("one"); type("one more"); store.writeDrafts();
            const back = away("/mnt/notes"); onDrive(); compare(store.note.text, "one more"); back(); store.refresh();
            verify(store.save()); compare(store.note.path, p); compare(disk.disk[p], "one more");
        }
        function test_a_note_deleted_elsewhere_is_not_waited_for() {
            const p = saved("one"); store.create(); saved("two"); delete disk.disk[p]; restart(); compare(store.tabs.count, 1);
        }
        function test_saving_drops_the_draft() {
            type("a"); store.writeDrafts();
            compare(drafts().length, 1);
            store.save();
            compare(drafts().length, 0);
            verify(!store.note.unsaved);
        }
        function test_unsaved_text_survives_a_kill() {
            const p = saved("one");
            type("one two"); store.writeDrafts();
            restart();
            compare(store.note.text, "one two");
            compare(store.note.path, p);
            verify(store.note.unsaved);
            store.save();
            compare(disk.disk[p], "one two");
        }
        function test_killed_between_saving_and_dropping_the_draft() {
            const p = saved("one");
            type("two"); store.writeDrafts();
            disk.disk[p] = "two";
            restart();
            compare(store.note.text, "two");
            verify(!store.note.unsaved);
            compare(drafts().length, 0);
        }
        function test_a_broken_draft_or_state_does_not_stop_the_rest() {
            disk.disk["/s/drafts/x.json"] = "{\"text\": \"cut o";
            disk.disk["/s/drafts/y.json"] = JSON.stringify({ text: "kept" });
            disk.disk["/s/notes.json"] = "";
            restart();
            compare(store.note.text, "kept");
        }
        function test_a_failed_save_keeps_the_draft_and_the_file() {
            const p = saved("one");
            type("two"); store.writeDrafts();
            disk.full = true;
            verify(!store.save());
            compare(disk.disk[p], "one");
            compare(drafts().length, 1);
            verify(store.note.unsaved);
        }
        function test_a_full_disk_is_told_while_typing() {
            disk.full = true;
            type("a"); store.writeDrafts();
            verify(/disk full/.test(store.message));
        }
        function test_a_file_changed_elsewhere_is_not_written_over() {
            const p = saved("Plan");
            type("Plan mine");
            disk.disk[p] = "Plan theirs"; disk.changed(p);
            compare(store.note.text, "Plan mine");
            store.save();
            compare(disk.disk[p], "Plan theirs");
            compare(disk.disk["/s/notes/Plan (mine).md"], "Plan mine");
        }
        function test_a_change_while_we_were_not_running_is_noticed_too() {
            const p = saved("Plan");
            type("Plan mine"); store.writeDrafts();
            disk.disk[p] = "Plan theirs";
            restart();
            store.save();
            compare(disk.disk[p], "Plan theirs");
        }
        function test_a_note_you_did_not_touch_follows_its_file() {
            const p = saved("one");
            disk.disk[p] = "two"; disk.changed(p);
            compare(store.note.text, "two");
            verify(!store.note.unsaved);
        }
        function test_a_note_whose_file_vanished_can_be_saved_again() {
            const p = saved("one");
            delete disk.disk[p]; disk.changed(p);
            compare(store.note.text, "one");
            verify(store.note.unsaved);
            store.save();
            compare(disk.disk[p], "one");
        }
        function test_same_first_line_never_overwrites() {
            saved("List"); store.create();
            compare(saved("List"), "/s/notes/List 2.md");
        }
        function test_the_file_keeps_its_name() {
            const p = saved("Old title");
            type("New title"); store.save();
            compare(store.note.path, p);
            compare(store.titleOf(store.note), "Old title");
        }

        // ── names ──
        function e(n) { return n || { uid: store.note.uid, path: store.note.path }; }
        function test_the_first_line_is_only_the_name_until_there_is_one() {
            type("call mum"); compare(store.titleOf(store.note), "call mum");
            compare(store.renameNote(e(), "Family"), ""); compare(store.titleOf(store.note), "Family");
            type("call dad"); compare(store.titleOf(store.note), "Family");
            compare(Object.keys(disk.disk).filter(p => p.startsWith("/s/notes/")), []);
            store.save(); compare(store.note.path, "/s/notes/Family.md");
        }
        function test_a_name_given_before_saving_survives_a_restart() {
            type("call mum"); store.renameNote(e(), "Family"); restart(); compare(store.titleOf(store.note), "Family"); compare(store.note.text, "call mum");
        }
        function test_renaming_moves_the_file_and_saves_nothing() {
            disk.disk["/h/x.txt"] = "one"; store.open("/h/x.txt"); type("one two");
            compare(store.renameNote(e(), "a/b: c?"), "");
            compare(disk.disk["/h/a b c.txt"], "one"); compare(disk.disk["/h/x.txt"], undefined); compare(disk.trashed, []);
            compare(store.note.path, "/h/a b c.txt"); verify(store.note.unsaved); verify(!store.note.lost);
            restart(); compare(store.note.path, "/h/a b c.txt"); compare(store.note.text, "one two");
            store.refresh(); compare(store.entries.map(x => x.path), ["/h/a b c.txt"]);
            store.save(); compare(disk.disk["/h/a b c.txt"], "one two");
        }
        function test_renaming_never_replaces_a_note() {
            saved("a"); store.create(); const p = saved("b");
            verify(store.renameNote(e(), "a") !== ""); compare(store.note.path, p); compare(disk.disk["/s/notes/a.md"], "a");
            verify(store.renameNote(e(), " .. ") !== ""); compare(store.renameNote(e(), "b"), "");
        }
        function test_renaming_one_that_is_not_open() {
            saved("a"); store.closeTab(store.current); store.refresh();
            compare(store.renameNote(store.entries[0], "z"), ""); compare(store.entries.map(x => x.title), ["z"]); compare(store.tabs.count, 1);
        }
        function test_a_move_that_fails_changes_nothing() {
            const p = saved("a"); disk.stuck = true; store.renameNote(e(), "z");
            compare(store.note.path, p); verify(/[Cc]ould not/.test(store.message)); type("b"); verify(store.save()); compare(disk.disk[p], "b");
        }
        function test_nothing_is_saved_while_its_file_moves() {
            const p = saved("a"); type("b"); disk.slow = true; store.renameNote(e(), "z");
            verify(!store.save()); disk.finishMoves(); compare(disk.disk[p], undefined); verify(store.save()); compare(disk.disk["/s/notes/z.md"], "b");
        }

        // ── categories, which are folders ──
        function folders(...names) { for (const n of names) compare(store.addCategory(n), ""); }
        function test_every_folder_is_one_but_not_hidden_or_deeper() {
            Object.assign(disk.disk, { "/s/notes/Work/a.md": "a", "/s/notes/Work/deep/b.md": "b", "/s/notes/.obsidian/c.md": "c", "/s/notes/d.md": "d" });
            disk.dirs = disk.dirs.concat(["/s/notes/Empty"]); store.refresh();
            compare(store.categories, ["Empty", "Work"]); compare(store.entries.map(x => x.title).sort(), ["a", "d"]);
            store.showCategory("Work"); compare(store.entries.map(x => x.title), ["a"]);
        }
        function test_a_new_note_goes_in_the_one_shown() {
            folders("Work"); store.showCategory("Work"); compare(saved("report"), "/s/notes/Work/report.md");
        }
        function test_never_saved_it_remembers_where_it_goes() {
            folders("Work"); store.showCategory("Work"); type("report"); restart();
            compare(store.category, "Work"); compare(store.note.text, "report"); store.save(); compare(store.note.path, "/s/notes/Work/report.md");
        }
        function test_the_tabs_are_those_of_the_one_shown() {
            saved("loose"); folders("Work"); store.showCategory("Work"); saved("report"); store.create(); saved("plan");
            const names = () => store.shownTabs.map(u => store.titleOf(store.byUid(u)));
            compare(names(), ["report", "plan"]); store.step(1); compare(store.note.text, "report"); store.step(1); compare(store.note.text, "plan");
            store.showCategory(""); compare(names(), ["loose", "report", "plan"]); compare(store.note.text, "loose");
            store.showCategory("Work"); compare(store.note.text, "plan");
        }
        function test_an_empty_one_leaves_no_blank_tabs_behind() {
            saved("loose"); folders("A", "B"); for (const c of ["A", "B", "A", ""]) store.showCategory(c);
            compare(store.tabs.count, 1); compare(store.note.text, "loose");
        }
        function test_closing_the_last_tab_of_one_stays_there() {
            saved("loose"); folders("Work"); store.showCategory("Work"); saved("report"); store.closeTab(store.current);
            compare(store.category, "Work"); compare(store.note.text, ""); compare(saved("next"), "/s/notes/Work/next.md");
        }
        function test_opening_one_from_elsewhere_shows_it() {
            folders("Work"); store.showCategory("Work"); disk.disk["/h/x.md"] = "x"; store.open("/h/x.md"); compare(store.category, ""); compare(store.note.text, "x");
        }
        function test_moving_a_note_moves_its_file() {
            const p = saved("report"); folders("Work"); type("report 2"); store.place(e(), "Work");
            compare(disk.disk["/s/notes/Work/report.md"], "report"); compare(disk.disk[p], undefined); verify(store.note.unsaved); verify(!store.note.lost);
            compare(store.categoryOf(store.note), "Work"); store.place(e(), ""); compare(store.note.path, p); compare(disk.disk[p], "report");
        }
        function test_a_taken_name_gets_a_number() {
            disk.disk["/s/notes/Work/a.txt"] = "theirs"; disk.disk["/s/notes/a.txt"] = "mine"; store.refresh(); store.open("/s/notes/a.txt");
            store.place(e(), "Work"); compare(disk.disk["/s/notes/Work/a 2.txt"], "mine"); compare(disk.disk["/s/notes/Work/a.txt"], "theirs");
        }
        function test_one_kept_elsewhere_moves_in() {
            disk.disk["/h/x.md"] = "x"; store.open("/h/x.md"); folders("Work"); store.place(e(), "Work"); store.refresh();
            compare(store.entries.map(x => x.path), ["/s/notes/Work/x.md"]); compare(store.outside, []);
        }
        function test_moving_one_out_of_sight_shows_another() {
            folders("A", "B"); store.showCategory("A"); saved("one"); store.create(); saved("two"); store.place(e(), "B");
            compare(store.category, "A"); compare(store.note.text, "one"); store.place(e(), "B"); compare(store.note.text, ""); compare(store.shownTabs.length, 1);
        }
        function test_renaming_one_keeps_what_is_open() {
            folders("Work"); store.showCategory("Work"); saved("report"); type("report 2"); store.writeDrafts(); store.create(); type("loose"); store.step(1);
            compare(store.renameCategory("Work", "Office"), ""); compare(store.categories, ["Office"]); compare(store.category, "Office");
            compare(disk.disk["/s/notes/Office/report.md"], "report"); compare(store.note.path, "/s/notes/Office/report.md"); verify(store.note.unsaved); verify(!store.note.lost);
            restart(); compare(store.category, "Office"); compare(store.shownTabs.length, 2); store.save(); compare(disk.disk["/s/notes/Office/report.md"], "report 2");
        }
        function test_deleting_one_keeps_every_note() {
            disk.disk["/s/notes/a.md"] = "loose"; folders("Work"); store.showCategory("Work"); saved("a"); store.create(); saved("b"); store.create(); type("draft");
            store.dropCategory("Work"); compare(store.categories, []); compare(store.category, "");
            compare([disk.disk["/s/notes/a.md"], disk.disk["/s/notes/a 2.md"], disk.disk["/s/notes/b.md"]], ["loose", "a", "b"]); compare(disk.trashed, []);
            compare(store.note.text, "draft"); store.save(); compare(store.note.path, "/s/notes/draft.md");
        }
        function test_a_folder_with_other_things_stays() {
            folders("Work"); store.showCategory("Work"); saved("a"); disk.disk["/s/notes/Work/photo.png"] = "p"; disk.disk["/s/notes/Work/.x"] = "h";
            store.dropCategory("Work"); compare(store.categories, ["Work"]); compare(disk.disk["/s/notes/a.md"], "a"); compare(disk.disk["/s/notes/Work/photo.png"], "p");
            verify(store.message.indexOf("photo.png") >= 0, store.message);
        }
        // Work: a (open, saved), b (open, typed in since), c (never opened) and a
        // draft in no file; and one note outside it
        function fill() {
            saved("loose"); folders("Work", "Home"); disk.disk["/s/notes/Home/h.md"] = "home"; disk.disk["/s/notes/Work/c.txt"] = "c\r\nc";
            store.showCategory("Work"); saved("a"); store.create(); saved("b"); type("b, unsaved"); store.create(); type("never saved"); store.writeDrafts(); store.refresh();
        }
        function texts() { return store.notes.map(n => n.text).sort(); }
        function test_deleting_one_with_its_notes_and_bringing_them_back() {
            fill(); store.dropContents("Work");
            compare(store.categories, ["Home"]); compare(store.category, ""); verify(!disk.exists("/s/notes/Work"));
            compare(texts(), ["loose"]); compare(store.tabs.count, 1); compare(drafts(), []);
            compare(disk.disk["/s/notes/Home/h.md"], "home"); compare(disk.disk["/s/notes/loose.md"], "loose");
            compare(disk.trashed.map(x => x[1]).sort(), ["a", "b", "b, unsaved", "c\r\nc", "never saved"]);
            verify(store.message.indexOf("4 notes") > 0 && store.message.indexOf("Ctrl+Z") > 0, store.message);
            verify(store.trash.undoDelete());
            compare([disk.disk["/s/notes/a.md"], disk.disk["/s/notes/b.md"], disk.disk["/s/notes/c.txt"]], ["a", "b", "c\r\nc"]);
            compare(texts(), ["a", "b, unsaved", "loose", "never saved"]); compare(drafts().length, 2); verify(!store.trash.undoDelete());
            restart(); compare(texts(), ["a", "b, unsaved", "loose", "never saved"]); compare(store.entries.length, 6);
        }
        function test_brought_back_into_a_category_that_is_there_again() {
            fill(); store.dropContents("Work"); folders("Work"); store.trash.undoDelete();
            compare(disk.disk["/s/notes/Work/a.md"], "a"); compare(store.entries.filter(x => x.category === "Work").length, 4);
        }
        function test_brought_back_beside_one_of_the_same_name() {
            fill(); disk.disk["/s/notes/a.md"] = "other"; store.dropContents("Work"); store.trash.undoDelete();
            compare([disk.disk["/s/notes/a.md"], disk.disk["/s/notes/a 2.md"]], ["other", "a"]);
        }
        function test_the_only_notes_leave_no_blank_tab_when_back() {
            store.closeTab(store.current); folders("Work"); store.showCategory("Work"); saved("a"); store.dropContents("Work");
            compare(store.tabs.count, 1); store.trash.undoDelete(); compare(store.tabs.count, 1); compare(store.note.text, "a");
        }
        function test_deleting_the_notes_touches_nothing_else() {
            fill(); const others = { "/s/notes/Work/photo.png": "p", "/s/notes/Work/.x": "h", "/s/notes/Work/deep/d.md": "d", "/s/notes/Work/odd.txt": "\ufffd\0" };
            Object.assign(disk.disk, others); store.dropContents("Work");
            for (const p in others) compare(disk.disk[p], others[p]);
            compare(store.categories, ["Work", "Home"]); verify(!disk.exists("/s/notes/Work/a.md"));
            verify(store.message.indexOf("stays") > 0 && store.message.indexOf("Ctrl+Z") > 0, store.message);
            store.trash.undoDelete(); compare(disk.disk["/s/notes/Work/a.md"], "a"); compare(disk.disk["/s/notes/Work/c.txt"], "c\r\nc");
        }
        function test_a_delete_that_stops_halfway_data() { return [{ tag: "a closed one", path: "/s/notes/Work/c.txt" }, { tag: "one typed in", path: "/s/notes/Work/b.md" }, { tag: "the first", path: "/s/notes/Work/a.md" }]; }
        function test_a_delete_that_stops_halfway(row) {
            fill(); const was = disk.disk[row.path]; disk.kept = [row.path]; store.dropContents("Work");
            compare(disk.disk[row.path], was); verify(store.categories.indexOf("Work") >= 0); compare(store.category, "Work");
            verify(store.message.indexOf("could not be deleted") > 0, store.message);
            store.trash.undoDelete(); compare(texts(), ["a", "b, unsaved", "loose", "never saved"]);
            compare([disk.disk["/s/notes/Work/a.md"], disk.disk["/s/notes/Work/b.md"], disk.disk["/s/notes/Work/c.txt"]], ["a", "b", "c\r\nc"]);
        }
        function test_with_a_full_disk_typed_text_is_not_deleted() {
            fill(); disk.full = true; store.dropContents("Work"); verify(texts().indexOf("b, unsaved") >= 0); verify(texts().indexOf("never saved") >= 0);
            verify(store.message.indexOf("could not be deleted") > 0, store.message);
        }
        function test_an_empty_one_keeps_the_last_undo() {
            saved("one"); store.trash.remove(); folders("Work"); verify(!store.holds("Work")); store.dropContents("Work"); compare(store.categories, []);
            verify(store.trash.undoDelete()); compare(store.note.text, "one");
        }
        function test_a_folder_that_went_is_no_longer_shown() {
            folders("Work"); store.showCategory("Work"); disk.dirs = disk.dirs.filter(d => d !== "/s/notes/Work"); store.refresh();
            compare(store.categories, []); compare(store.category, "");
        }
        function test_another_folder_keeps_the_old_categories_notes() {
            folders("Work"); store.showCategory("Work"); saved("report"); store.chosen = "/h/new"; store.refresh();
            compare(store.categories, []); compare(store.entries.map(x => x.path), ["/s/notes/Work/report.md"]);
        }
        function test_order_is_kept() { folders("A", "B"); store.orderCategories(["B", "A"]); restart(); compare(store.categories, ["B", "A"]); }
        function test_moving_a_note() {
            const p = saved("Idea");
            verify(store.saveTo("~/Obsidian/"));
            compare(disk.disk["/h/Obsidian/Idea.md"], "Idea");
            compare(disk.trashed.map(x => x[0]), [p]);
            store.refresh();
            compare(store.entries.map(e => e.path), ["/h/Obsidian/Idea.md"]);
        }
        function test_moving_never_replaces_a_file() {
            saved("Idea");
            disk.disk["/h/there.md"] = "x";
            verify(!store.saveTo("~/there"));
            compare(disk.disk["/h/there.md"], "x");
        }
        function test_only_notes_can_be_a_target() {
            saved("Idea");
            verify(!store.saveTo("~/.config/app.json"));
            verify(!store.saveTo("notes/x"));
        }
        function test_closing_a_tab_keeps_unsaved_text() {
            type("half a thought");
            const uid = store.current;
            store.closeTab(uid);
            store.refresh();
            compare(store.entries[0].title, "half a thought");
            store.openEntry(store.entries[0]);
            compare(store.note.text, "half a thought");
        }
        function test_tabs_come_back() {
            saved("one"); store.create(); saved("two"); store.create(); saved("three");
            store.step(1);
            restart();
            compare(store.tabs.count, 3);
            compare(store.note.text, "one");
        }
        function test_deleting_and_bringing_back() {
            const p = saved("one");
            type("one more");
            store.trash.remove();
            verify(!disk.exists(p));
            // both the saved note and the newer text can be found in the trash
            compare(disk.trashed.map(x => x[1]), ["one", "one more"]);
            store.trash.undoDelete();
            compare(disk.disk[p], "one");
            compare(store.note.text, "one more");
        }
        function test_a_note_that_cannot_be_trashed_stays() {
            const p = saved("one");
            disk.trashWorks = false;
            store.trash.remove();
            verify(disk.exists(p));
            compare(store.note.text, "one");
        }
        // a file that is no text can't be written back, only fetched from the trash
        function test_one_that_is_no_text_is_not_offered_back() {
            saved("one"); store.trash.remove(); disk.disk["/s/notes/latin.md"] = "caf\ufffd"; store.refresh();
            store.trash.removeEntry(store.entries.find(x => x.title === "latin"));
            compare(disk.trashed[1], ["/s/notes/latin.md", "caf\ufffd"]);
            verify(store.message.indexOf("in the trash") > 0 && store.message.indexOf("Ctrl+Z") < 0, store.message);
            // nor does an undo bring back the one deleted before it
            verify(!store.trash.undoDelete()); compare(Object.keys(disk.disk).filter(p => p.startsWith("/s/notes/")), []);
        }
        function test_mixed_line_ends_come_back_as_they_were() {
            disk.disk["/h/m.txt"] = "a\r\nb\nc"; store.open("/h/m.txt"); type("a\nb\nc\nd"); store.trash.remove(); store.trash.undoDelete();
            compare(disk.disk["/h/m.txt"], "a\r\nb\nc"); compare(store.note.text, "a\nb\nc\nd"); verify(store.note.unsaved);
        }
        // another app writes something that is no text over an open note
        function garble(p) { disk.disk[p] = "caf\ufffd"; disk.changed(p); }
        function test_an_open_note_outlives_its_file_turning_into_no_text_data() { return [{ tag: "untouched", typed: "one" }, { tag: "typed in after", typed: "one two" }]; }
        function test_an_open_note_outlives_its_file_turning_into_no_text(row) {
            const p = saved("one"); garble(p);
            compare(store.note.text, "one"); verify(store.note.unsaved); compare(drafts().length, 1);
            verify(store.message.indexOf("one.md") >= 0, store.message);
            type(row.typed); verify(store.save());
            compare(disk.disk[p], "caf\ufffd"); compare(disk.disk["/s/notes/one (mine).md"], row.typed); compare(store.note.path, "/s/notes/one (mine).md");
        }
        function test_nor_is_it_read_after_a_restart() {
            const p = saved("one"); garble(p); restart();
            compare(store.note.text, "one"); verify(store.note.unsaved); store.save();
            compare(disk.disk[p], "caf\ufffd"); compare(disk.disk["/s/notes/one (mine).md"], "one");
        }
        function test_nor_by_going_back_to_the_file() {
            const p = saved("one"); type("two"); garble(p); store.revert();
            compare(store.note.text, "two"); verify(/[Nn]ot a text file/.test(store.message), store.message); store.save(); compare(disk.disk[p], "caf\ufffd");
        }
        // typed or pasted here, that character is only a character
        function test_the_sign_for_no_text_can_be_typed() {
            const p = saved("a \ufffd"); disk.changed(p); verify(!store.note.unsaved);
            type("b"); store.revert(); compare(store.note.text, "a \ufffd");
            type("a \ufffd b"); store.writeDrafts(); restart(); verify(!store.note.lost); store.save(); compare(disk.disk[p], "a \ufffd b");
            store.trash.remove(); verify(store.trash.undoDelete()); compare(disk.disk[p], "a \ufffd b");
        }
        // a file can be read while another app is halfway through a letter
        function test_a_file_that_is_text_again_is_followed_again() {
            const p = saved("one"); garble(p); disk.disk[p] = "café"; disk.changed(p);
            compare(store.note.text, "café"); verify(!store.note.unsaved); compare(drafts(), []);
        }
        function test_but_not_over_what_was_typed_meanwhile() {
            const p = saved("one"); garble(p); type("two"); disk.disk[p] = "café"; disk.changed(p);
            compare(store.note.text, "two"); store.save(); compare(disk.disk[p], "café"); compare(disk.disk["/s/notes/one (mine).md"], "two");
        }
        function test_deleting_it_then_leaves_that_file() {
            const p = saved("one"); garble(p); store.trash.remove();
            compare(disk.disk[p], "caf\ufffd"); compare(disk.trashed.map(x => x[1]), ["one"]);
            store.trash.undoDelete(); compare(store.note.text, "one"); verify(store.note.unsaved); compare(disk.disk[p], "caf\ufffd");
        }

        function test_nor_when_it_had_been_typed_in_before() {
            const p = saved("one"); type("one!"); garble(p); type("one");
            verify(store.note.unsaved); store.save();
            compare(disk.disk[p], "caf\ufffd"); compare(disk.disk["/s/notes/one (mine).md"], "one");
        }
        // the note was told to be kept, and what comes is another file
        function test_a_file_made_anew_is_not_the_one_that_was_ruined() {
            const p = saved("one"); garble(p);
            delete disk.disk[p]; disk.changed(p); disk.disk[p] = ""; disk.changed(p);
            compare(store.note.text, "one"); verify(store.note.unsaved); compare(drafts().length, 1);
        }
        function test_nor_is_one_with_the_name_it_was_given_since() {
            const p = saved("one"); garble(p); compare(store.renameNote(store.note, "other"), "");
            disk.disk["/s/notes/other.md"] = "someone else"; disk.changed("/s/notes/other.md");
            compare(store.note.text, "one"); store.save(); compare(disk.disk["/s/notes/other.md"], "someone else");
        }
        function test_a_pasted_byte_order_mark_is_saved_once() {
            const p = saved("\ufeffhello"); verify(!store.note.unsaved); compare(disk.disk[p], "\ufeffhello");
            disk.disk[p] = "newer"; disk.changed(p); compare(store.note.text, "newer");
        }

        // the trash takes a moment, in which the user can type on
        function test_typing_while_it_is_deleted_keeps_the_note_data() { return [{ tag: "in a file", first: true }, { tag: "in none", first: false }]; }
        function test_typing_while_it_is_deleted_keeps_the_note(row) {
            if (row.first) saved("plan"); else type("plan");
            disk.trashing = []; store.trash.remove(); type("plan and more"); disk.finishTrash();
            compare(store.note.text, "plan and more"); verify(store.note.unsaved); compare(disk.trashed.map(x => x[1]), ["plan"]);
            verify(store.message.indexOf("Ctrl+Z") < 0, store.message);
            restart(); compare(store.note.text, "plan and more"); verify(store.save()); compare(files().map(f => disk.disk[f]), ["plan and more"]);
        }
        function test_so_does_saving_meanwhile() {
            type("plan"); disk.trashing = []; store.trash.remove(); type("plan and more"); store.save(); const p = store.note.path; disk.finishTrash();
            compare(store.note.path, p); compare(store.note.text, "plan and more"); verify(!store.note.unsaved); compare(disk.disk[p], "plan and more");
        }
        function test_a_copy_used_as_a_note_meanwhile_stays() {
            type("plan"); disk.trashing = []; disk.trashWorks = false; store.trash.remove();
            disk.disk["/s/notes/plan.md"] = "plan, a page of new text"; disk.finishTrash();
            compare(disk.disk["/s/notes/plan.md"], "plan, a page of new text");
        }

        function files() { return Object.keys(disk.disk).filter(p => p.startsWith("/s/notes/")).sort(); }
        function test_a_failed_delete_leaves_no_copies() {
            const p = saved("Plan"); type("Plan more"); disk.trashWorks = false;
            for (let i = 0; i < 3; i++) store.trash.remove();
            compare(files(), [p]); compare(disk.disk[p], "Plan"); compare(store.note.text, "Plan more"); compare(drafts().length, 1);
            restart(); compare(store.note.text, "Plan more");
        }
        function test_nor_one_of_a_note_in_no_file() {
            type("Plan"); disk.trashWorks = false; store.trash.remove(); store.trash.remove();
            compare(files(), []); compare(store.note.text, "Plan"); restart(); compare(store.note.text, "Plan");
        }
        function test_a_copy_that_could_not_be_written_whole_goes_too() {
            type("Plan"); disk.cut = true; store.trash.remove(); store.trash.remove();
            compare(files(), []); compare(store.note.text, "Plan"); compare(disk.trashed, []);
        }
        function test_a_delete_that_half_worked_data() { return [{ tag: "the copy stayed", kept: "/s/notes/Plan more.md", left: [] }, { tag: "the note stayed", kept: "/s/notes/Plan.md", left: ["/s/notes/Plan.md"] }]; }
        function test_a_delete_that_half_worked(row) {
            saved("Plan"); type("Plan more"); disk.kept = [row.kept]; store.trash.remove();
            compare(files(), row.left); compare(store.note.text, "Plan more"); verify(store.note.unsaved);
            restart(); compare(store.note.text, "Plan more");
            disk.kept = []; store.trash.remove(); compare(files(), []);
            verify(disk.trashed.some(x => x[1] === "Plan")); verify(disk.trashed.some(x => x[1] === "Plan more"));
        }
        // the copy is the only file with that text then
        function test_the_copy_stays_when_there_is_no_draft_of_it() {
            const p = saved("Plan"); type("Plan more"); disk.trashWorks = false; disk.noDrafts = true; store.trash.remove();
            compare(files(), ["/s/notes/Plan more.md", p]);
        }
        function test_windows_line_ends_are_kept() {
            disk.disk["/h/w.txt"] = "a\r\nb";
            verify(store.open("/h/w.txt"));
            compare(store.note.text, "a\nb");
            verify(!store.note.unsaved);
            type("a\nb\nc"); store.save();
            compare(disk.disk["/h/w.txt"], "a\r\nb\r\nc");
        }
        function test_a_binary_file_is_refused() {
            disk.disk["/h/b.txt"] = "a\u0000b";
            verify(!store.open("/h/b.txt"));
        }
        function test_revert() {
            saved("one"); type("two"); store.writeDrafts();
            store.revert();
            compare(store.note.text, "one");
            compare(drafts().length, 0);
        }
        function test_titles_data() {
            return [
                { tag: "heading", text: "\n\n# Big plan\nx", title: "Big plan", file: "Big plan" },
                { tag: "task", text: "- [ ] call mum", title: "call mum", file: "call mum" },
                { tag: "unsafe", text: "a/b: c?", title: "a/b: c?", file: "a b c" },
                { tag: "dots", text: "../../etc", title: "../../etc", file: "etc" },
                { tag: "nothing", text: " \n--\n", title: "", file: "Note" }
            ];
        }
        function test_titles(row) { compare(Notes.title(row.text), row.title); compare(Notes.fileName(row.text), row.file); }
        function test_reading_mode_loads_nothing() {
            compare(Notes.readable("![x](http://a/b.png) <img src='http://a'>"), "[x](http://a/b.png) &lt;img src='http://a'>");
        }
        function test_nothing_happens_while_it_is_off() {
            store.destroy(); disk.disk = {};
            store = createTemporaryObject(stores, t, { files: disk, on: false });
            compare(store.ready, false); compare(Object.keys(disk.disk), []);
            store.on = true; compare(store.ready, true);
        }
        function test_another_folder_keeps_the_old_notes_in_the_list() {
            store.edit(store.current, "old"); store.save();
            store.chosen = "~/Obsidian/";
            compare(store.folder, "/h/Obsidian");
            compare(store.entries.map(e => e.path), ["/s/notes/old.md"]);
            store.create(); store.edit(store.current, "fresh"); store.save();
            compare(disk.disk["/h/Obsidian/fresh.md"], "fresh");
        }
        // the store goes when the drawers stop, and comes back with them
        function test_a_folder_changed_while_it_was_away_is_noticed() {
            store.edit(store.current, "old"); store.save(); store.destroy(); wait(0);
            store = createTemporaryObject(stores, t, { files: disk, chosen: "/h/Obsidian" });
            store.refresh();
            compare(store.entries.map(e => e.path), ["/s/notes/old.md"]);
        }
        function test_stopping_loses_no_typing() {
            store.edit(store.current, "half a tho"); store.destroy(); wait(0);
            start(); compare(store.note.text, "half a tho");
        }
        function test_a_folder_that_cannot_be_used_is_told() {
            store.chosen = "/locked/x"; verify(store.message.indexOf("/locked/x") > 0);
        }
    }
}
