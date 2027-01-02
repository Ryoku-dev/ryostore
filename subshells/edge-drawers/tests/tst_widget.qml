import QtQuick
import QtTest
import Quickshell.Io
import shell.modules.desktop.Singletons as Desktop
import "../qml/set"
import "../qml/components/desktopWidgets/edge-drawers"

// The tile and its settings pane, as Ryoku makes and drives them.
Item {
    id: top
    width: 400; height: 600
    Host { id: host }
    Component { id: tile; Widget {} }
    Component { id: pane; EdgeDrawersOptions {} }
    TestCase {
        name: "Widget"
        when: windowShown
        property var svc
        function init() { host.reset(); }
        function cleanup() { if (svc) svc.destroy(); svc = null; wait(0); }
        function test_the_tile_brings_the_drawers_and_shows_nothing() {
            const t = createTemporaryObject(tile, top); t.screen = { name: "TEST-1" };      // Ryoku sets it after
            compare(t.slotHidden, true); compare(DrawerSet.wanted, ["TEST-1"]);
            host.settle(); tryCompare(DrawerSet, "drawing", true); t.destroy(); wait(0);
            compare(DrawerSet.wanted, []);
            Desktop.Config.on = {};
        }
        function open(settings) { svc = host.start(settings); const p = createTemporaryObject(pane, top, { set: svc }); wait(20); return p; }
        function test_its_switches_and_the_layout_agree() {
            const p = open({}), todo = findChild(p, "on-todo"), cal = findChild(p, "on-calendar");
            compare([todo.checked, cal.checked], [true, false]);
            cal.toggle(); cal.toggled(); compare(svc.drawer("calendar").isOn, true); verify(host.saved().layout);
            svc.turn("calendar", false); compare(cal.checked, false);       // as the Arrange view does
            todo.toggle(); todo.toggled(); compare(svc.drawer("todo").isOn, false);
        }
        // the Store takes no picker of a widget's own
        function test_the_style_is_left_to_ryoku_and_it_says_where() {
            const p = open({}); verify(!findChild(p, "set-stripStyle")); verify(findChild(p, "about-style").text.includes("Look"));
        }
        function test_the_strips_can_be_only_an_outline() {
            const p = open({}), s = findChild(p, "set-stripFill"); compare(s.checked, true);
            s.toggle(); s.toggled(); compare(host.saved().stripFill, false); compare(svc.drawer("todo").cfg.stripFill, false);
        }
        function test_a_fill_has_a_colour_to_choose() {
            const p = open({}), calm = findChild(p, "set-stripColor-ground"); verify(calm.visible);
            calm.clicked(); compare(host.saved().stripColor, "ground"); compare(svc.drawer("todo").cfg.stripColor, "ground");
            const s = findChild(p, "set-stripFill"); s.toggle(); s.toggled(); verify(!calm.visible);      // no fill, no colour
        }
        // hidden until asked for; then a picture or an icon, in a shape
        function test_the_tile_can_be_shown_with_a_picture_in_a_shape() {
            const p = open({}), t = createTemporaryObject(tile, top, { set: svc });
            compare(t.slotHidden, true); compare(findChild(t, "face").item, null);
            const on = findChild(p, "tile-shown"); on.toggle(); on.toggled(); wait(0);
            compare(t.slotHidden, false); const face = findChild(t, "face").item; verify(face); compare(face.shape, "Card");
            findChild(p, "tile-pick").clicked(); verify(p.browser); const files = findChild(p.browser.contentItem, "picker"); compare(files.opened, 1);
            files.picked("file:///home/test/my%20cat.png"); compare(p.browser, null);
            compare(host.saved().tile, { shown: true, image: "/home/test/my cat.png" }); compare(face.image, "/home/test/my cat.png");
            t.sizeCfg = "Cookie4Sided"; compare(face.shape, "Cookie4Sided"); tryCompare(face, "broken", true);      // as Ryoku hands a preset over
            t.radiusCfg = 30; compare(face.corner, 30);
            findChild(p, "tile-clear").clicked(); compare(face.broken, false);
        }
        // the shape was a setting of ours up to 1.1.0
        function test_a_shape_chosen_before_is_kept_until_a_preset_is_chosen() {
            Desktop.Config.size = { "B": "Circle" };
            svc = host.start({ tile: { shown: true, shape: "SemiCircle" } });
            for (const m of ["A", "B"]) { const t = createTemporaryObject(tile, top, { set: svc }); t.prefix = "edgeDrawers"; t.screen = { name: m }; }
            compare(Desktop.Config.size, { A: "SemiCircle", B: "Circle" });
            compare(host.saved().tile.shape, "SemiCircle");      // an older version finds it where it was
            Desktop.Config.size = {};
        }
        function test_the_pane_has_every_setting_the_drawers_share() {
            const p = open({});
            for (const k in svc.defaults.shared) verify(findChild(p, "set-" + k), k);
            const s = findChild(p, "set-stripThickness"); s.value = 14; s.moved(); compare(host.saved().stripThickness, 14);
        }
        function test_reset_is_for_the_tab_it_is_on() {
            const p = open({ stripThickness: 14, openDelay: 20 }), b = findChild(p, "reset-Strips");
            verify(b.enabled); b.clicked(); compare([svc.cfg.shared.stripThickness, svc.cfg.shared.openDelay], [6, 20]); verify(!b.enabled);
        }
        function test_what_a_click_on_the_tile_does_is_chosen_there() {
            const p = open({ tile: { shown: true } }), t = createTemporaryObject(tile, top, { set: svc }), field = findChild(p, "tile-command");
            compare(findChild(p, "click-settings").kind, "gold"); compare(field.visible, false);
            findChild(p, "click-command").clicked(); compare(findChild(p, "click-command").kind, "gold"); compare(field.visible, true);
            field.text = " kitty btop "; field.editingFinished(); compare(host.saved().tile.command, "kitty btop");
            t.tapped(5, 5); compare(Fake.ran("sh"), [["sh", "-c", "kitty btop"]]);
        }
        function test_changing_a_setting_opens_no_drawer() {
            const p = open({ layout: { left: { anchor: "end", items: ["todo"], separators: [8, 8] } } });
            const s = findChild(p, "set-stripThickness"); s.value = 14; s.moved();
            const f = findChild(p, "set-stripFill"); f.toggle(); f.toggled(); wait(400);
            compare(svc.drawers.filter(d => d.peek !== "" || d.isOpen).length, 0);
        }
        function test_it_says_that_the_plugin_is_on_and_can_switch_over() {
            Fake.files[host.plugins] = JSON.stringify({ "edge-drawers": { enabled: true } });
            const p = open({}); verify(findChild(p, "waiting").visible); findChild(p, "switch-over").clicked();
            compare(Fake.ran("ryoku-plugins-place"), [["ryoku-plugins-place", "edge-drawers", "enabled", "false"]]);
            Fake.write(host.plugins, "{}"); tryCompare(findChild(p, "waiting"), "visible", false, 3000);
        }
        function test_arrange_opens_from_there() {
            const p = open({}); findChild(p, "arrange").clicked(); compare(svc.arrangeScreen, "TEST-1");
        }
        // Ryoku makes a tab of each: read from the pane's own children
        function test_its_headings_are_tabs() {
            const p = open({}), tabs = [];
            for (const c of p.children) if (c.ryoSection === true && c.label) tabs.push(c.label);
            compare(tabs, ["Drawers", "Strips", "Opening", "Tile"]);
        }
    }
}
