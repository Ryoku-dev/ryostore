import QtQuick
import QtTest
import Quickshell.Io
import "../qml/drawers"
import "../qml/drawers/kit"

// The calendar as it is used: keys and clicks in, the chosen day and the
// events out.
Item {
    id: stage
    width: 360; height: 600

    FakeCtl { id: ctl; own: ({ weekStart: "monday", timeFormat: "HH:mm", stripLines: "one", maxRows: 3 }) }
    EventStore { id: list; dir: "/s" }
    CalendarBody {
        id: body
        anchors.fill: parent
        ctl: ctl
        events: list
        now: new Date(2026, 11, 23, 14, 5)
        live: true
        Keys.onEscapePressed: ctl.close()   // as Drawer.qml does
    }

    Component { id: twiceC; Twice {} }
    TestCase {
        name: "CalendarBody"
        when: windowShown

        function init() {
            Fake.finishAll();
            list.items = [];
            list.undoable = [];
            ctl.reset();
            body.now = new Date(2026, 11, 23, 14, 5);
            body.live = false; body.live = true;
            body.focusInput();
            if (body.busy) keyClick(Qt.Key_Escape);
            wait(0);
        }
        function type(text) { for (const c of text) keyClick(c); }

        function test_deleting_another_event_leaves_the_chosen_one() {
            for (const x of ["a", "b", "c"]) { type(x); keyClick(Qt.Key_Return); }
            for (let i = 0; i < 2; i++) keyClick(Qt.Key_J, Qt.ControlModifier);
            wait(20); mouseClick(part("event-a"), 40, 8, Qt.RightButton); wait(20); mouseClick(part("pick-Delete")); wait(20);
            for (let i = 0; i < 2; i++) keyClick(Qt.Key_D, Qt.ControlModifier);
            compare(body.view.agenda.map(e => e.text), ["c"]);
        }
        function test_opens_on_today() { compare(body.view.day, "2026-12-23"); }
        function test_arrows_move_by_day_and_week() {
            keyClick(Qt.Key_Right); compare(body.view.day, "2026-12-24");
            keyClick(Qt.Key_Down); compare(body.view.day, "2026-12-31");
            keyClick(Qt.Key_Left); keyClick(Qt.Key_Up); compare(body.view.day, "2026-12-23");
        }
        function test_page_keys_change_month_and_home_returns() {
            keyClick(Qt.Key_PageDown); compare(body.view.day, "2027-01-23");
            keyClick(Qt.Key_PageUp); keyClick(Qt.Key_PageUp); compare(body.view.day, "2026-11-23");
            keyClick(Qt.Key_Home); compare(body.view.day, "2026-12-23");
        }
        function test_arrows_edit_the_text_once_something_is_typed() {
            type("ab"); keyClick(Qt.Key_Left);
            compare(body.view.day, "2026-12-23");
            verify(body.busy);
        }
        function test_typing_adds_an_event_to_the_chosen_day() {
            keyClick(Qt.Key_Right);
            type("9:30 dentist"); keyClick(Qt.Key_Return);
            const got = list.forDate("2026-12-24");
            compare(got.length, 1);
            compare(got[0].time, "09:30");
            compare(got[0].text, "dentist");
            verify(!body.busy);
        }
        function test_blank_line_adds_nothing() {
            type("  "); keyClick(Qt.Key_Return);
            compare(list.items.length, 0);
        }
        function test_removing_an_event_can_be_undone() {
            type("lunch"); keyClick(Qt.Key_Return);
            type("8:00 run"); keyClick(Qt.Key_Return);
            // all-day first, then by time
            compare(list.forDate("2026-12-23").map(e => e.text), ["lunch", "run"]);
            keyClick(Qt.Key_J, Qt.ControlModifier); keyClick(Qt.Key_J, Qt.ControlModifier);
            twice(Qt.Key_D, Qt.ControlModifier);
            compare(list.forDate("2026-12-23").map(e => e.text), ["lunch"]);
            keyClick(Qt.Key_Z, Qt.ControlModifier);
            compare(list.forDate("2026-12-23").map(e => e.text), ["lunch", "run"]);
            // and it is all in the file
            compare(JSON.parse(Fake.files["/s/events.json"]).length, 2);
        }
        function twice(key, mods) { keyClick(key, mods); keyClick(key, mods); }
        readonly property int ctrl: Qt.ControlModifier
        readonly property int both: Qt.ControlModifier | Qt.ShiftModifier
        function put(...lines) { for (const l of lines) { type(l); keyClick(Qt.Key_Return); } }
        function on(day) { return list.forDate(day).map(e => (e.time ? e.time + " " : "") + e.text); }
        function part(name) { const p = findChild(body, name); verify(p, name); return p; }
        function test_ctrl_h_and_l_go_by_day_and_with_shift_by_month() {
            keyClick(Qt.Key_L, ctrl); compare(body.view.day, "2026-12-24"); keyClick(Qt.Key_H, ctrl); compare(body.view.day, "2026-12-23");
            keyClick(Qt.Key_L, both); compare(body.view.day, "2027-01-23"); keyClick(Qt.Key_H, both); compare(body.view.day, "2026-12-23");
        }
        function test_another_key_in_between_calls_it_off_data() {
            return [{ tag: "another event", key: Qt.Key_J, mods: ctrl }, { tag: "a letter", key: Qt.Key_X, mods: 0 }, { tag: "the letter d", key: Qt.Key_D, mods: 0 }, { tag: "the whole day", key: Qt.Key_D, mods: both }];
        }
        function test_another_key_in_between_calls_it_off(row) {
            put("a", "b"); keyClick(Qt.Key_J, ctrl); keyClick(Qt.Key_D, ctrl); keyClick(row.key, row.mods); keyClick(Qt.Key_D, ctrl);
            compare(list.items.length, 2);
            keyClick(Qt.Key_D, ctrl); compare(list.items.length, 1);
        }
        function test_only_a_new_press_confirms() {
            const t = createTemporaryObject(twiceC, stage);
            const down = { isAutoRepeat: false }, held = { isAutoRepeat: true };
            verify(!t.press("a", down)); for (let i = 0; i < 9; i++) verify(!t.press("a", held));
            verify(!t.press("b", down)); verify(!t.press("a", down)); verify(t.press("a", down)); verify(!t.press("a", down));
            tryCompare(t, "waiting", "", 5000);
        }
        function test_a_whole_day_goes_and_comes_back() {
            put("a", "9:00 b"); keyClick(Qt.Key_L, ctrl); put("c"); keyClick(Qt.Key_H, ctrl);
            keyClick(Qt.Key_D, both); compare(list.items.length, 3); compare(part("hint").color, Theme.danger); keyClick(Qt.Key_D, both);
            compare(on("2026-12-23"), []); compare(on("2026-12-24"), ["c"]);
            keyClick(Qt.Key_Z, ctrl); compare(on("2026-12-23"), ["a", "09:00 b"]);
            compare(JSON.parse(Fake.files["/s/events.json"]).length, 3);
        }
        function test_changing_an_event() {
            put("9:00-10:30 run", "lunch"); const id = list.forDate("2026-12-23")[1].id;
            keyClick(Qt.Key_J, ctrl); keyClick(Qt.Key_J, ctrl); keyClick(Qt.Key_E, ctrl);
            type("ning"); keyClick(Qt.Key_Return); compare(on("2026-12-23"), ["lunch", "09:00 running"]);
            const e = list.forDate("2026-12-23")[1]; compare([e.id, e.endTime], [id, "10:30"]); verify(!body.busy);
            // Escape, an empty line and another day all leave it as it was
            for (const leave of [() => keyClick(Qt.Key_Escape), () => { keyClick(Qt.Key_A, ctrl); keyClick(Qt.Key_Backspace); keyClick(Qt.Key_Return); }, () => { keyClick(Qt.Key_L, ctrl); keyClick(Qt.Key_H, ctrl); }]) {
                keyClick(Qt.Key_J, ctrl); keyClick(Qt.Key_J, ctrl); keyClick(Qt.Key_E, ctrl); type("x"); leave();
                verify(!body.busy); compare(on("2026-12-23"), ["lunch", "09:00 running"]);
                body.view.select(-1);
            }
            put("new"); compare(list.items.length, 3); compare(ctl.calls, []);
        }
        function test_the_menu_of_an_event_data() { return [{ tag: "right click", key: false }, { tag: "Ctrl+M", key: true }]; }
        function test_the_menu_of_an_event(row) {
            const ask = () => { if (row.key) { body.view.select(0); keyClick(Qt.Key_M, ctrl); } else mouseClick(part("event-run"), 60, 10, Qt.RightButton); wait(20); };
            put("run"); ask(); mouseClick(part("pick-Edit")); wait(20); type("s"); keyClick(Qt.Key_Return); compare(on("2026-12-23"), ["runs"]);
            list.items = []; put("run"); ask(); mouseClick(part("pick-Delete")); wait(20); compare(list.items, []);
            put("x"); compare(list.items.length, 1);       // the field has the keyboard
        }
        function test_the_menu_of_a_day_data() { return [{ tag: "right click", key: false }, { tag: "Ctrl+Shift+M", key: true }]; }
        function test_the_menu_of_a_day(row) {
            keyClick(Qt.Key_L, ctrl); put("a", "b"); if (row.key) keyClick(Qt.Key_M, both); else { keyClick(Qt.Key_H, ctrl); mouseClick(part("day-2026-12-24"), 10, 10, Qt.RightButton); }
            wait(20); mouseClick(part("pick-Delete its 2 events")); wait(20); compare(list.items, []); compare(body.view.day, "2026-12-24");
            keyClick(Qt.Key_M, both); wait(20); mouseClick(part("pick-Go to today")); compare(body.view.day, "2026-12-23");
        }
        function test_escape_clears_the_text_then_closes() {
            type("x"); keyClick(Qt.Key_Escape);
            verify(!body.busy); compare(ctl.calls.length, 0);
            keyClick(Qt.Key_Escape); compare(ctl.calls.length, 1);
        }
        function test_clicking_a_day_chooses_it() {
            const cell = findChild(body, "day-2027-01-02");
            mouseClick(cell);
            compare(body.view.day, "2027-01-02");
            // its month is now shown, so it has moved up
            verify(findChild(body, "day-2027-01-31") !== null);
        }
        function test_reopening_starts_at_today_again() {
            keyClick(Qt.Key_PageDown);
            body.live = false; body.live = true;
            compare(body.view.day, "2026-12-23");
        }
        function test_midnight_moves_today_along() {
            body.live = false;
            body.now = new Date(2026, 11, 24, 0, 0);
            body.live = true;
            compare(body.view.day, "2026-12-24");
        }
        function test_midnight_does_not_move_a_day_you_chose() {
            keyClick(Qt.Key_Right); keyClick(Qt.Key_Right);
            body.now = new Date(2026, 11, 24, 0, 0);
            compare(body.view.day, "2026-12-25");
        }
        function test_height_does_not_change_with_the_day() {
            const h = body.implicitHeight;
            for (let i = 0; i < 6; i++) { type("e" + i); keyClick(Qt.Key_Return); }
            compare(body.implicitHeight, h);
            keyClick(Qt.Key_PageDown);
            compare(body.implicitHeight, h);
        }
        function test_undo_goes_to_the_day_of_the_event() {
            type("lunch"); keyClick(Qt.Key_Return);
            keyClick(Qt.Key_J, Qt.ControlModifier); twice(Qt.Key_D, Qt.ControlModifier);
            keyClick(Qt.Key_PageDown); keyClick(Qt.Key_Z, Qt.ControlModifier);
            compare(body.view.day, "2026-12-23");
            compare(list.items.length, 1);
        }
        function test_a_file_with_something_odd_in_it_keeps_the_rest() {
            const r = list.clean({ text: "x", date: "2026-02-30" });
            compare(r, null);
            compare(list.clean({ text: "x", date: "2026-02-28", colour: "red" }).colour, "red");
        }
    }
}
