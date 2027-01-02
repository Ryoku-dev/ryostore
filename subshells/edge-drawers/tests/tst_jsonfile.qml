import QtQuick
import QtTest
import Quickshell.Io
import "../qml/drawers"

// The task file, through the store that keeps it: what is written when, and what
// happens to one that is damaged. Events use the same JsonFile.
Item {
    id: top
    Component { id: stores; TaskStore { stateDir: "/s"; home: "/home/me" } }
    TestCase {
        name: "JsonFile"
        readonly property string path: "/s/todos.json"
        property var store
        function init() { Fake.reset(); }
        function start(text) {
            if (text !== undefined) Fake.files[path] = text;
            store = createTemporaryObject(stores, top);
        }
        function test_nothing_is_written_before_the_file_is_read() {
            start('[{"id":"1","text":"old"}]');
            compare(store.add("new"), false);
            Fake.finishAll();
            compare(store.items.map(t => t.text), ["old"]);
            compare(store.add("new"), true);
            compare(JSON.parse(Fake.files[path]).map(t => t.text), ["new", "old"]);
        }
        function test_a_first_start_can_save() { start(); Fake.finishAll(); verify(store.add("a")); }
        function test_another_programs_change_shows() {
            start("[]"); Fake.finishAll();
            Fake.write(path, '[{"id":"1","text":"from elsewhere","done":true}]');
            compare(store.items.length, 1); compare(store.doneCount, 1);
        }
        function test_a_damaged_file_is_copied_before_it_is_replaced() {
            start('[{"id":"1","text":"good"},7]'); Fake.finishAll();
            compare(store.add("x"), false);
            tryVerify(() => Fake.ran("cp").length === 1, 2000);
            compare(JSON.parse(Fake.files[path]).length, 2);       // not touched yet
            Fake.finishAll();
            compare(Fake.ran("cp")[0][2], path);
            verify(Fake.ran("cp")[0][3].indexOf("/todos.corrupt-") > 0);
            compare(JSON.parse(Fake.files[path]).map(t => t.text), ["good"]);
            verify(store.notice.indexOf("The task file was damaged") === 0);
            verify(store.add("x"));
        }
        function test_undo_puts_tasks_back_where_they_were() {
            start('[{"id":"1","text":"a","done":true},{"id":"2","text":"b"},{"id":"3","text":"c","done":true}]'); Fake.finishAll();
            store.clearDone(); compare(store.items.map(t => t.text), ["b"]);
            store.undo(); compare(store.items.map(t => t.text), ["a", "b", "c"]);
        }

        // ── a folder of the user's own ──
        property var told
        function startIn(folder) { store = createTemporaryObject(stores, top, { chosen: folder }); }
        function moveTo(folder) {
            told = null;
            store.moveTo(folder, wrong => { told = wrong; if (wrong === "") store.chosen = folder; });
            for (let i = 0; i < 6; i++) { Fake.finishAll(); wait(0); }
        }
        function test_the_tasks_are_kept_in_the_folder_chosen() {
            Fake.files["/home/me/Tasks/todos.json"] = '[{"id":"1","text":"there"}]';
            startIn("~/Tasks/"); Fake.finishAll();
            compare(store.items.map(t => t.text), ["there"]);
            store.add("new");
            compare(JSON.parse(Fake.files["/home/me/Tasks/todos.json"]).length, 2);
            compare(Fake.files[path], undefined);
        }
        function test_choosing_a_folder_moves_the_tasks_there() {
            start('[{"id":"1","text":"a"}]'); Fake.files["/s/todo-categories.json"] = '{"names":["Work"]}'; Fake.finishAll();
            Fake.output.find = "0 T\n";
            moveTo("/T");
            compare(told, "");
            compare(Fake.ran("mv").map(c => c.slice(-2)), [["/s/todos.json", "/T/todos.json"], ["/s/todo-categories.json", "/T/todo-categories.json"]]);
        }
        function test_the_very_first_task_moves_too() {
            start(); Fake.finishAll(); store.add("a"); Fake.output.find = "0 T\n";
            moveTo("/T"); compare(Fake.ran("mv").map(c => c[4]), ["/s/todos.json"]);
        }
        function test_a_list_already_there_is_used_and_nothing_is_moved() {
            start('[{"id":"1","text":"a"}]'); Fake.finishAll();
            Fake.files["/T/todos.json"] = '[{"id":"2","text":"b"}]'; Fake.output.find = "0 T\n1 todos.json\n";
            moveTo("/T");
            compare(told, ""); compare(Fake.ran("mv"), []);
            compare(store.items.map(t => t.text), ["b"]);
            verify(store.notice.indexOf("/s/todos.json") > 0);      // where the other one is
        }
        function test_a_folder_that_cannot_be_used_changes_nothing_data() {
            return [
                { tag: "it can't be made", codes: { mkdir: 1 }, find: "0 T\n" },
                { tag: "it can't be written to", codes: {}, find: "" },
                { tag: "the move fails", codes: { mv: 1 }, find: "0 T\n" }
            ];
        }
        function test_a_folder_that_cannot_be_used_changes_nothing(row) {
            start('[{"id":"1","text":"a"}]'); Fake.finishAll();
            Fake.codes = row.codes; Fake.output.find = row.find;
            moveTo("/T");
            verify(told !== "" && told !== null);
            compare(store.items.map(t => t.text), ["a"]); verify(store.add("b"));
        }
        // an edit between two folders must not put one's tasks in the other
        function test_nothing_is_written_while_the_folder_changes() {
            start('[{"id":"1","text":"a"}]'); Fake.finishAll();
            store.chosen = "/T"; compare(store.add("b"), false); compare(Fake.files["/T/todos.json"], undefined);
        }
        // a drive not mounted yet: making the folder would hide the tasks on it
        function test_a_folder_that_is_gone_is_told_and_not_made_data() {
            // the settings arrive after the service is built
            return [{ tag: "at the start", late: false }, { tag: "chosen later", late: true }];
        }
        function test_a_folder_that_is_gone_is_told_and_not_made(row) {
            Fake.codes = { find: 1 }; Fake.files["/T/todos.json"] = '[{"id":"1","text":"a"}]';
            startIn(row.late ? "" : "/T"); Fake.finishAll(); Fake.commands = [];
            if (row.late) { store.chosen = "/T"; wait(0); Fake.finishAll(); }
            verify(store.notice.indexOf("/T") >= 0); compare(store.add("b"), false);
            compare(Fake.ran("mkdir"), []);
            Fake.codes = {};
            tryVerify(() => { Fake.finishAll(); return store.items.length === 1; }, 5000);
            compare(store.notice, ""); verify(store.add("b"));
        }
        // a drive taken out: a new file in its place would be hidden when it is back
        function test_a_folder_that_goes_is_told_and_not_made_again_data() { return [{ tag: "unnoticed", seen: false }, { tag: "its file is seen to go", seen: true }]; }
        function test_a_folder_that_goes_is_told_and_not_made_again(row) {
            const file = "/T/todos.json", text = '[{"id":"1","text":"a"}]';
            Fake.files[file] = text; startIn("/T"); Fake.finishAll();
            verify(store.add("b"));
            delete Fake.files[file]; Fake.codes = { find: 1 };
            if (row.seen) for (const v of Fake.views) if (v.path === file) v.fileChanged();
            compare(store.add("c"), false); wait(0); Fake.finishAll();
            compare(Fake.files[file], undefined);
            compare(store.items.map(t => t.text), ["b", "a"]);
            verify(store.notice.indexOf("/T") >= 0);
            Fake.codes = {}; Fake.files[file] = text;
            tryVerify(() => { Fake.finishAll(); return store.items.length === 1; }, 5000);
            compare(store.notice, ""); verify(store.add("c"));
        }
    }
}
