import QtQuick
import Quickshell
import shell.services as Ryoku
import shell.modules.desktop.Singletons as Desktop

// An update while a note is being typed, driven by tests/run-update. Ryoku's part:
// it loads the tile from the folder of the version in use.
ShellRoot {
    id: r
    readonly property string home: "file://" + Quickshell.env("DIR") + "/"
    function out(k, v) { console.log("OUT " + k + "=" + JSON.stringify(v)); }
    function use(version) { Ryoku.Shells.folder = r.home + version + "/"; }
    Component.onCompleted: { Desktop.Config.on = { [Quickshell.screens[0].name]: true }; r.use("v1"); }
    Loader {
        id: tile
        source: Ryoku.Shells.contributions("desktopWidgets")[0].widgetUrl
        Binding { target: tile.item; property: "screen"; value: Quickshell.screens[0]; when: tile.item !== null }
    }
    property var old
    property int waited: 0
    // waits for `ready`, then goes on to the next step
    property var steps: [
        { ready: () => tile.item && tile.item.set.drawing && tile.item.set.keep.notes.ready, go: () => {
            r.old = tile.item.set;
            for (const id of ["notes", "todo"]) r.old.drawer(id).open(Quickshell.screens[0].name, "pinned");
        } },
        { ready: () => r.old.drawer("notes").place && r.old.drawer("todo").place, go: () => {
            const n = r.old.keep.notes; n.edit(n.current, "half a though");
            r.old.set("todo/width", 500);
            r.use("v2");
            r.out("oldStopped", !r.old.drawing);
        } },
        { ready: () => tile.item && tile.item.set !== r.old && tile.item.set.drawing && tile.item.set.keep.notes.ready, go: () => {
            const s = tile.item.set;
            r.out("note", s.keep.notes.note.text); r.out("width", s.cfg.todo.width); r.out("oldAfter", r.old.drawing);
            console.log("READY");
        } }
    ]
    Timer {
        interval: 50; repeat: true; running: r.steps.length > 0
        onTriggered: if (r.steps[0].ready()) r.steps.shift().go(), r.steps = r.steps.slice(); else if (++r.waited > 200) { const t = tile.item && tile.item.set; r.out("stuck", [r.steps.length, Quickshell.screens.map(s => s.name), t && [t.tiles.length, t.current, t.wanted, t.known, t.asked, t.drawing, t.folder]]); Qt.quit(); }
    }
}
