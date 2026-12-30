pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "HikariLink.js" as Link

// Hikari, Ryoku's game launcher, over the socket its daemon (hikarid) opens
// for this user alone. While it runs, its games join the launcher and the
// dock, it starts and stops them, and it says which one plays. Nothing is
// asked again and again: it tells what changes. Where there is no Hikari,
// one look for the socket when the launcher or the dock opens is all this does.
Singleton {
    id: root

    readonly property bool wanted: Settings.o.hikari && Settings.o.launcherGames && !ShellState.retired
    readonly property bool on: root.wanted && line.connected && root.greeted
    property bool greeted: false
    property var games: []
    // key → { state: "launching" | "playing", pid }
    property var running: ({})
    readonly property var playing: root.on ? Object.keys(root.running) : []
    // One sentence when a game would not start.
    signal failed(string name, string why)

    // Look for it again; costs nothing while it is connected.
    function look() {
        if (root.wanted && !line.connected && !probe.running)
            probe.running = true;
    }
    onWantedChanged: {
        if (root.wanted)
            root.look();
        else
            line.connected = false;
    }
    Component.onCompleted: root.look()

    function stateOf(key) {
        return root.on ? (root.running[key]?.state ?? "") : "";
    }
    // done(false) when Hikari cannot: the caller starts it the other way.
    function launch(game, done) {
        root.running = Link.step(root.running, {
            store: game.hikari.store,
            id: game.hikari.id,
            state: "launching"
        });
        root.ask("game.launch", game.hikari, (ok, why) => {
            if (!ok) {
                root.running = Link.step(root.running, {
                    store: game.hikari.store,
                    id: game.hikari.id
                });
                if (!game.was)
                    root.failed(game.name, why);
            }
            done?.(ok !== null);
        });
    }
    function stop(game) {
        root.ask("game.stop", game.hikari, null);
    }

    // ── The line
    property int count: 0
    property var asked: ({})
    function ask(method, params, done) {
        if (!line.connected) {
            done?.(null, "");
            return;
        }
        const id = ++root.count;
        if (done)
            root.asked[id] = done;
        line.write(JSON.stringify({
            jsonrpc: "2.0",
            id: id,
            method: method,
            params: params ?? {}
        }) + "\n");
        line.flush();
    }
    function readLibrary() {
        root.ask("library.list", {
            installed_only: true
        }, r => {
            if (!r)
                return;
            const now = Link.readGames(r);
            if (JSON.stringify(now) !== JSON.stringify(root.games))
                root.games = now;
        });
    }
    function hear(text) {
        let m = null;
        try {
            m = JSON.parse(text);
        } catch (e) {
            return;
        }
        if (m?.method === "game.state") {
            root.running = Link.step(root.running, m.params);
            if (m.params?.state === "crashed" && m.params.error)
                root.failed(root.games.find(g => g.key === Link.keyOf(m.params.store, m.params.id))?.name ?? "", String(m.params.error));
            // When it was last played changes with it.
            if (m.params?.state !== "launching")
                again.restart();
            return;
        }
        if (m?.method === "library.changed") {
            again.restart();
            return;
        }
        const done = root.asked[m?.id];
        delete root.asked[m?.id];
        done?.(m.error ? null : (m.result ?? {}), String(m.error?.message ?? ""));
    }
    // A refresh tells of many changes at once.
    Timer {
        id: again
        interval: 700
        onTriggered: root.readLibrary()
    }

    Socket {
        id: line
        path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/hikari.sock"
        connected: false
        onConnectedChanged: {
            if (line.connected) {
                back.stop();
                root.ask("events.subscribe", {
                    topics: ["game.state", "library.changed"]
                }, r => root.greeted = r !== null);
                root.ask("game.running", {}, r => root.running = Link.readRunning(r));
                root.readLibrary();
                return;
            }
            root.greeted = false;
            const waiting = Object.values(root.asked);
            root.asked = {};
            for (const done of waiting)
                done(null, "");
            root.running = {};
            // Its daemon hangs up on a quiet line after an hour, and goes
            // away for a moment when it is updated.
            if (root.wanted) {
                back.interval = 3000;
                back.restart();
            }
        }
        parser: SplitParser {
            onRead: text => root.hear(text)
        }
    }
    Timer {
        id: back
        // Five looks, each after twice the wait; then only when asked.
        interval: 3000
        onTriggered: {
            root.look();
            back.interval *= 2;
            if (back.interval < 100000)
                back.restart();
        }
    }
    Process {
        id: probe
        command: ["test", "-S", line.path]
        onExited: code => {
            if (code === 0 && root.wanted)
                line.connected = true;
            else if (code !== 0)
                root.games = [];
        }
    }
}
