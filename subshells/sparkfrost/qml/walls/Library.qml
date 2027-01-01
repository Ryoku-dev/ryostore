import QtQuick
import Quickshell
import Quickshell.Io

// The wallpapers Ryogami (Ryoku's wallpaper app) keeps, asked over its own
// local socket, the one its picker uses. Ryogami owns every wallpaper and its
// transitions; this only lists them and says which one to put up. Nothing
// here goes to the network.
Item {
    id: root

    property bool wanted: false
    // [{ key, name, type: static|video|we, path, thumb, favourite, hue, … }]
    property var all: []
    // Per screen: { "DP-1": { path, mute, … } }
    property var outputs: ({})
    property bool loaded: false
    property bool failed: false
    property bool closes: true
    property bool here: false
    readonly property bool muted: Object.values(root.outputs).length > 0 && Object.values(root.outputs).every(o => o.mute)

    // Asked to put one up, and not told yet how it went.
    property int applying: 0
    Timer {
        id: slow
        interval: 60000
        onTriggered: if (root.applying > 0)
            root.giveUp()
    }
    // No answer will come: who asked is told so.
    function giveUp() {
        const waits = Object.values(root.asked);
        root.asked = {};
        root.queue = [];
        for (const cb of waits)
            if (cb)
                cb(null, "");
    }

    property int serial: 0
    property var asked: ({})
    property var queue: []
    function ask(method, params, cb) {
        const id = ++root.serial;
        root.asked[id] = cb ?? null;
        if (!line.connected)
            nobody.restart();
        root.queue.push(JSON.stringify({
            id: id,
            method: method,
            params: params ?? {}
        }) + "\n");
        if (line.connected)
            root.send();
        else
            line.connected = true;
    }
    function send() {
        for (const q of root.queue.splice(0))
            line.write(q);
        line.flush();
    }

    onWantedChanged: if (root.wanted)
        root.refresh()
    function refresh() {
        late.restart();
        root.ask("wall.list", {}, r => {
            late.stop();
            root.failed = !r && root.all.length === 0;
            Baker.all();
            if (r)
                root.all = (r.wallpapers ?? []).filter(e => typeof e?.key === "string");
            root.loaded = true;
        });
        root.screens();
        // Two choices of Ryogami's own settings, kept to here as well.
        root.ask("settings.get", {}, r => {
            if (!r)
                return;
            root.closes = r?.values?.["general.closeOnSelection"] !== false;
            root.here = r?.values?.["general.applyOnPickerMonitor"] === true;
        });
    }
    function screens() {
        root.ask("wall.outputs", {}, r => {
            if (r)
                root.outputs = r.outputs ?? {};
        });
    }
    // cb(ok, why)
    function put(e, screen, cb) {
        const p = {
            type: e.type,
            path: e.path,
            outputs: screen ? [screen] : []
        };
        if (e.type === "we")
            p.weId = e.we_id;
        root.applying++;
        slow.restart();
        root.ask("wall.apply", p, (r, why) => {
            root.applying--;
            cb(!!r, why);
            root.screens();
        });
    }
    // Only a still can be tried on the desktop; so Ryogami has it.
    function preview(e, screen) {
        root.ask("wall.preview", {
            key: e.key,
            outputs: screen ? [screen] : []
        });
    }
    function unpreview() {
        root.ask("wall.preview.clear");
    }
    function love(e) {
        const on = !e.favourite;
        root.ask("wall.set_favourite", {
            key: e.key,
            favourite: on
        }, r => {
            if (r)
                root.all = root.all.map(x => x.key === e.key ? Object.assign({}, x, {
                    favourite: on ? 1 : 0
                }) : x);
        });
    }
    function mute(on) {
        root.ask("wall.set_audio", {
            mute: on
        }, () => root.screens());
    }

    Socket {
        id: line
        path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ryogami.sock"
        connected: false
        onConnectedChanged: {
            if (line.connected)
                root.send();
            else
                root.giveUp();
        }
        parser: SplitParser {
            onRead: text => {
                let m = null;
                try {
                    m = JSON.parse(text);
                } catch (e) {
                    return;
                }
                const cb = root.asked[m.id];
                delete root.asked[m.id];
                if (cb)
                    cb(m.error ? null : m.result ?? {}, m.error?.message ?? "");
            }
        }
    }
    // No line after a while: who asked is told so, and nothing is kept to be
    // done behind their back once Ryogami is up.
    Timer {
        id: nobody
        interval: 3500
        onTriggered: {
            if (!line.connected)
                root.giveUp();
        }
    }
    // Nobody answers: Ryogami is off, or not here.
    Timer {
        id: late
        interval: 4000
        onTriggered: {
            root.failed = root.all.length === 0;
            root.loaded = true;
        }
    }
    // The line stays a little longer than the page: an answer may still come.
    Timer {
        interval: 9000
        running: !root.wanted && line.connected && root.applying === 0
        onTriggered: {
            line.connected = false;
        }
    }
}
