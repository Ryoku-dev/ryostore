import QtQuick
import QtTest
import "../qml/drawers"

// When a drawer's edits are saved: when it closes or its settings are left, never
// while it is being built.
Item {
    id: top
    property int commits: 0
    QtObject {
        id: fakeSvc
        property int turns: 0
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
        function init() { top.commits = 0; }


        function test_making_one_saves_nothing() { const o = host.createObject(top); compare(top.commits, 0); o.destroy(); }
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
    
    }
}
