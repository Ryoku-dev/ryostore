pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons

// What the parts share while they run together.
QtObject {
    id: root
    property string popout: ""                // the bar's open slip
    property string popoutOn: ""
    property var leaf: null                   // the full-screen sheet that is open; a second one puts it away
    property bool settled: false              // the desktop has been up for a while: a new screen now is one that was plugged in
    readonly property Timer settling: Timer { interval: 8000; running: true; onTriggered: root.settled = true }
    property bool control: false              // the control sheet lies over the corner where notes arrive
    property var stages: ({})                 // output -> width the poster keeps free
    property var bars: ({})                   // output -> Stoa's own bar is there
    function stageWidth(name) { return root.stages[name] || 0 }
    function setStage(name, w) { const n = Object.assign({}, root.stages); n[name] = w; root.stages = n }
    function barOn(name) { return !!root.bars[name] }
    function setBar(name, on) { const n = Object.assign({}, root.bars); n[name] = on; root.bars = n }
    function screenFor(mon) {
        const want = mon || Wm.focusedOutput;
        return Quickshell.screens.find(s => s.name === want) || Quickshell.screens[0] || null;
    }
    function spacesOn(name) {
        const all = Wm.workspaces.filter(w => !w.special);
        const mine = all.filter(w => w.output === name);
        return (mine.length ? mine : all).slice().sort((a, b) => (a.index ?? 0) - (b.index ?? 0));
    }
    function posterOn(name) { return Posters.of(root.spacesOn(name).find(w => w.active) ?? null) }
}
