pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "GameList.js" as List
import "GameFinds.js" as Finds
import "EqPresets.js" as Presets
import "../common"

// The game being played, for the equalizer: its name, its kind (a preset
// key, which you can change per game) and its picture from Steam's library.
//
// It is found from what the launchers leave on the processes they start
// (GameFinds.js: Steam, your own programs in Steam, Heroic with Epic, GOG and
// Amazon, Legendary and Rare, Lutris, Bottles, itch.io, Prism Launcher),
// looked at once whenever a window opens or closes; from the window in
// front (a Proton game's class is steam_app_<id>; executables, classes and,
// for game windows only, titles are matched against GameList.js); else from
// a program making sound. The picture is the one its launcher shows.
// Nothing here changes the sound: the equalizer only recommends.
Singleton {
    id: root

    readonly property var toplevel: ToplevelManager.activeToplevel
    readonly property string windowClass: root.toplevel?.appId ?? ""
    readonly property string windowTitle: root.toplevel?.title ?? ""

    // Games started by a launcher and still running: by process, and each once.
    property var runs: ({
            byPid: {},
            games: []
        })
    readonly property var focused: root.fromRun(Finds.gameOfWindow(root.windowClass, root.windowTitle, root.runs.games), root.windowTitle) ?? root.detect(root.windowClass, root.windowTitle, "", -1)
    // Any game whose window is open, in front or not: a panel opened over a
    // game takes the focus from it, and the game is still the one playing.
    // Titles are read only for windows that look like games, so other
    // windows retitling themselves cost nothing here.
    readonly property var opened: {
        const all = ToplevelManager.toplevels.values;
        for (let i = 0; i < all.length; i++) {
            const cls = all[i]?.appId ?? "";
            const looks = /^steam_app_|\.exe$|^wine|gamescope/i.test(cls);
            const own = Finds.gameOfWindow(cls, looks ? (all[i]?.title ?? "") : "", root.runs.games);
            const g = own ? root.fromRun(own, looks ? (all[i]?.title ?? "") : "") : root.detect(cls, looks ? (all[i]?.title ?? "") : "", "", -1);
            if (g)
                return g;
        }
        return null;
    }
    property var sounding: null
    readonly property var game: root.focused ?? root.opened ?? root.sounding
    // The launcher it came from, by name ("Epic Games"), or "".
    readonly property string store: root.game?.run?.store ?? (root.game?.appid > 0 ? "Steam" : "")
    readonly property bool present: root.game !== null
    // Played right now: in front, or making sound (not just a window left
    // open behind the music).
    readonly property bool active: root.focused !== null || root.sounding !== null

    // key → { name, capsule, hero, header, logo }, from the launcher's files.
    property var facts: ({})
    readonly property var info: root.infoOf(root.game)
    function infoOf(g) {
        // Hikari says itself what its games are called and look like.
        const own = g?.run?.launcher === "hikari" ? Hikari.games.find(h => h.key === g.key) : null;
        return g ? (own ?? root.facts[g.key] ?? ({})) : ({});
    }

    readonly property string name: root.info.name || root.game?.name || ""
    // Yours if you set one for this game, else the known one.
    readonly property string genre: Presets.current(Settings.o.gameGenres?.[root.game?.key ?? ""] ?? (root.game?.genre || List.byWords([root.name])?.genre || Finds.genreOf(root.info.kinds) || ""))
    // A tall picture suits the equalizer's half; the wide ones are fallbacks.
    // Steam keeps its covers small, so the store's double-size one is asked
    // for first and the kept one stands in until, or unless, it comes.
    readonly property var artwork: root.artOf(root.game)
    readonly property string art: root.artwork.url
    readonly property string artFallback: root.artwork.fallback
    function artOf(g) {
        const i = root.infoOf(g);
        const kept = root.fileUrl(i.capsule || i.hero || i.header || "");
        const sharp = Finds.sharpCapsule(i.capsule);
        return {
            url: sharp || kept,
            fallback: sharp !== "" ? kept : root.fileUrl(i.capsule ? (i.hero || i.header || "") : "")
        };
    }
    // The game behind a program's sound, or null; and its picture.
    function gameFor(stream) {
        const p = stream?.properties ?? {};
        const run = root.runs.byPid[Number(p["application.process.id"] ?? 0)];
        if (run)
            return root.fromRun(run, "");
        const bin = String(p["application.process.binary"] ?? "");
        const own = Finds.gameOfWindow(bin, "", root.runs.games);
        return own ? root.fromRun(own, "") : root.detect("", "", bin, -1);
    }
    readonly property string hero: root.fileUrl(root.info.hero || "")
    readonly property string logo: root.fileUrl(root.info.logo || "")

    function fileUrl(path) {
        if (path.startsWith("https://"))
            return path;
        return path !== "" ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
    }

    // A launcher's game in the same shape as detect() gives.
    function fromRun(run, title) {
        if (!run)
            return null;
        const appid = run.launcher === "steam" && !run.shortcut ? Number(run.id) : 0;
        const g = appid > 0 ? List.byAppId(appid) : null;
        return {
            key: run.key,
            appid: appid,
            name: g?.name ?? run.name ?? title,
            genre: g?.genre ?? List.byWords([run.name ?? "", title])?.genre ?? "",
            run: run
        };
    }

    // What a window or a process says about the game it is, or null.
    function detect(cls, title, exe, appid) {
        const id = appid > 0 ? appid : List.appIdFromClass(cls);
        // Window titles can say anything (a browser tab about a game), so
        // they count only for windows that look like games.
        const gameWindow = /^steam_app_|\.exe$|^wine|gamescope/i.test(cls);
        let g = id > 0 ? List.byAppId(id) : null;
        if (!g)
            g = List.byWords([exe, cls, gameWindow ? title : ""]);
        if (!g && !(id > 0))
            return null;
        const appId = id > 0 ? id : (g?.appid ?? 0);
        return {
            key: appId > 0 ? String(appId) : (g?.words?.[0] ?? String(cls).toLowerCase()),
            appid: appId,
            name: g?.name ?? (gameWindow ? title : ""),
            genre: g?.genre ?? ""
        };
    }

    // Choose the kind of game yourself; "" goes back to the known one.
    function setGenre(genre) {
        const key = root.game?.key ?? "";
        if (key === "")
            return;
        const all = Object.assign({}, Settings.o.gameGenres ?? {});
        if (genre === "")
            delete all[key];
        else
            all[key] = genre;
        Settings.o.gameGenres = all;
    }

    // Look up a game's name and pictures once.
    function resolve(g) {
        const run = g?.run ?? (g?.appid > 0 ? {
                launcher: "steam",
                id: String(g.appid)
            } : null);
        if (!run || root.facts[g.key] !== undefined)
            return;
        const cmd = Finds.command(run);
        if (cmd.length === 0)
            return;
        root.learn(g.key, {});
        root.queue.push([cmd, text => {
                const f = Finds.facts(run, text);
                root.learn(g.key, f);
                // Nothing found: asked again when it is next looked at, three
                // times at most.
                if (Object.keys(f ?? {}).length === 0) {
                    root.misses[g.key] = (root.misses[g.key] ?? 0) + 1;
                    if (root.misses[g.key] < 3)
                        delete root.facts[g.key];
                }
                if (run.launcher === "heroic")
                    root.kept(g.key, f);
            }]);
        root.pump();
    }
    property var misses: ({})
    function learn(key, f) {
        root.facts = Object.assign({}, root.facts, {
            [key]: f
        });
    }
    // Heroic's own copies of the pictures, where it has them.
    function kept(key, f) {
        const kinds = ["capsule", "hero", "header", "logo"].filter(k => f[k]);
        if (kinds.length === 0)
            return;
        root.queue.push([["sh", "-c", Finds.heroicKeptScript, "sh", ...kinds.map(k => f[k])], text => {
                const own = Object.assign({}, f);
                for (const line of String(text).split("\n")) {
                    const m = line.match(/^kept (\d+) (.+)$/);
                    if (m)
                        own[kinds[Number(m[1])]] = m[2];
                }
                root.learn(key, own);
            }]);
    }
    // One at a time.
    property var queue: []
    property bool asking: false
    function pump() {
        if (root.asking || root.queue.length === 0)
            return;
        const [cmd, then] = root.queue.shift();
        root.asking = true;
        lookup.run(cmd, text => {
            then(text);
            root.asking = false;
            Qt.callLater(root.pump);
        });
    }

    onGameChanged: root.resolve(root.game)

    // The processes are looked at when the set of windows changes, a moment
    // later (a launcher opens and closes a few on its way to the game), and
    // when a program starts to sound with the sound panel open.
    readonly property string windows: ToplevelManager.toplevels.values.map(t => t?.appId ?? "").sort().join("\n")
    onWindowsChanged: if (!ShellState.retired)
        settle.restart()
    Connections {
        target: ShellState
        function onRetiredChanged() {
            if (!ShellState.retired)
                settle.restart();
        }
    }
    Component.onCompleted: settle.restart()
    Timer {
        id: settle
        interval: 1200
        onTriggered: scan.run(["sh", "-c", Finds.scanScript], text => {
            const found = Finds.readScan(text);
            const same = JSON.stringify(found) === JSON.stringify(root.runs);
            if (!same)
                root.runs = found;
            root.pickSounding();
        })
    }

    readonly property var pids: Mixer.active ? Mixer.streams.map(s => Number(s.properties?.["application.process.id"] ?? 0)) : []
    onPidsChanged: {
        root.pickSounding();
        if (root.pids.length > 0)
            settle.restart();
    }
    // The first program making sound that is a game; the pictures of all of
    // them are looked up, for the mixer.
    function pickSounding() {
        let first = null;
        for (const s of Mixer.streams) {
            const g = root.gameFor(s);
            if (g) {
                root.resolve(g);
                first = first ?? g;
            }
        }
        if (first?.key !== root.sounding?.key)
            root.sounding = first;
    }

    Cmd {
        id: lookup
    }
    Cmd {
        id: scan
    }
}
