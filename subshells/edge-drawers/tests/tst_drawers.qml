import QtQuick
import QtTest
import Quickshell.Io
import Quickshell.Services.SystemTray
import Lithic
import shell.modules.desktop.Singletons as Desktop
import "../qml/drawers/keys.js" as Keymap
import "../qml/drawers"
import "../qml/drawers/kit"

// What every drawer has in common, whichever it is.
Item {
    id: stage
    width: 420; height: 900
    Host { id: host }
    Component { id: trayItem; FakeTrayItem {} }
    Component { id: plate; Plate {} }
    Component { id: strips; Strip { showLabel: true; thickness: 12; hovered: false; restOpacity: 1; width: 200; height: 200 } }
    Loader { id: slot; focus: true; width: 332; height: item ? item.implicitHeight : 0; onLoaded: item.live = true }

    TestCase {
        name: "Drawers"
        when: windowShown
        property var svc
        property var layout
        function init() {
            host.reset();
            SystemTray.items = { values: ["a", "b", "c"].map(id => createTemporaryObject(trayItem, stage, { id: id })) };
            const ids = ["system", "todo", "calendar", "notes", "tray"];
            layout = { top: { anchor: "start", items: ids, separators: ids.concat([""]).map(() => 8) } };
            svc = host.start({ layout: layout }, stage);
        }
        function cleanup() { slot.source = ""; wait(0); svc.destroy(); wait(0); }
        function each_data() { return ["system", "todo", "calendar", "notes", "tray"].map(id => ({ tag: id })); }
        function show(id) {
            const d = svc.drawer(id);
            d.fill(slot); d.open("TEST-1", "key"); wait(50);
            slot.item.focusInput();
            return d;
        }
        // the settings page a row is on
        function pageOf(item) { while (item && !item.controls) item = item.parent; return item; }
        function part(name) { const p = findChild(slot.item, name); verify(p, name); return p; }

        function test_new_drawers_start_off() {
            host.write({});
            compare(svc.drawers.filter(d => d.isOn).map(d => d.drawerId), ["system", "todo"]);
        }
        // side by side on an edge, strips of different depths look like a mistake
        function test_every_strip_is_as_deep_as_the_others_data() {
            const out = [];
            for (const style of ["ryoku", "cyber"]) for (const edge of ["top", "right", "bottom", "left"]) out.push({ tag: style + " " + edge, style: style, edge: edge });
            return out;
        }
        function test_every_strip_is_as_deep_as_the_others(row) {
            const depths = svc.drawers.map(d => {
                const s = createTemporaryObject(strips, stage, { style: row.style, edge: row.edge, label: d.label, face: d.face });
                wait(20); const depth = s.depth; s.destroy(); return depth;
            });
            compare(depths, depths.map(() => depths[0]));
        }
        function test_the_header_has_the_same_buttons_data() { return each_data(); }
        function test_the_header_has_the_same_buttons(row) {
            const d = show(row.tag);
            mouseClick(part("pin")); compare(d.mode, "pinned");
            mouseClick(part("pin")); compare(d.mode, "used");
            mouseClick(part("help")); compare(d.page, "help"); wait(20);
            keyClick(Qt.Key_Escape); compare(d.page, "main"); wait(20);
            mouseClick(part("settings")); compare(d.page, "settings"); wait(20);
            keyClick(Qt.Key_F1); compare(d.page, "help"); wait(20);
            keyClick(Qt.Key_F1); compare(d.page, "main"); wait(20);
            mouseClick(part("close")); compare(d.isOpen, false);
        }
        // five drawers that keep theirs take more than twice the memory
        function test_settings_and_help_are_there_only_while_shown_data() { return each_data(); }
        function test_settings_and_help_are_there_only_while_shown(row) {
            const d = show(row.tag), there = () => findChild(slot.item, "set-width") !== null;
            compare(there(), false);
            for (const page of ["settings", "help"]) {
                d.page = page; wait(20); compare(there(), true);
                d.page = "main"; wait(20); compare(there(), false);
            }
            verify(slot.item.view.activeFocus || slot.item.activeFocus);
        }
        function test_ctrl_p_is_the_pin_data() { return each_data(); }
        function test_ctrl_p_is_the_pin(row) {
            const d = show(row.tag), pin = () => keyClick(Qt.Key_P, Qt.ControlModifier);
            for (const page of ["main", "settings", "help"]) {
                d.page = page; wait(20);
                pin(); compare(d.mode, "pinned", page); pin(); compare(d.mode, "used", page);
            }
        }
        // a misspelt key would do nothing, and one without words would be a secret
        function test_every_key_is_real_and_in_the_help_data() { return each_data(); }
        function test_every_key_is_real_and_in_the_help(row) {
            const d = show(row.tag); d.page = "help"; wait(20);
            const seen = [], walk = i => { if (i.text) seen.push(i.text); for (const c of i.children) walk(c); }; walk(slot.item);
            for (const [, entries] of slot.item.view.keys.concat(slot.item.keys)) for (const e of entries) {
                for (const k of [].concat(...Keymap.all(e))) verify(k.key > 0 && k.mods >= 0, e.keys);
                verify(e.does, e.keys); verify(seen.indexOf(e.does) >= 0, e.does); verify(!e.keys || seen.some(t => t.indexOf(e.keys) === 0), e.keys);
            }
        }
        function test_tab_moves_between_settings() {
            const d = show("system"); d.page = "settings"; wait(20);
            keyClick(Qt.Key_Tab); const first = pageOf(part("set-gap")).current; verify(first);
            keyClick(Qt.Key_Tab); verify(pageOf(part("set-gap")).current !== first); keyClick(Qt.Key_Backtab, Qt.ShiftModifier); compare(pageOf(part("set-gap")).current, first);
        }
        function test_ctrl_p_in_a_note_with_vim_keys() {
            const d = show("notes"); d.set("vim", true); wait(20);
            for (const k of ["", "i"]) { if (k) keyClick(k); keyClick(Qt.Key_P, Qt.ControlModifier); }
            compare(d.mode, "used");
        }
        // each one on the page is changed there, and is in the file afterwards
        function test_every_setting_can_be_changed_data() { return each_data(); }
        function test_every_setting_can_be_changed(row) {
            const d = show(row.tag), was = Object.assign({}, d.cfg), own = svc.defaults.drawers[row.tag]; d.page = "settings"; wait(20);
            const page = pageOf(part("set-gap"));
            // what is typed has tests of its own: folders and the strip's text below, vimEscape in tst_notesbody
            const keys = Object.keys(own).concat(Object.keys(svc.defaults.shared)).filter(k => k !== "stripText" && k !== "vimEscape" && k.toLowerCase().indexOf("folder") < 0);
            for (const k of keys) {
                const control = part("set-" + k).item;
                control.activate(); if (d.cfg[k] === was[k]) control.nudge(-1);
                verify(d.cfg[k] !== was[k], k);
            }
            d.page = "main"; const saved = host.saved();
            for (const k of keys) compare(k in own ? saved[row.tag][k] : saved[k], d.cfg[k], k);
        }
        // ── a group that folds ──
        readonly property var lookKeys: ["gap", "width", "height", "opacity", "fontSize"]
        function shownLook() { return lookKeys.filter(k => part("set-" + k).visible); }
        function test_look_opens_and_closes_by_mouse() {
            const d = show("todo"); d.page = "settings"; wait(20);
            compare(shownLook(), []); compare(part("set-stripText").visible, true);
            mouseClick(part("set-Look")); compare(shownLook(), lookKeys);
            mouseClick(part("set-Look")); compare(shownLook(), []); compare(part("set-stripText").visible, true);
        }
        function test_look_opens_and_closes_by_key() {
            const d = show("todo"); d.page = "settings"; wait(20);
            const page = pageOf(part("set-Look")), head = part("set-Look").item;
            for (let i = 0; i < 3; i++) keyClick(Qt.Key_Down);
            compare(page.current, head);
            keyClick(Qt.Key_Down); compare(page.current, part("set-stripText").item);   // past what is hidden
            keyClick(Qt.Key_Up); keyClick(Qt.Key_Right); compare(shownLook(), lookKeys);
            keyClick(Qt.Key_Right); compare(shownLook(), lookKeys);
            keyClick(Qt.Key_Down); compare(page.current, part("set-gap").item);
            keyClick(Qt.Key_Up); keyClick(Qt.Key_Left); compare(shownLook(), []); compare(page.current, head);
        }
        function test_a_hidden_row_is_not_changed_by_the_keys() {
            const d = show("todo"), width = d.cfg.width; d.page = "settings"; wait(20);
            const page = pageOf(part("set-Look"));
            mouseClick(part("set-Look")); page.current = part("set-width").item;
            mouseClick(part("set-Look")); compare(page.current, null);
            keyClick(Qt.Key_Right); compare(d.cfg.width, width);
        }
        // every drawer has a page of its own
        function test_an_open_look_stays_open_in_the_next_drawer() {
            let d = show("todo"); d.page = "settings"; wait(20); mouseClick(part("set-Look"));
            d.close(); slot.source = ""; wait(0);
            d = show("notes"); d.page = "settings"; wait(20); compare(shownLook(), lookKeys);
        }
        // ── height ──
        function inner(d) { return d.cfg.height - 28; }
        function test_a_set_height_is_the_drawers_height_data() { return each_data(); }
        function test_a_set_height_is_the_drawers_height(row) {
            const d = show(row.tag), auto = slot.item.restHeight;
            for (const px of [900, 640]) {
                d.set("height", px); wait(20);
                compare(slot.item.implicitHeight, inner(d)); compare(slot.item.restHeight, inner(d));
                // the page fills it, to the bottom and no further
                verify(Math.abs(slot.item.view.childrenRect.height - inner(d)) <= 3, slot.item.view.childrenRect.height + " " + inner(d));
            }
            d.set("height", 0); wait(20); compare(slot.item.restHeight, auto);
        }
        function test_it_is_never_too_short_to_use_data() { return each_data(); }
        function test_it_is_never_too_short_to_use(row) {
            const d = show(row.tag); d.set("height", 20); wait(20);
            compare(slot.item.restHeight, slot.item.view.minHeight); verify(slot.item.view.minHeight >= 100);
        }
        function test_the_height_setting_starts_at_the_drawers_own() {
            const d = show("calendar"), auto = Math.round((slot.item.restHeight + 28) / 20) * 20; d.page = "settings"; wait(20);
            const st = part("set-height").item, low = st.row.from;
            compare(st.isAuto, true);
            st.nudge(1); compare(d.cfg.height, auto + 20); compare(part("set-maxRows").visible, false);
            for (let i = 0; i < 60 && d.cfg.height !== low; i++) st.nudge(-1);
            compare(d.cfg.height, low);
            st.nudge(-1); compare(d.cfg.height, 0); compare(part("set-maxRows").visible, true);
        }
        function test_a_short_system_drawer_scrolls() {
            const d = show("system"); d.set("height", 140); wait(20);
            const rows = part("rows"); verify(rows.contentHeight > rows.height);
            slot.item.focusInput(); keyClick(Qt.Key_Down); verify(rows.contentY > 0);
            keyClick(Qt.Key_K, Qt.ControlModifier); compare(rows.contentY, 0);
            keyClick(Qt.Key_J, Qt.ControlModifier); verify(rows.contentY > 0);
        }
        // ── a strip that is not filled ──



        // ── the date on a side edge ──
        function test_the_date_is_on_one_line_unless_stacked() {
            const d = svc.drawer("calendar");
            const s = createTemporaryObject(strips, stage, { style: "ryoku", edge: "left", label: "", face: d.face }); wait(20);
            compare(s.depth, 24); const one = s.least; verify(one > 120);
            d.set("stripLines", "stacked"); wait(20); verify(s.least < one);
            s.destroy(); wait(0);
        }

        function test_the_trays_strip_shows_icons_or_its_name() {
            const d = svc.drawer("tray"); verify(d.face); compare(d.icons.length, 3);
            d.set("stripShows", "name"); compare(d.face, null);
            d.set("stripShows", "icons"); SystemTray.items = { values: [] }; compare(d.face, null);
        }

        // ── the text on the strip ──
        function test_the_strip_says_what_you_type() {
            const d = show("todo"), usual = d.label; compare(usual, "TODO");
            d.page = "settings"; wait(20);
            const field = part("set-stripText"); pageOf(field).current = field.item; keyClick(Qt.Key_Return); wait(0);
            for (const c of "Work and other things") keyClick(c);
            keyClick(Qt.Key_Return); compare(d.cfg.stripText, "Work and other t"); compare(d.label, "Work and other t");
            d.set("stripText", ""); compare(d.label, usual);
        }
        function test_the_calendars_strip_shows_the_time_or_its_name() {
            const d = svc.drawer("calendar"); verify(d.face);
            d.set("stripShows", "name"); compare(d.face, null);
        }

        function test_what_all_share_is_in_every_gear_folded_away() {
            const d = show("todo"), other = svc.drawers.find(o => o !== d); d.page = "settings"; wait(20);
            for (const k in svc.defaults.shared) verify(!part("set-" + k).visible, k);
            mouseClick(part("set-All drawers")); verify(part("set-stripFill").visible);
            part("set-stripThickness").item.nudge(1); compare(other.cfg.stripThickness, 8);
            keyClick(Qt.Key_Escape); compare(host.saved().stripThickness, 8); verify(!host.saved().todo);
            d.page = "settings"; wait(20); part("set-Reset these for every drawer").item.activate(); compare(other.cfg.stripThickness, 6);
            compare(d.cfg.width, 440);
        }
        function test_changes_reset_and_save() {
            const d = show("notes"); d.page = "settings"; wait(20);
            for (let i = 0; i < 3; i++) keyClick(Qt.Key_Down);    // past the action and All drawers, Look
            keyClick(Qt.Key_Return); keyClick(Qt.Key_Down);       // open it, the gap
            keyClick(Qt.Key_Right); compare(d.cfg.gap, 10);
            compare(svc.drawer("todo").cfg.gap, 8);
            mouseClick(part("reset")); compare(d.cfg.gap, 8);
            keyClick(Qt.Key_Right); keyClick(Qt.Key_Escape);
            const saved = host.saved();
            compare(saved.notes.gap, 10); compare(saved.todo, undefined);
        }
        function test_a_text_setting() {
            const d = show("notes"); d.page = "settings"; wait(20);
            const field = part("set-folder"), page = pageOf(field);
            page.current = field.item; keyClick(Qt.Key_Return); wait(0);
            for (const c of "notes") keyClick(c);
            keyClick(Qt.Key_Return); compare(d.cfg.folder, "");             // refused, and told why
            compare(field.item.problem, "A folder starts with / or ~/");
            keyClick(Qt.Key_Home); keyClick("/"); keyClick(Qt.Key_Return); compare(d.cfg.folder, "/notes");
            keyClick(Qt.Key_Return); keyClick("x"); keyClick(Qt.Key_Escape); compare(d.cfg.folder, "/notes"); compare(d.page, "settings");
        }
        function test_choosing_the_task_folder() {
            const d = show("todo"); d.page = "settings"; wait(20);
            const field = part("set-folder"), page = pageOf(field);
            page.current = field.item; keyClick(Qt.Key_Return); wait(0);
            Fake.output.find = "0 t\n";
            for (const c of "/t") keyClick(c);
            keyClick(Qt.Key_Return); compare(d.cfg.folder, "");             // not before the tasks are there
            for (let i = 0; i < 6; i++) Fake.finishAll();
            compare(d.cfg.folder, "/t");
            // saved at once: the tasks have moved already
            const saved = host.saved();
            compare(saved.todo.folder, "/t");
            // Reset is for how a drawer looks and works, not for where things are
            mouseClick(part("reset")); compare(d.cfg.folder, "/t");
        }
        function test_a_task_folder_that_fails_says_why() {
            const d = show("todo"); d.page = "settings"; wait(20);
            const field = part("set-folder"), page = pageOf(field);
            page.current = field.item; keyClick(Qt.Key_Return); wait(0);
            Fake.codes = { mkdir: 1 };
            for (const c of "/t") keyClick(c);
            keyClick(Qt.Key_Return); Fake.finishAll();
            verify(field.item.problem !== ""); compare(d.cfg.folder, "");
        }
        // a style says how things look, never where they are
        function test_a_style_moves_nothing_data() { return each_data(); }
        function test_a_style_moves_nothing(row) {
            const d = show(row.tag), rest = slot.item.restHeight;
            Desktop.Config.style = "edge-drawers"; wait(20);
            compare(d.cfg.stripStyle, "cyber");
            fuzzyCompare(slot.item.restHeight, rest, 3);
            for (const page of ["settings", "help"]) { d.page = page; wait(20); }
        }
        function test_ryokus_switch_shows_and_flips_the_setting() {
            const d = show("system");
            d.page = "settings"; wait(20);
            const row = part("set-showCpu"), sw = findChild(row, "ryoku-switch");
            verify(sw); compare(sw.checked, true);
            row.parent.parent.parent.contentY = row.y; wait(20);
            mouseClick(sw); compare(d.cfg.showCpu, false); compare(sw.checked, false);
            mouseClick(sw); compare(d.cfg.showCpu, true); compare(sw.checked, true);
        }
        // the layout goes by the height at rest, so settings may not change it
        function test_settings_and_help_move_no_other_drawer_data() { return each_data(); }
        function test_settings_and_help_move_no_other_drawer(row) {
            const d = show(row.tag), rest = slot.item.restHeight;
            for (const page of ["settings", "help"]) {
                d.page = page; wait(20);
                compare(slot.item.restHeight, rest); verify(slot.item.implicitHeight <= slot.item.maxHeight + 1); verify(slot.item.implicitHeight >= 260);
            }
        }
        function test_closed_drawers_start_nothing() {
            // no notes folder is made while the notes are off
            svc.destroy(); wait(0); host.reset(); svc = host.start({}, stage);
            verify(!Fake.ran("mkdir").some(c => c.join(" ").indexOf("/notes") >= 0));
            // and Quickshell's tray, which can't be stopped again, is not touched
            compare(svc.drawer("tray").icons, []); verify(!Fake.views.some(v => v.path.indexOf("/tray.json") >= 0));
        }
    }
}
