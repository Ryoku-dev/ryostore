pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../common"
import "AppSearch.js" as Find
import "GameFinds.js" as Finds
import "Ways.js" as Ways
import "HikariLink.js" as Link

// Everything the launcher (launcher/) can find and start: programs, the
// games installed through Steam, Heroic and Lutris, open windows, the
// shell's own actions, sums and a web search. Nothing here runs by itself:
// the lists are read when the launcher opens.
//
// Every item is { kind, id, title, sub, icon, glyph } with the thing itself
// in `entry`, `game` or `window`.
Singleton {
    id: root

    function begin() {
        root.now = Date.now();
        Hikari.look();
        if (!root.probed) {
            root.probed = true;
            probe.run(["sh", "-c", Ways.PROBE], text => root.have = Ways.readProbe(text));
        }
        if (Settings.o.launcherGames && root.now - root.lookedAt > 60000) {
            root.lookedAt = root.now;
            library.run(["sh", "-c", Find.libraryScript], text => {
                const found = Find.readLibrary(text);
                if (JSON.stringify(found) !== JSON.stringify(root.found))
                    root.found = found;
                root.keep(found);
            });
        }
    }
    // Heroic names its covers by web address: the copies it has kept are used
    // where there are any; the address itself only with web covers allowed
    // (Settings → Sound).
    function keep(games) {
        const all = Array.from(new Set([].concat(...games.map(g => [g.capsule, g.hero, g.header, g.logo])).filter(u => String(u ?? "").startsWith("https://")))).slice(0, 600);
        if (all.length === 0)
            return;
        library.run(["sh", "-c", Finds.heroicKeptScript, "sh", ...all], text => {
            const own = {};
            for (const line of String(text).split("\n")) {
                const m = line.match(/^kept (\d+) (.+)$/);
                if (m)
                    own[all[Number(m[1])]] = m[2];
            }
            root.own = own;
        });
    }
    property var own: ({})
    function art(path) {
        const p = String(path ?? "");
        if (p.startsWith("https://"))
            return root.own[p] ? root.url(root.own[p]) : (Settings.o.webCovers ? p : "");
        return root.url(p);
    }
    property real now: Date.now()
    property real lookedAt: 0
    property var found: []
    // With the ones Hikari knows, each game once.
    readonly property var shelf: Hikari.games.length > 0 && Hikari.on ? Link.join(root.found, Hikari.games) : root.found

    // ── Programs
    readonly property var kept: {
        try {
            return JSON.parse(ryokuFile.text() || "{}") ?? {};
        } catch (e) {
            return {};
        }
    }
    // Ryoku's own launcher settings (Settings > App launcher): programs left
    // out, and favourites. Read only.
    FileView {
        id: ryokuFile
        path: ShellState.standalone ? "" : (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ryoku/launcher.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    function iconOf(name) {
        const n = String(name ?? "");
        if (n === "")
            return "";
        if (n.startsWith("/"))
            return root.url(n);
        try {
            return String(Quickshell.iconPath(n, true) || "");
        } catch (e) {
            return "";
        }
    }
    function url(path) {
        const p = String(path ?? "");
        if (p === "" || p.startsWith("https://"))
            return p;
        return "file://" + p.split("/").map(encodeURIComponent).join("/");
    }

    readonly property var apps: {
        const hidden = Array.from(root.kept.hiddenApps ?? []);
        const seen = {}, out = [];
        for (const e of DesktopEntries.applications.values) {
            if (!e || e.noDisplay || !e.name || hidden.includes(e.id) || seen[e.id])
                continue;
            // Steam's shortcuts to games: the games themselves are listed.
            const run = Settings.o.launcherGames ? String(e.execString ?? "").match(/steam:\/\/rungameid\/(\d+)/) : null;
            if (run && root.shelf.some(g => g.key === run[1]))
                continue;
            seen[e.id] = true;
            out.push({
                kind: "app",
                id: e.id,
                title: e.name,
                sub: e.genericName || e.comment || "",
                about: e.comment || e.genericName || "",
                icon: root.iconOf(e.icon),
                glyph: "app",
                words: [e.genericName ?? "", ...Array.from(e.keywords ?? []), String(e.id).split(".").pop()].filter(w => w !== ""),
                entry: e
            });
        }
        return out.sort((a, b) => a.title.localeCompare(b.title));
    }
    readonly property var games: Settings.o.launcherGames ? root.shelf.map(g => ({
                kind: "game",
                id: "game:" + g.key,
                title: g.name,
                sub: g.store,
                about: Settings.o.gameLog && Played.of(g.key) >= 60 ? I18n.t("lnHours").replace("%1", Played.say(Played.of(g.key))) : g.last > 0 ? I18n.t("lnPlayed").replace("%1", new Date(g.last * 1000).toLocaleDateString(I18n.locale, Locale.ShortFormat)) : g.store,
                icon: root.art(g.capsule) || root.art(g.header) || root.art(g.hero),
                tall: root.art(g.capsule),
                wide: root.art(g.hero) || root.art(g.header) || root.art(g.capsule),
                logo: root.art(g.logo),
                glyph: "gamepad",
                words: [g.store],
                game: g
            })).sort((a, b) => root.playedAt(b) - root.playedAt(a) || a.title.localeCompare(b.title)) : []
    function playedAt(item) {
        return Math.max(item.game.last * 1000, Number(root.uses[item.id]?.at ?? 0));
    }

    // ── Windows
    // With launcherHideTitles no title leaves this list: a window has the name
    // of its program, with a number when the program has several, and is not
    // found by its title either.
    // Each window's own number, the same while it is open. Read before
    // `windows` is worked out, and not watched.
    property var numbers: ({
            next: 1,
            list: []
        })
    function numberOf(t) {
        const all = ToplevelManager.toplevels?.values ?? [], n = root.numbers;
        let one = n.list.find(x => x.t === t);
        if (!one) {
            n.list = n.list.filter(x => all.includes(x.t));
            one = {
                t: t,
                id: n.next++
            };
            n.list.push(one);
        }
        return one.id;
    }
    readonly property var windows: (ToplevelManager.toplevels?.values ?? []).filter(t => t && (t.title || t.appId)).map((t, i, all) => {
        const app = root.appOf(t.appId) ?? root.games.find(g => root.isOf(t, g));
        const hide = Privacy.titles;
        const name = app?.title || t.appId || I18n.t("lnWindow");
        const same = hide ? all.filter(o => o.appId === t.appId) : [];
        return {
            kind: "window",
            id: "window:" + root.numberOf(t),
            title: !hide ? t.title || t.appId : same.length > 1 ? name + " " + (same.indexOf(t) + 1) : name,
            sub: hide ? I18n.t("lnWindow") : app?.title ?? t.appId ?? "",
            icon: app?.icon || root.iconOf(t.appId),
            tall: app?.tall ?? "",
            glyph: "layout",
            words: [app?.title ?? "", t.appId ?? ""],
            window: t
        };
    })
    function names(app) {
        const id = String(app.entry?.id ?? "").toLowerCase();
        return [id, id.split(".").pop(), String(app.entry?.startupClass ?? "").toLowerCase()].filter(n => n !== "");
    }
    function appOf(appId) {
        const c = String(appId ?? "").toLowerCase();
        return c === "" ? null : (root.apps.find(a => root.names(a).includes(c)) ?? null);
    }
    // Whether a window is this game's: by the number in its class, or by the
    // processes its launcher started.
    function isOf(toplevel, item) {
        const c = String(toplevel?.appId ?? "");
        if (/^\d+$/.test(item.game.key) && c === "steam_app_" + item.game.key)
            return true;
        return Games.runs.games.length > 0 && Finds.gameOfWindow(c, "", Games.runs.games)?.key === item.game.key;
    }
    function windowsOf(item) {
        if (item?.kind === "app") {
            const n = root.names(item);
            return root.windows.filter(w => n.includes(String(w.window.appId ?? "").toLowerCase()));
        }
        if (item?.kind === "game")
            return root.windows.filter(w => root.isOf(w.window, item));
        return [];
    }

    // ── What the shell itself can do
    readonly property var actions: [["settings", "gear"], ["controlCenter", "sliders"], ["music", "music"], ["equalizer", "equalizer"], ["mixer", "volume"], ["winOverview", "layout"], ["powerMenu", "power"], ["guide", "star"], ["calendar", "cloudSun"], ["network", "wifi"], ["gameMode", "gamepad"], ["streaming", "eyeOff"], ["lnPlayPause", "play"], ["lnNext", "next"], ["lock", "lock"], ["lnSleep", "moon"], ["logout", "logout"], ["reboot", "reboot"], ["shutdown", "power"]].map(a => ({
                kind: "action",
                id: "action:" + a[0],
                title: I18n.cap(I18n.t(a[0])),
                sub: "SparkFrost",
                icon: "",
                glyph: a[1],
                words: (I18n.strings[a[0]] ? ["ro", "en", "ja"].map(l => I18n.strings[a[0]][l]) : []).concat(a[0]),
                // Two steps, like the power row of the Terminal menu.
                grave: ["logout", "reboot", "shutdown"].includes(a[0]),
                run: a[0]
            }))
    function act(name) {
        const screen = ShellState.focusedScreen();
        switch (name) {
        case "settings":
            return ShellState.openSettings("");
        case "controlCenter":
            return ShellState.toggle("cc", screen, -1);
        case "music":
            return ShellState.openSound("play", screen, -1);
        case "equalizer":
            return ShellState.openSound("eq", screen, -1);
        case "mixer":
            return ShellState.openSound("mix", screen, -1);
        case "guide":
            ShellState.guideOpen = true;
            return;
        case "powerMenu":
            return Session.ask(screen?.name ?? "");
        case "winOverview":
            // Inside Ryoku the page is its overview, opened its way.
            if (Host.inRyoku)
                Host.ryoku?.overview?.(screen?.name ?? "");
            else
                ShellState.windowsAsked(screen?.name ?? "");
            return;
        case "calendar":
        case "network":
            return ShellState.toggle(name, screen, -1);
        case "gameMode":
            return GameMode.toggle();
        case "streaming":
            return Privacy.toggle();
        case "lnPlayPause":
            return Media.toggle();
        case "lnNext":
            return Media.next();
        case "lock":
            return Session.run("lock");
        case "lnSleep":
            return Session.run("suspend");
        case "logout":
            return Session.run("logout");
        case "reboot":
            return Session.run("reboot");
        case "shutdown":
            return Session.run("shutdown");
        }
    }

    // ── Used often: { id: { n, at } }, on this computer only
    readonly property var uses: Settings.o.launcherUses ?? ({})
    function warmth(id) {
        const u = root.uses[id];
        return u ? Find.warmth(Number(u.n) || 0, (root.now - (Number(u.at) || 0)) / 86400000) : 0;
    }
    function used(id) {
        if (!Settings.o.launcherLearn)
            return;
        const all = Object.assign({}, root.uses);
        all[id] = {
            n: Math.min(999, (Number(all[id]?.n) || 0) + 1),
            at: Date.now()
        };
        const ids = Object.keys(all);
        if (ids.length > 200)
            delete all[ids.reduce((a, b) => all[a].at < all[b].at ? a : b)];
        Settings.o.launcherUses = all;
    }

    // ── Favourites: yours here first, then the ones set in Ryoku
    readonly property var pins: Array.from(Settings.o.launcherPins ?? [])
    function pinned(id) {
        return root.pins.includes(id);
    }
    function pin(id) {
        Settings.o.launcherPins = root.pinned(id) ? root.pins.filter(p => p !== id) : root.pins.concat([id]);
    }

    // The first page: favourites, what you use most, and until there is
    // enough of that one of each everyday kind.
    function favourites(count) {
        const all = root.apps.concat(root.games), out = [];
        const add = i => {
            if (i && out.length < count && !out.some(o => o.id === i.id))
                out.push(i);
        };
        for (const p of root.pins.concat(Array.from(root.kept.pinnedApps ?? [])))
            add(all.find(i => i.id === p));
        const firm = out.length;
        for (const i of root.apps.filter(a => root.warmth(a.id) > 0).sort((a, b) => root.warmth(b.id) - root.warmth(a.id)))
            add(i);
        for (const c of ["WebBrowser", "TerminalEmulator", "FileManager", "InstantMessaging", "Game", "AudioVideo", "TextEditor", "Graphics", "Office", "Development", "Settings", "System"])
            add(root.apps.find(a => Array.from(a.entry.categories ?? []).includes(c) && !out.some(o => o.id === a.id)));
        for (const a of root.apps)
            add(a);
        return out.map((i, at) => Object.assign({}, i, {
                fav: at < firm
            }));
    }

    // ── Search
    // tab: "all", "apps", "games", "windows" or "actions".
    function search(text, tab) {
        const q = Find.fold(text).trim().replace(/\s+/g, " ");
        const from = {
            apps: root.apps,
            games: root.games,
            windows: root.windows,
            actions: root.actions,
            copied: Copied.items
        };
        const pool = from[tab] ?? [].concat(root.apps, root.games, root.windows, root.actions);
        if (q === "")
            return pool;
        const less = {
            window: 8,
            action: 14
        };
        const out = [];
        for (const i of pool) {
            const m = Find.find(q, i.title, i.words);
            if (m)
                out.push(Object.assign({}, i, {
                    marks: m.marks,
                    score: m.score + 14 * root.warmth(i.id) + (root.pinned(i.id) ? 5 : 0) - (less[i.kind] ?? 0)
                }));
        }
        out.sort((a, b) => b.score - a.score || a.title.localeCompare(b.title));
        return out.slice(0, 40);
    }
    function sumOf(text) {
        const t = String(text).trim().replace(/^=\s*/, "");
        const v = Find.sum(t, I18n.lang === "ro");
        if (v !== null)
            return root.answer(t, String(v));
        if ((String(text).trim().startsWith("=") || Find.isUnits(t)) && root.units.text === t && root.units.value !== "")
            return root.answer(t, root.units.value);
        return null;
    }
    // The calculator (a line that begins with "="): what it comes to so far,
    // then the last ones you kept. Those live only as long as the shell runs.
    property var sums: []
    // How the launcher came in last (InkFall.qml).
    property int wayIn: -1
    function calc(text) {
        const t = String(text).trim().replace(/^=\s*/, "");
        const now = root.sumOf(text) ?? (/^-?\d+([.,]\d+)?$/.test(t) ? root.answer(t, t.replace(",", ".")) : null);
        return Object.assign(now ?? root.answer(t, t === "" ? "0" : "…"), {
            open: now === null
        });
    }
    function keepSum(item) {
        if (item?.kind !== "sum" || item.open || !/\D/.test(item.sub))
            return;
        root.sums = [{
                text: item.sub,
                value: item.title
            }].concat(root.sums.filter(s => s.text !== item.sub)).slice(0, 8);
    }
    function pastSums() {
        return root.sums.map((s, i) => Object.assign(root.answer(s.text, s.value), {
                id: "sum:" + i
            }));
    }
    function answer(text, value) {
        return {
            kind: "sum",
            id: "sum",
            title: value,
            sub: text,
            icon: "",
            glyph: "calc"
        };
    }
    property var units: ({
            text: "",
            value: ""
        })
    // Units and money go to qalc, when it is installed, once typing pauses.
    function work(text) {
        const raw = String(text).trim(), t = raw.replace(/^=\s*/, "");
        if (t === "" || Find.sum(t, I18n.lang === "ro") !== null || !(raw.startsWith("=") || Find.isUnits(t))) {
            qalcWait.stop();
            return;
        }
        qalcWait.text = t;
        qalcWait.restart();
    }
    Timer {
        id: qalcWait
        property string text: ""
        interval: 220
        onTriggered: {
            const t = qalcWait.text;
            qalc.run(["sh", "-c", "command -v qalc >/dev/null && timeout 3 qalc -t \"$1\" 2>/dev/null | head -n1", "sh", " " + t], out => {
                const v = String(out).trim();
                root.units = {
                    text: t,
                    value: /error|warning/i.test(v) || v === t ? "" : v
                };
            });
        }
    }

    // A timer or an alarm the line would set, and the ones already set.
    function alarmOf(text) {
        const a = Alarms.read(text);
        if (!a)
            return null;
        const at = a.kind === "timer" ? Date.now() + a.span * 1000 : a.at;
        return {
            kind: "alarm",
            id: "alarm",
            title: Alarms.titleOf(a),
            sub: Alarms.detailOf(Object.assign({}, a, {
                at: at
            })),
            icon: "",
            glyph: "alarm",
            what: a
        };
    }
    function alarmsSet() {
        return Alarms.list.map(a => ({
                    kind: "alarmOn",
                    id: "alarm:" + a.id,
                    title: Alarms.titleOf(a),
                    sub: Alarms.detailOf(a),
                    icon: "",
                    glyph: "alarm",
                    key: a.id
                }));
    }

    readonly property var engines: ({
            duckduckgo: ["DuckDuckGo", "https://duckduckgo.com/?q="],
            google: ["Google", "https://www.google.com/search?q="],
            brave: ["Brave", "https://search.brave.com/search?q="],
            startpage: ["Startpage", "https://www.startpage.com/sp/search?query="],
            ecosia: ["Ecosia", "https://www.ecosia.org/search?q="]
        })
    function web(text) {
        const e = root.engines[Settings.o.launcherWeb];
        if (!e)
            return null;
        return {
            kind: "web",
            id: "web",
            title: text,
            sub: I18n.t("lnWeb").replace("%1", e[0]),
            icon: "",
            glyph: "globe",
            address: e[1] + encodeURIComponent(text)
        };
    }

    // ── Starting things
    // `action` is one of a program's own (New window …). The launcher closes
    // first; a sum is copied while it is still open.
    function open(item, action, ways) {
        switch (item.kind) {
        case "app":
            root.used(item.id);
            root.start(item.entry, action ?? null, ways ?? root.waysOf(item.id));
            return;
        case "game":
            root.play(item);
            return;
        case "window":
            item.window.activate();
            return;
        case "action":
            root.act(item.run);
            return;
        case "sum":
            if (item.open)
                return;
            root.keepSum(item);
            Quickshell.clipboardText = item.title;
            return;
        case "alarm":
            Alarms.add(item.what);
            return;
        case "alarmOn":
            Alarms.drop(item.key);
            return;
        case "copy":
            Copied.take(item);
            return;
        case "web":
            Quickshell.execDetached(Session.clean(["xdg-open", item.address]));
            return;
        }
    }
    function play(item) {
        const g = item.game;
        // Open already: to its window.
        const open = root.windowsOf(item);
        if (open.length > 0) {
            open[0].window.activate();
            return;
        }
        root.used(item.id);
        if (g.launcher !== "hikari") {
            Quickshell.execDetached(Session.clean(Find.playCommand(g)));
            return;
        }
        if (Hikari.stateOf(g.key) === "")
            Hikari.launch(g, ok => {
                if (!ok && g.was)
                    Quickshell.execDetached(Session.clean(Find.playCommand(g.was)));
            });
    }
    Connections {
        target: Hikari
        function onFailed(name, why) {
            Quickshell.execDetached(["notify-send", "-a", "SparkFrost", "-i", "hikari", I18n.t("hkFailed").replace("%1", () => name || I18n.t("hkGame")), why.slice(0, 240)]);
        }
    }
    function start(entry, action, ways) {
        if (ways.length > 0) {
            root.startSo(entry, action, ways);
            return;
        }
        // Ryoku knows your terminal and starts programs clear of the shell.
        const bridge = Host.ryoku;
        if (bridge && typeof bridge.launch === "function" && bridge.launch(entry, action))
            return;
        const cmd = Array.from((action ?? entry).command ?? []).map(a => String(a));
        if (cmd.length === 0)
            return;
        const line = entry.runInTerminal ? Session.inTerminal(cmd) : cmd;
        Quickshell.execDetached({
            command: Session.clean(line),
            workingDirectory: entry.workingDirectory || Quickshell.env("HOME") || "/"
        });
    }

    // ── Other ways to open a program (Ways.js), kept for each by its id
    property bool probed: false
    property var have: ({
            tools: [],
            gpus: 0
        })
    readonly property var allWays: Settings.o.launcherWays ?? ({})
    function waysOf(id) {
        return Array.from(root.allWays[id] ?? []);
    }
    function keepWays(id, ways) {
        const all = Object.assign({}, root.allWays);
        if (ways.length > 0)
            all[id] = ways;
        else
            delete all[id];
        Settings.o.launcherWays = all;
    }
    function waysFor(item) {
        return item?.kind === "app" ? Ways.offered(Array.from(item.entry.command ?? []), root.have, Compositor.places) : [];
    }
    function startSo(entry, action, ways) {
        const argv = Array.from((action ?? entry).command ?? []).map(a => String(a));
        if (argv.length === 0)
            return;
        const so = Ways.wrap(argv, ways, {
            home: Quickshell.env("HOME") || "/",
            runtime: Quickshell.env("XDG_RUNTIME_DIR") || "",
            wayland: Quickshell.env("WAYLAND_DISPLAY") || "",
            display: Quickshell.env("DISPLAY") || "",
            xauthority: Quickshell.env("XAUTHORITY") || ""
        }, I18n.t("lnHold"));
        if (Ways.workspace(ways) > 0 || ways.includes("float"))
            Compositor.place(root.names({
                entry: entry
            }), Ways.workspace(ways), ways.includes("float"));
        root.start({
            id: entry.id,
            command: so.argv,
            runInTerminal: entry.runInTerminal || so.terminal,
            workingDirectory: entry.workingDirectory
        }, null, []);
    }
    Cmd {
        id: probe
    }

    Cmd {
        id: library
    }
    Cmd {
        id: qalc
    }
}
