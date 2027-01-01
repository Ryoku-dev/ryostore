pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "GameFinds.js" as Finds

// What the dock (dock/) shows and how. Inside Ryoku its place, size, hiding
// and pins are Ryoku's own dock settings, so its pages and ours say the same;
// on its own they are SparkFrost's.
Singleton {
    id: root

    readonly property string design: "sparkfrost-dock"
    readonly property bool ryoku: Host.inRyoku && Host.ryoku.docks
    // Dock settings kept in Ryoku can be read there only.
    function get(key, own) {
        return root.ryoku ? Host.ryoku.dockGet(key, own) : own;
    }
    function set(key, name, value) {
        if (root.ryoku)
            Host.ryoku.dockSet(key, value);
        else
            Settings.o[name] = value;
    }

    readonly property bool on: root.ryoku ? root.get("enabled", false) && root.get("design", "ryoku") === root.design : Settings.o.dock
    // Turned off in Ryoku, the dock that was there before comes back.
    function turn(on) {
        if (!root.ryoku) {
            Settings.o.dock = on;
            return;
        }
        if (on === root.on)
            return;
        if (on) {
            Settings.o.dockBefore = {
                design: root.get("design", "ryoku"),
                enabled: root.get("enabled", false)
            };
            Host.ryoku.dockSet("design", root.design);
            Host.ryoku.dockSet("enabled", true);
        } else {
            const was = Settings.o.dockBefore ?? {};
            const design = was.design && was.design !== root.design ? was.design : "ryoku";
            Host.ryoku.dockSet("enabled", was.enabled === true);
            Host.ryoku.dockSet("design", design);
        }
    }

    readonly property string edgeSet: root.get("edge", Settings.o.dockEdge)
    readonly property string edge: {
        if (root.ryoku)
            return Host.ryoku.dockEdge;
        return ["left", "right"].includes(root.edgeSet) ? root.edgeSet : "bottom";
    }
    readonly property real size: Math.max(28, Math.min(72, Number(root.get("size", Settings.o.dockSize)) || 44))
    readonly property real gap: root.ryoku ? Math.max(0, Number(root.get("edgeGap", 0)) || 0) : 8
    readonly property bool hides: root.get("autohide", Settings.o.dockHide) === true
    readonly property bool showEmpty: root.get("revealOnEmpty", Settings.o.dockEmpty) !== false
    // "never", "windows": it stays where nothing is open, "always".
    readonly property string hiding: !root.hides ? "never" : root.showEmpty ? "windows" : "always"
    function setHiding(how) {
        if (how !== "never")
            root.set("revealOnEmpty", "dockEmpty", how === "windows");
        root.set("autohide", "dockHide", how !== "never");
    }
    readonly property bool magnify: root.get("magnify", Settings.o.dockMagnify) !== false

    // ── Pinned programs, by their ids
    readonly property var pins: {
        if (root.ryoku)
            return Array.from(Host.ryoku.dockPins);
        const own = Settings.o.dockPins;
        // Until you choose: what the launcher shows first.
        return Settings.o.dockPinned ? Array.from(own ?? []) : root.starter;
    }
    readonly property var starter: {
        const out = [], apps = Apps.apps;
        for (const p of Apps.pins)
            if (apps.some(a => a.id === p))
                out.push(p);
        for (const c of ["WebBrowser", "FileManager", "TerminalEmulator", "InstantMessaging", "TextEditor"]) {
            const a = apps.find(a => Array.from(a.entry.categories ?? []).includes(c));
            if (a && out.length < 6 && !out.includes(a.id))
                out.push(a.id);
        }
        return out;
    }
    function keepPins(list) {
        if (root.ryoku) {
            Host.ryoku.setDockPins(list);
            return;
        }
        Settings.o.dockPins = list;
        Settings.o.dockPinned = true;
    }
    function pinned(key) {
        return root.pins.includes(key);
    }
    function pin(key) {
        root.keepPins(root.pinned(key) ? root.pins.filter(p => p !== key) : root.pins.concat([key]));
    }
    // To the place of another pinned one.
    function move(key, to) {
        const list = root.pins.filter(p => p !== key);
        list.splice(Math.max(0, Math.min(list.length, to)), 0, key);
        if (JSON.stringify(list) !== JSON.stringify(root.pins))
            root.keepPins(list);
    }

    // ── What is open, by program: { key: [window, …] }. Only their classes
    // are followed, so windows changing their titles cost nothing here.
    readonly property var kin: ({
            "Ryoku Settings": "ryoku-hub",
            "Ryostore": "ryostore",
            "Ryotunes": "ryotunes"
        })
    function keyOf(t) {
        const c = String(t.appId ?? "");
        if (c === "")
            return "";
        const game = /^steam_app_[1-9]/.test(c) ? c.slice(10) : (Games.runs.games.length > 0 ? Finds.gameOfWindow(c, "", Games.runs.games)?.key : "");
        if (game)
            return "game:" + game;
        if (/quickshell$/i.test(c) && root.kin[t.title])
            return root.kin[t.title];
        return Apps.appOf(c)?.id ?? "win:" + c;
    }
    readonly property var open: {
        const out = {};
        for (const t of ToplevelManager.toplevels?.values ?? []) {
            const k = t ? root.keyOf(t) : "";
            if (k !== "")
                (out[k] ?? (out[k] = [])).push(t);
        }
        return out;
    }
    readonly property var front: ToplevelManager.activeToplevel
    readonly property string frontKey: root.front?.activated ? root.keyOf(root.front) : ""

    // Pinned first, then what else runs, in the order it was opened.
    property var order: []
    readonly property var keys: {
        const apps = Apps.apps, out = root.pins.filter(p => apps.some(a => a.id === p));
        const more = Object.keys(root.open).concat(Hikari.playing.map(k => "game:" + k)).filter((k, i, all) => !out.includes(k) && all.indexOf(k) === i);
        const at = k => {
            const i = root.order.indexOf(k);
            return i < 0 ? 1e6 : i;
        };
        return out.concat(more.map((k, i) => [k, at(k), i]).sort((a, b) => a[1] - b[1] || a[2] - b[2]).map(x => x[0]));
    }
    onKeysChanged: Qt.callLater(root.remember)
    function remember() {
        const now = root.keys.filter(k => !root.pinned(k));
        if (JSON.stringify(now) !== JSON.stringify(root.order))
            root.order = now;
    }

    function itemOf(key) {
        const bare = key.startsWith("win:") ? key.slice(4) : "";
        if (key.startsWith("game:")) {
            const g = Apps.games.find(g => g.id === key);
            if (g)
                return g;
            const known = Games.facts[key.slice(5)] ?? {}, run = Games.runs.games.find(r => r.key === key.slice(5));
            const art = Games.fileUrl(known.capsule || known.header || "");
            return {
                kind: "game",
                id: key,
                title: known.name || run?.name || I18n.t("hkGame"),
                icon: art,
                tall: art,
                glyph: "gamepad",
                game: null
            };
        }
        return Apps.apps.find(a => a.id === key) ?? {
            kind: "app",
            id: key,
            title: bare || key,
            icon: Apps.iconOf(bare),
            glyph: "app",
            entry: null
        };
    }

    // ── A click: open it, go to it, or on to its next window.
    function press(key) {
        const wins = root.open[key] ?? [];
        if (wins.length > 0) {
            const at = wins.findIndex(w => w === root.front && w.activated);
            if (at < 0 || wins.length > 1)
                wins[(at + 1) % wins.length].activate();
            return "go";
        }
        const item = root.itemOf(key);
        if (item.kind === "game" ? !item.game : !item.entry)
            return "";
        Apps.open(item, null);
        return "start";
    }
    function turnWindow(key, by) {
        const wins = root.open[key] ?? [];
        if (wins.length === 0)
            return;
        const at = wins.findIndex(w => w === root.front && w.activated);
        wins[at < 0 ? 0 : (at + by + wins.length) % wins.length].activate();
    }
    function again(key) {
        const item = root.itemOf(key);
        if (item.entry)
            Apps.open(item, null);
    }
    function closeAll(key) {
        for (const w of Array.from(root.open[key] ?? []))
            w.close();
    }

    // Remembered outside the bindings, which must not follow it.
    readonly property var told: ({
            screens: Compositor.kind === "sway"
        })
    // Nothing open on the workspace of an output.
    function bare(output) {
        const ws = Compositor.activeOn(output);
        if (ws && ws.windows >= 0)
            return ws.windows === 0;
        // Not counted here (Sway, KDE …): what each window says it is on.
        const all = Array.from(ToplevelManager.toplevels?.values ?? []).filter(t => t && !t.minimized);
        // Sway names no screen for the windows of a hidden workspace; others
        // may never name one at all, and there only the count is left.
        if (all.some(t => t.screens.length > 0))
            root.told.screens = true;
        if (!root.told.screens)
            return all.length === 0;
        return !all.some(t => t.screens.some(s => s?.name === output));
    }
}
