import QtQuick
import QtTest
import "../qml/drawers"
import "../qml/drawers/leader.js" as Leader

// When a drawer's edits are saved: when it closes or its settings are left, never
// while it is being built.
Item {
    id: top
    property int commits: 0
    QtObject {
        id: fakeSvc
        property var cfg: ({ todo: { openDelay: 120, stripText: "" } })
        property var layout: ({ right: { anchor: "end", items: ["todo"], separators: [24, 24] } })
        function edgeOf() { return "right"; }
        function commit() { top.commits++; }
        function closeKeyed() {}
        function focusedScreenName() { return ""; }
        readonly property var drawers: []
        function set() {}
    }
    Component {
        id: host
        Item {
            property alias ctl: c
            DrawerCtl { id: c; svc: fakeSvc; drawerId: "todo"; name: "TODO"; file: "Blank.qml"; given: () => ({}) }
        }
    }

    TestCase {
        name: "DrawerCtl"
        function init() { top.commits = 0; Leader.state.drawers = {}; }

        function test_building_saves_nothing_data() {
            return [
                { tag: "fresh", mode: "", page: "main" },
                { tag: "rebuilt while open on its own page", mode: "pinned", page: "main" },
                { tag: "rebuilt while open on settings", mode: "key", page: "settings" },
            ];
        }
        function test_building_saves_nothing(data) {
            Leader.drawer("todo").mode = data.mode;
            Leader.drawer("todo").page = data.page;
            const o = host.createObject(top);
            compare(top.commits, 0, "a new instance must not save before it has its settings");
            o.destroy();
        }

        function test_leaving_settings_saves() {
            const o = host.createObject(top); top.commits = 0;
            o.ctl.page = "settings"; compare(top.commits, 0);
            o.ctl.page = "main"; compare(top.commits, 1);
            o.destroy();
        }
        function test_closing_saves() {
            const o = host.createObject(top);
            o.ctl.open("", "pinned"); top.commits = 0;
            o.ctl.close(); compare(top.commits, 1);
            o.destroy();
        }
    
        // rebuilt while its settings page was open: leaving it still saves
        function test_rebuilt_on_settings_saves_when_leaving() {
            Leader.drawer("todo").mode = "key";
            Leader.drawer("todo").page = "settings";
            const o = host.createObject(top);
            o.ctl.page = "main"; compare(top.commits, 1);
            o.ctl.close(); compare(top.commits, 2);
            o.destroy();
        }
    }
}
