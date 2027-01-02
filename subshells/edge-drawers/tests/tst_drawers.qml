import QtQuick
import QtTest
import Quickshell.Io
import Quickshell.Services.SystemTray
import Lithic
import shell.modules.desktop.Singletons as Desktop
import "../qml/drawers"
import "../qml/drawers/kit"
import "../qml/drawers/leader.js" as Leader

// What every drawer of the plugin has in common, whichever it is.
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

        function test_the_test_knows_every_drawer() { compare(svc.drawers.map(d => d.drawerId), each_data().map(r => r.tag)); }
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
        function test_ctrl_p_is_the_pin_data() { return each_data(); }
        function test_ctrl_p_is_the_pin(row) {
            const d = show(row.tag), pin = () => keyClick(Qt.Key_P, Qt.ControlModifier);
            for (const page of ["main", "settings", "help"]) {
                d.page = page; wait(20);
                pin(); compare(d.mode, "pinned", page); pin(); compare(d.mode, "used", page);
            }
        }
        function test_ctrl_p_in_a_note_with_vim_keys() {
            const d = show("notes"); d.set("vim", true); wait(20);
            for (const k of ["", "i"]) { if (k) keyClick(k); keyClick(Qt.Key_P, Qt.ControlModifier); }
            compare(d.mode, "used");
        }
        // every setting on the page is one the drawer has, and the other way round
        function test_every_setting_can_be_changed_data() { return each_data(); }
        function test_every_setting_can_be_changed(row) {
            const d = show(row.tag); d.page = "settings"; wait(20);
            const page = pageOf(part("set-gap"));
            const keys = page.rows.filter(r => r.key).map(r => r.key).sort();
            compare(keys, Object.keys(svc.defaults.drawers[row.tag]).concat(Object.keys(svc.defaults.shared)).sort());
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
        // saving rebuilds the service, and every drawer has a page of its own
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
        function test_an_outline_is_as_large_and_has_its_name_in_the_accent_data() { return ["ryoku", "cyber"].map(s => ({ tag: s })); }
        function test_an_outline_is_as_large_and_has_its_name_in_the_accent(row) {
            const of = filled => { const s = createTemporaryObject(strips, stage, { style: row.tag, edge: "right", label: "TODO", filled: filled }); wait(20); return s; };
            const a = of(true), b = of(false);
            compare([b.depth, b.least], [a.depth, a.least]); verify(String(a.ink) !== String(b.ink));
            // filled with the drawers' background it is just as large, and written on as an outline is
            const c = of(true); c.calm = true; compare([c.depth, c.least], [a.depth, a.least]); compare(c.ink, b.ink); compare(c.ground, Theme.cardTop);
            compare(b.ground.a, 0);         // an outline covers nothing of the wallpaper
            a.destroy(); b.destroy(); c.destroy(); wait(0);
        }

        // in Original what is chosen is solid with dark writing; Ryoku's own marks are its own
        function test_what_is_chosen_is_solid_in_original() {
            const p = createTemporaryObject(plate, stage, { style: "cyber", part: "row", width: 200, height: 30 });
            compare(p.on(Theme.bright), Theme.bright);
            p.chosen = true; compare(p.base, Theme.accent); compare(p.on(Theme.bright), Theme.accentInk);
            p.split = 80; verify(p.base.a < 0.5);          // beside it the controls keep their colours
            p.part = "field"; compare(p.on(Theme.bright), Theme.bright);
            p.part = "row"; p.style = "ryoku"; compare(p.on(Theme.bright), Theme.bright);
            p.destroy(); wait(0);
        }

        // the slanted ends of a strip stop growing where it gets thick
        function test_the_ends_of_an_original_strip_do_not_stretch() {
            const find = item => { if (item.cut !== undefined) return item; for (const c of item.children) { const f = find(c); if (f) return f; } return null; };
            const s = createTemporaryObject(strips, stage, { style: "cyber", edge: "top", label: "TODO", width: 300, thickness: 2 }); wait(20);
            for (const t of [10, 20, 32]) { s.thickness = t; verify(find(s).cut > 0 && find(s).cut <= 16); }
            s.destroy(); wait(0);
        }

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
        function test_the_strip_says_what_you_type_data() { return each_data(); }
        function test_the_strip_says_what_you_type(row) {
            const d = show(row.tag), usual = d.label; compare(usual, row.tag.toUpperCase());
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

        function test_what_all_share_is_in_every_gear_folded_away_data() { return each_data(); }
        function test_what_all_share_is_in_every_gear_folded_away(row) {
            const d = show(row.tag), other = svc.drawers.find(o => o !== d); d.page = "settings"; wait(20);
            for (const k in svc.defaults.shared) verify(!part("set-" + k).visible, k);
            mouseClick(part("set-All drawers")); verify(part("set-stripFill").visible);
            part("set-stripThickness").item.nudge(1); compare(other.cfg.stripThickness, 8);
            keyClick(Qt.Key_Escape); compare(host.saved().stripThickness, 8); verify(!host.saved()[row.tag]);
            d.page = "settings"; wait(20); part("set-Reset these for every drawer").item.activate(); compare(other.cfg.stripThickness, 6);
            compare(d.cfg.width, svc.defaults.drawers[row.tag].width);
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
        // the library throws on a part it does not have (tests/stubs/Lithic)
        function shapes(item) {
            let n = item.objectName === "ryoku-shape" ? 1 : 0;
            for (const c of item.children) n += shapes(c);
            return n;
        }
        function test_only_the_ryoku_style_is_drawn_by_ryoku_data() { return each_data(); }
        function test_only_the_ryoku_style_is_drawn_by_ryoku(row) {
            const d = show(row.tag);
            d.page = "settings"; wait(20);
            // what someone gets who has chosen nothing
            compare(d.cfg.stripStyle, "ryoku"); verify(shapes(slot.item) > 0);
            // nothing of it is left in another
            Desktop.Config.style = "edge-drawers"; wait(20);
            compare(shapes(slot.item), 0); verify(!findChild(slot.item, "ryoku-switch"));
        }
        // the desktop's own design may change while the drawers are up
        function designs() { return ["lithic", "material", "adwaita", "fluent"]; }
        function test_every_design_of_ryoku_moves_nothing_data() {
            const out = [];
            for (const row of each_data()) for (const design of designs()) out.push({ tag: row.tag + " " + design, id: row.tag, design: design });
            return out;
        }
        function test_every_design_of_ryoku_moves_nothing(row) {
            const d = show(row.id), rest = slot.item.restHeight;
            Lithic.design = row.design; wait(20);
            fuzzyCompare(slot.item.restHeight, rest, 3);
            // ticks belong to the engraved design alone
            compare(findChild(slot.item, "ruler") !== null, row.design === "lithic");
            for (const page of ["settings", "help"]) { d.page = page; wait(20); }
            Lithic.design = "lithic";
        }
        // as dark as Ryoku's quick settings, not as light as its dialogs
        function test_the_panel_has_the_shade_of_the_quick_settings_data() {
            return [{ tag: "lithic", shade: "#231b14" }, { tag: "material", shade: "#1a120b" }, { tag: "adwaita", shade: "#231b14" }, { tag: "fluent", shade: "#231b14" }];
        }
        function test_the_panel_has_the_shade_of_the_quick_settings(row) {
            show("todo"); Lithic.design = row.tag;
            const panel = createTemporaryObject(plate, stage, { style: "ryoku", part: "panel" }); wait(20);
            compare(String(findChild(panel, "ryoku-shape").fill), row.shade);
            Lithic.design = "lithic";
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
