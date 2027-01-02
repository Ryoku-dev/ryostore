import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import shell.services as Ryoku
import shell.modules.desktop.Singletons as Desktop
import "../qml/drawers"
import "../qml/drawers/kit" as Own
import "../qml/drawers/layout.js" as Layout

// The set: which drawers are drawn where, and what its settings file holds.
Item {
    id: top
    Host { id: host }

    TestCase {
        name: "Main"
        property var svc: null

        function init() { host.reset(); }
        function cleanup() { if (svc) svc.destroy(); svc = null; wait(0); }
        function start(settings) { svc = host.start(settings); }
        function later() { wait(0); host.settle(); }

        // ── when it draws ──
        function test_a_tile_brings_the_drawers() {
            svc = host.make({}); host.settle(); wait(0); compare(svc.drawing, false);
            host.tile(svc); later(); compare(svc.drawing, true); compare(svc.screens.map(s => s.name), ["TEST-1"]);
        }
        // Ryoku's widget list shows a real tile as its picture
        function test_a_preview_does_not() {
            Desktop.Config.on = {}; svc = host.make({}); host.tile(svc); host.settle(); later(); compare(svc.drawing, false);
        }
        function test_nothing_is_drawn_before_the_settings_are_read() {
            svc = host.make({ stripThickness: 18 }); host.tile(svc); wait(0); compare(svc.drawing, false);
            later(); wait(0); compare(svc.drawing, true); compare(svc.cfg.shared.stripThickness, 18);
        }
        function test_a_monitor_that_is_gone_for_a_moment_changes_nothing() {
            start({}); const keep = svc.keep, t = svc.tiles[0];
            svc.leave(t); wait(50); compare(svc.drawing, true); compare(svc.screens.length, 1);
            svc.join(t); wait(5200); compare(svc.drawing, true); compare(svc.keep, keep);
        }
        function test_one_gone_for_good_takes_them_along() {
            start({}); svc.leave(svc.tiles[0]); tryCompare(svc, "drawing", false, 7000);
        }
        function test_turned_off_by_the_user_they_go_at_once() {
            start({}); Desktop.Config.on = {}; compare(svc.drawing, false);
            Desktop.Config.on = { "TEST-1": true }; later(); compare(svc.drawing, true);
        }
        // an update loads as a second set from another folder
        function test_a_replaced_version_stops_at_once_and_saves_first() {
            start({}); svc.set("todo/width", 500);
            Ryoku.Shells.folder = "file:///elsewhere/"; compare(svc.drawing, false); compare(host.saved().todo.width, 500);
            wait(20); compare(svc.drawing, false);
        }
        function test_a_note_being_typed_is_in_its_draft_when_it_stops() {
            start({ layout: { right: { anchor: "end", items: ["notes"], separators: [8, 8] } } });
            tryVerify(() => { host.settle(); return svc.keep.notes.ready; });
            svc.keep.notes.edit(svc.keep.notes.current, "half a though");
            Ryoku.Shells.folder = "file:///elsewhere/";
            verify(Object.keys(Fake.files).some(f => f.includes("/drafts/") && Fake.files[f].includes("half a though")));
        }

        // ── the settings file ──
        function test_an_edit_shows_at_once_and_is_saved_with_the_rest() {
            start({ openDelay: 20, todo: { width: 360, sort: "name" } });
            svc.set("todo/width", 400); compare(svc.cfg.todo.width, 400); compare(host.saved().todo.width, 360);
            svc.commit(); compare(host.saved(), { openDelay: 20, todo: { width: 400, sort: "name" } }); compare(svc.pending, {});
        }
        function test_a_change_from_outside_shows() {
            start({}); host.write({ stripThickness: 18 }); compare(svc.cfg.shared.stripThickness, 18);
        }
        function test_a_damaged_file_keeps_the_last_good_settings_and_is_copied() {
            start({ stripThickness: 18 }); Fake.write(host.file, "{ nonsense"); compare(svc.cfg.shared.stripThickness, 18);
            tryVerify(() => { Fake.finishAll(); return svc.problem !== ""; }, 3000);
            compare(Fake.ran("cp").length, 1); compare(host.saved(), { stripThickness: 18 }); compare(svc.drawing, true);
        }

        // ── two monitors ──
        function two() {
            Quickshell.screens = [{ name: "TEST-1", width: 1920, height: 1080 }, { name: "TEST-2", width: 2560, height: 1440 }];
            Desktop.Config.on = { "TEST-1": true, "TEST-2": true };
            start({}); return host.tile(svc, "TEST-2");
        }
        function test_drawers_are_on_each_monitor_that_has_the_widget() {
            two(); compare(svc.screens.map(s => s.name), ["TEST-1", "TEST-2"]);
            Desktop.Config.on = { "TEST-2": true }; compare(svc.screens.map(s => s.name), ["TEST-2"]); compare(svc.drawing, true);
        }
        function test_a_drawer_open_on_an_unplugged_monitor_comes_to_the_other() {
            const second = two(), d = svc.drawer("todo"), other = svc.drawer("system");
            other.open("TEST-1", "pinned"); d.open("TEST-2", "key");
            svc.leave(second); Quickshell.screens = Quickshell.screens.slice(0, 1); wait(0);
            compare([other.mode, svc.drawing], ["pinned", true]); compare(svc.screens.map(s => s.name), ["TEST-1"]);
            d.toggle(); compare([d.mode, d.openScreen], ["key", "TEST-1"]);      // one press of its key shows it again
            d.toggle(); compare(d.mode, "");
        }

        function test_the_tile_shows_a_drawer_left_on_an_unplugged_monitor() {
            const second = two(), d = svc.drawer("todo"); host.write({ tile: { click: "todo" } });
            d.open("TEST-2", "key"); svc.leave(second); Quickshell.screens = Quickshell.screens.slice(0, 1); wait(0);
            svc.tileClicked("TEST-1"); compare([d.mode, d.openScreen], ["key", "TEST-1"]);
        }
        // ── on and off ──
        function test_a_drawer_goes_back_to_its_edge() {
            start({ layout: { left: { anchor: "end", items: ["todo", "notes"], separators: [8, 8, 8] } } });
            svc.turn("todo", false); compare(svc.drawer("todo").isOn, false); compare(host.saved().layout.last, { todo: "left" });
            svc.turn("todo", true); compare(svc.edgeOf("todo"), "left"); verify(!host.saved().layout.last);
        }
        function test_so_does_one_taken_off_in_the_arrange_view() {
            start({ layout: { top: { anchor: "end", items: ["todo"], separators: [8, 8] } } });
            svc.setLayout(Layout.send(svc.layout, "todo", "", svc.fit(1920, 1080))); svc.turn("todo", true); compare(svc.edgeOf("todo"), "top");
        }
        function test_with_its_edge_full_it_goes_to_another() {
            start({ layout: { right: { anchor: "end", items: ["todo", "notes"], separators: [8, 8, 8] } }, notes: { stripLength: 1000 } });
            svc.turn("todo", false); svc.turn("todo", true); compare(svc.edgeOf("todo"), "left");
        }

        // ── the style: Ryoku's own switch, Ryoku or Original ──
        function test_the_switch_reaches_the_drawers_and_their_colours() {
            start({}); compare(svc.cfg.shared.stripStyle, "ryoku"); compare(svc.drawer("todo").cfg.stripStyle, "ryoku"); tryCompare(Own.Theme, "follows", true);
            const ryokus = String(Own.Theme.accent);
            Desktop.Config.style = "edge-drawers"; compare(svc.drawer("todo").cfg.stripStyle, "cyber"); tryCompare(Own.Theme, "follows", false); verify(String(Own.Theme.accent) !== ryokus);
            Desktop.Config.style = "ryoku"; tryCompare(Own.Theme, "follows", true); compare(String(Own.Theme.accent), ryokus);
        }

        // ── showing a drawer that was turned on ──
        function test_a_drawer_turned_on_slides_out_for_a_moment() {
            start({}); const d = svc.drawer("calendar"); svc.turn("calendar", true);
            tryCompare(d, "peek", "TEST-1"); compare(d.isOpen, false); tryCompare(d, "peek", "", 3000);
        }
        function test_nothing_slides_out_over_the_arrange_view() {
            start({}); svc.peek("todo"); svc.arrange(); wait(300); compare(svc.drawer("todo").peek, "");
        }

        // ── a drawer that is off ──
        function test_a_key_for_a_drawer_that_is_off_does_nothing_data() {
            return [{ tag: "open", ask: d => d.open("TEST-1", "key") }, { tag: "toggle", ask: d => d.toggle() }, { tag: "settings", ask: d => d.openSettings() }];
        }
        function test_a_key_for_a_drawer_that_is_off_does_nothing(row) {
            start({}); const todo = svc.drawer("todo"), notes = svc.drawer("notes");
            todo.open("TEST-1", "key"); row.ask(notes);
            compare([notes.mode, notes.page, todo.mode], ["", "main", "key"]);
        }
        function test_one_turned_off_while_open_does_not_come_back_open() {
            start({}); const d = svc.drawer("todo"); d.open("TEST-1", "pinned");
            svc.turn("todo", false); wait(0); compare(d.isOpen, false); svc.turn("todo", true); compare(d.isOpen, false);
        }
        function test_one_moved_to_another_edge_stays_open() {
            start({}); const d = svc.drawer("todo"); d.open("TEST-1", "pinned");
            svc.setLayout(Layout.send(svc.layout, "todo", "left", svc.fit(1920, 1080))); compare([d.edge, d.mode], ["left", "pinned"]);
        }
        function test_lists_are_read_only_while_their_drawer_is_on() {
            const at = host.kept;
            Fake.files[at + "/todos.json"] = '[{"id":"1","text":"a"}]'; Fake.files[at + "/events.json"] = '[{"id":"2","date":"2026-12-23","text":"b"}]';
            start({ layout: { right: { anchor: "end", items: ["system"], separators: [8, 8] } } });
            compare([svc.keep.tasks.items.length, svc.keep.events.items.length], [0, 0]); compare(svc.keep.tasks.add("lost"), false);
            svc.turn("todo", true); svc.turn("calendar", true); wait(0); host.settle();
            compare([svc.keep.tasks.items.length, svc.keep.events.items.length], [1, 1]); verify(svc.keep.tasks.add("kept"));
            svc.turn("todo", false); Fake.write(at + "/todos.json", "[]"); compare(svc.keep.tasks.add("lost"), false); compare(Fake.files[at + "/todos.json"], "[]");
            svc.turn("todo", true); wait(0); host.settle(); compare(svc.keep.tasks.items.length, 0);
        }

        // ── a drawer that is broken ──
        function test_a_broken_drawer_is_told_of_and_the_others_stay() {
            start({}); svc.drawer("todo").failed = true;
            compare([svc.drawer("todo").failed, svc.drawer("system").failed, svc.drawing], [true, false, true]);
            const told = Fake.ran("notify-send"); compare(told.length, 1); verify(told[0].join(" ").includes("Todo drawer could not be loaded"));
        }

        // ── a click on the tile ──
        function test_a_click_on_the_tile_does_what_was_chosen() {
            start({}); const click = (what, more) => { host.write({ tile: Object.assign({ click: what }, more) }); svc.tileClicked("TEST-1"); };
            click("todo"); compare(svc.drawer("todo").mode, "key"); svc.tileClicked("TEST-1"); compare(svc.drawer("todo").isOpen, false);
            click("notes"); compare(svc.drawer("notes").isOpen, false);       // it is off
            click("command", { command: "echo 'a b'" }); compare(Fake.ran("sh"), [["sh", "-c", "echo 'a b'"]]);
            click("command", {}); click("none"); compare(Fake.ran("sh").length, 1);
            click("settings"); compare(Ryoku.ShellState.asked.length, 1);
            click("arrange"); compare(svc.arrangeScreen, "TEST-1");
        }

        // ── the settings pane ──
        // a drawer opened by a key holds the keyboard, which the pane needs
        function test_opening_the_pane_closes_the_drawer() {
            start({}); const d = svc.drawer("todo"); d.open("TEST-1", "key"); d.openPane();
            compare(d.mode, ""); compare(Ryoku.ShellState.asked, [["TEST-1", "edgeDrawers"]]);
        }

        // ── arranging ──
        // the tray's strip gets longer and shorter with its icons
        function test_a_drawer_moved_to_the_end_stays_there() {
            start({ layout: { right: { anchor: "end", items: ["system", "todo"], separators: [13, 72, 183] } }, system: { stripLength: 360 }, todo: { stripLength: 296 } });
            svc.setLayout(Layout.move(svc.layout, "system", -1000, svc.fit(1920, 1076)));
            const at = id => Math.round(svc.segmentsOn("right", 1076)[id].pos);
            compare([at("system"), at("todo")], [0, 1076 - 183 - 296]);
            svc.drawer("todo").stripLeast = 461; compare(at("system"), 0); verify(at("todo") >= 360 && at("todo") + 461 <= 1076);
            svc.drawer("todo").stripLeast = 40; compare([at("system"), at("todo")], [0, 1076 - 183 - 296]);
        }
        // how large the drawers are plays no part
        function test_a_drawers_size_moves_no_strip() {
            start({}); const before = JSON.stringify(svc.segmentsOn("right", 1000));
            svc.set("todo/height", 900); svc.set("todo/width", 700); compare(JSON.stringify(svc.segmentsOn("right", 1000)), before);
        }

        // ── open drawers that overlap ──
        function put(id, y, how, screen) { const d = svc.drawer(id); d.open(screen || "TEST-1", how); d.place = { x: 0, y: y, w: 100, h: 100 }; wait(0); return d; }
        function test_the_newest_lies_over_a_pinned_one() {
            start({}); const a = put("todo", 0, "pinned"), b = put("system", 50, "hover");
            compare([a.covered, a.covers, b.covered, b.covers], [true, false, false, true]); compare(a.mode, "pinned");
            b.close(); compare(a.covered, false);
        }
        function test_one_only_peeked_at_closes_when_covered() {
            start({}); const a = put("todo", 0, "hover"), b = put("system", 50, "hover");
            tryCompare(a, "mode", ""); compare(b.mode, "hover"); compare(b.covers, false);
        }
        function test_one_in_use_stays_under_a_peek() {
            start({}); const a = put("todo", 0, "used"); put("system", 50, "hover"); wait(20);
            compare(a.mode, "used"); compare(a.covered, true);
        }
        function test_side_by_side_or_on_another_screen_they_do_not_cover() {
            start({}); const a = put("todo", 0, "pinned"); put("system", 100, "pinned"); put("notes", 0, "pinned", "TEST-2");
            compare(svc.drawers.filter(d => d.covered || d.covers).length, 0);
        }
        function test_a_click_elsewhere_closes_all_in_use() {
            start({ layout: { right: { anchor: "end", items: ["system", "todo", "notes"], separators: [8, 8, 8, 8] } } }); const a = put("todo", 0, "used"), b = put("system", 200, "key"), c = put("notes", 400, "pinned");
            svc.closeInUse("todo"); compare([a.mode, b.mode, c.mode], ["used", "", "pinned"]);
            svc.closeInUse(""); compare([a.mode, c.mode], ["", "pinned"]);
        }
        function test_clicked_it_comes_back_to_the_front() {
            start({}); const a = put("todo", 0, "pinned"), b = put("system", 50, "pinned");
            a.toFront(); compare([a.covered, b.covered], [false, true]);
        }

        // ── the frame's rim ──
        function test_rim_follows_the_frame_and_the_bars() {
            Hyprland.reserved = [2, 2, 2, 2];
            Ryoku.Config.normalizedFrameBars = { rails: {} };
            start({});
            compare(svc.rimOn({}, "right"), 2);
            Ryoku.Config.normalizedFrameBars = { rails: { right: { enabled: true, center: ["clock"] } } };
            compare(svc.rimOn({}, "right"), 0);
        }
        // a bar or the frame can change size without any window coming or going
        function test_reserved_space_is_asked_for_again_data() {
            return [
                { tag: "a window opens", act: () => Hyprland.rawEvent({ name: "openlayer", data: "x" }) },
                { tag: "a bar is moved or resized", act: () => Ryoku.Config.normalizedFrameBars = { rails: {} } },
                { tag: "a drawer's edge got longer or shorter", act: () => svc.askReserved() },
            ];
        }
        function test_reserved_space_is_asked_for_again(data) {
            start({}); wait(700);
            const before = Hyprland.refreshes;
            data.act();
            tryVerify(() => Hyprland.refreshes > before, 1500);
        }
        function test_frame_opening_is_noticed() {
            start({});
            const before = svc.frameOpened;
            Hyprland.rawEvent({ name: "openlayer", data: "some-window" });
            compare(svc.frameOpened, before);
            Hyprland.rawEvent({ name: "openlayer", data: "ryoku-frame" });
            compare(svc.frameOpened, before + 1);
        }
    }
}
