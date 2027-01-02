import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import shell.modules.desktop.Singletons as Desktop
import "../qml/drawers"
import "../qml/drawers/kept.js" as Kept

// What Ryoku does with the widget: a tile on a monitor, and a settings file.
Item {
    id: host
    readonly property string file: "/home/test/.config/ryoku/subshells/edge-drawers/settings.json"
    readonly property string kept: "/home/test/.local/state/ryoku/subshells/edge-drawers"
    Component { id: setType; Main {} }
    Component { id: tileType; QtObject { property string monitor: "TEST-1" } }
    function reset() {
        Fake.reset();
        Kept.state.unfolded = {};
        Quickshell.screens = [{ name: "TEST-1", width: 1920, height: 1080 }];
        Desktop.Config.on = { "TEST-1": true };
        Desktop.Config.style = "ryoku";
        Ryoku.Shells.folder = Ryoku.Shells.here;
        Ryoku.ShellState.asked = [];
    }
    function tile(set, monitor) { const t = tileType.createObject(host, { monitor: monitor || "TEST-1" }); set.join(t); return t; }
    // lets what was started finish: folders made, files read
    function settle() { for (let i = 0; i < 6; i++) Fake.finishAll(); }
    function make(settings, parent) {
        if (settings) Fake.files[host.file] = JSON.stringify(settings);
        return setType.createObject(parent || host);
    }
    function start(settings, parent) { const s = host.make(settings, parent); host.tile(s); host.settle(); s.start(); host.settle(); return s; }
    function write(settings) { Fake.write(host.file, JSON.stringify(settings)); }
    function saved() { return JSON.parse(Fake.files[host.file] || "null"); }
}
