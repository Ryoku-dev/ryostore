pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The roster, who is ready on this computer, and the fetching of new ones.
Singleton {
    id: root
    property var roster: []
    property var ready: []
    property var stale: []                    // ready, but made from the moves of an older version
    // the one on stage gets the new moves by themselves; the old ones play until those are made
    readonly property bool old: root.known && Prefs.loaded && root.busy === "" && root.stale.includes(Prefs.agent)
    onOldChanged: if (root.old) root.fetch(Prefs.agent)
    property string home: ""
    property bool known: false                // the ready list has been read once
    property string busy: ""                  // the agent being fetched
    property real progress: 0
    property string step: ""
    property string trouble: ""
    readonly property string tool: decodeURIComponent(Qt.resolvedUrl("../../bin/eridu-agent").toString().replace("file://", ""))

    readonly property var none: ({ id: "", name: "Nobody", full: "Nobody yet", faction: "Pick an agent", element: "physical", role: "", accent: "#5A5A5A", line: "" })
    readonly property var current: root.byId(Prefs.agent) || root.none
    readonly property bool has: root.isReady(Prefs.agent)
    readonly property color accent: root.current.accent

    function byId(id) { return root.roster.find(a => a.id === id) || null }
    function isReady(id) { return root.ready.includes(id) }
    // agents open one at a time, once their own moves are done
    function isOpen(id) { return root.byId(id)?.open === true }
    function dirOf(id) { return root.home && root.isReady(id) ? "file://" + root.home + "/" + id : "" }
    function pick(id) {
        if (root.isReady(id)) Prefs.set("agent", id);
        else root.fetch(id);
    }
    function fetch(id) {
        if (root.busy || !root.isOpen(id)) return;
        root.trouble = "";
        root.progress = 0;
        root.step = "fetching";
        root.busy = id;
        work.command = [root.tool, "install", id];
        work.running = true;
    }
    function forget(id) {
        Quickshell.execDetached([root.tool, "remove", id]);
        root.ready = root.ready.filter(r => r !== id);
    }

    FileView {
        path: Qt.resolvedUrl("../../data/agents.json")
        onLoaded: { const all = JSON.parse(text()).agents; root.roster = [...all.filter(a => a.open), ...all.filter(a => !a.open)] }     // who can be picked stands first
    }
    Process {
        id: list
        running: true
        command: [root.tool, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    root.home = d.dir;
                    root.stale = d.stale ?? [];
                    root.ready = d.ready;
                } catch (e) { root.trouble = "The agent tool did not answer." }
                root.known = true;
            }
        }
    }
    Process {
        id: work
        stdout: SplitParser {
            onRead: line => {
                let d;
                try { d = JSON.parse(line) } catch (e) { return }
                if (d.step === "failed") { root.trouble = d.error; return }
                root.step = d.step;
                root.progress = d.progress ?? root.progress;
            }
        }
        onExited: code => {
            const id = root.busy;
            const again = root.stale.includes(id);
            root.stale = root.stale.filter(s => s !== id);      // also when it failed: tried once, then at the next start
            root.busy = "";
            if (code === 0) {
                root.ready = root.ready.filter(r => r !== id);  // out and in, so the stage reads the folder again
                root.ready = root.ready.concat([id]);
                if (!again) Prefs.set("agent", id);
            } else if (!root.trouble) root.trouble = "The agent could not be prepared.";
        }
    }
}
