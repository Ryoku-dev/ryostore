pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// Tells you what came: on GitHub, among the special news, on the sites you
// gave. What of it and how loudly is chosen for each kind, when is chosen
// once; outside of those hours, in a game, with Do Not Disturb on or while
// the screen is shared it waits, and then comes as one card. The first look
// at a place only learns what is already there. What was told is kept in
// alerts.json beside the shell's state.
Singleton {
    id: root

    readonly property bool active: Settings.o.ntOn && !ShellState.retired
    // 0 no, 1 a card, 2 a card and a sound.
    readonly property var usual: ({
            review: 1,
            talk: 1,
            given: 1,
            failed: 1,
            answer: 1,
            release: 0,
            stars: 0,
            other: 0,
            special: 1,
            "ai:ask": 1,
            "ai:done": 1,
            "ai:near": 1,
            "ai:new": 0
        })
    readonly property var gitKinds: ["review", "talk", "given", "failed", "answer", "release", "stars", "other"]
    function mode(key) {
        return Number((Settings.o.ntKinds ?? {})[key] ?? root.usual[key] ?? (key.startsWith("site:") ? 1 : 0)) || 0;
    }
    function on(key) {
        return Settings.o.ntOn && root.mode(key) > 0;
    }
    function set(key, mode) {
        Settings.o.ntKinds = Object.assign({}, Settings.o.ntKinds, {
            [key]: mode
        });
    }
    // The bell beside a place. The first one rung brings only itself.
    function turn(key) {
        if (key === "")
            return;
        if (Settings.o.ntOn)
            return root.set(key, root.mode(key) > 0 ? 0 : 1);
        const all = {};
        for (const k of Object.keys(root.usual).concat(News.sites.map(s => "site:" + s.url)))
            all[k] = k.startsWith("ai:") ? root.mode(k) : 0;
        all[key] = 1;
        Settings.o.ntKinds = all;
        Settings.o.ntOn = true;
    }

    readonly property bool gitting: root.active && root.gitKinds.some(k => root.mode(k) > 0)
    readonly property bool reading: root.active && (root.mode("special") > 0 || News.feeds.some(f => Settings.o.newsFrom.includes(f.id) && root.mode("feed:" + f.id) > 0) || News.sites.some(s => root.mode("site:" + s.url) > 0))
    onGittingChanged: GitHub.hold("alerts", root.gitting)
    onReadingChanged: News.hold("alerts", root.reading)
    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", root.stateDir]);
        GitHub.hold("alerts", root.gitting);
        News.hold("alerts", root.reading);
    }

    // ── What is there, against what was there
    property bool ready: false
    property bool sealed: false
    // { place: [what was told] }, { project: stars }, those that wait.
    property var told: ({})
    property var stars: ({})
    property var waiting: []
    // Since when something of "yours" is no longer there.
    property var left: ({})
    Connections {
        target: GitHub
        function onData_Changed() {
            soon.restart();
        }
        function onNotesChanged() {
            soon.restart();
        }
    }
    Connections {
        target: News
        function onGotChanged() {
            soon.restart();
        }
    }
    onActiveChanged: {
        if (root.active)
            soon.restart();
        else
            root.waiting = [];
    }
    Timer {
        id: soon
        interval: 1500
        onTriggered: root.look()
    }
    // The new ones of a place; none the first time.
    function fresh(place, list) {
        const keys = list.map(i => i.id);
        let was = root.told[place];
        // What waits for you again after a while away is new again.
        if (place === "yours" && was) {
            const now = Date.now(), left = {};
            for (const k of was)
                if (!keys.includes(k))
                    left[k] = root.left[k] ?? now;
            was = was.filter(k => !(now - (root.left[k] ?? now) > 900000));
            root.left = left;
        }
        root.told = Object.assign({}, root.told, {
            [place]: keys.concat((was ?? []).filter(k => !keys.includes(k))).slice(0, Math.max(keys.length, 160))
        });
        return was === undefined ? [] : list.filter(i => !was.includes(i.id) && !(i.when > 0 && Date.now() - i.when > 3 * 86400000));
    }
    function look() {
        if (!root.active || !root.ready || Privacy.on)
            return;
        const was = JSON.stringify([root.told, root.stars]), out = [];
        if (root.gitting && GitHub.data_ && GitHub.way === "gh") {
            if (GitHub.notesAt !== "")
                for (const n of root.fresh("git", GitHub.notes.map(n => Object.assign({
                            id: n.thread + ":" + n.when
                        }, n, {
                            when: Date.parse(n.when) || 0
                        }))))
                    out.push(root.say(root.kindOf(n), "GitHub", n.title, (root.kindOf(n) === "other" ? "" : I18n.t("nt_" + root.kindOf(n)) + "\n") + n.place, n.url, {
                        glyph: "bell",
                        side: "git",
                        when: n.when,
                        thread: n
                    }));
            for (const n of root.fresh("yours", GitHub.yours.map(n => Object.assign({
                        id: n.why + ":" + n.url + (n.why === "failed" || n.why === "broken" ? ":" + n.when : "")
                    }, n, {
                        when: 0
                    })))) {
                const kind = ({
                        review: "review",
                        given: "given",
                        failed: "failed",
                        broken: "failed",
                        back: "answer",
                        ready: "answer"
                    })[n.why];
                out.push(root.say(kind, "GitHub", n.title, I18n.t(({
                        review: "ghWaitsYou",
                        back: "ghBack",
                        failed: "ghFailedChecks",
                        ready: "ghReady",
                        broken: "ghBroken",
                        given: "ghGiven"
                    })[n.why]) + (n.place !== "" ? "\n" + n.place : ""), n.url, {
                    side: "yours",
                    when: Date.now(),
                    glyph: kind === "failed" ? "warning" : kind === "review" ? "eye" : "pull"
                }));
            }
            const now = {
                "": GitHub.data_.followers
            };
            for (const r of GitHub.data_.repos)
                now[r.url] = r.stars;
            for (const k of Object.keys(now)) {
                const more = now[k] - (root.stars[k] ?? now[k]);
                if (more > 0)
                    out.push(root.say("stars", "GitHub", k === "" ? I18n.many("ntFollowed", more) : GitHub.data_.repos.find(r => r.url === k).name, k === "" ? "" : I18n.many("ntStarred", more), k === "" ? GitHub.home + "?tab=followers" : k + "/stargazers", {
                        side: "stars",
                        when: Date.now(),
                        glyph: k === "" ? "user" : "star"
                    }));
            }
            root.stars = now;
        }
        if (root.reading) {
            for (const f of News.asked) {
                const got = News.got[f.url];
                if (!got)
                    continue;
                const ready = News.feeds.find(r => r.url === f.url);
                for (const i of root.fresh(f.url, got.items.map(i => Object.assign({
                            id: (i.url || i.title) + (i.url === f.url ? ":" + i.when : "")
                        }, i)))) {
                    const why = News.why(i), place = root.mode(ready ? "feed:" + ready.id : "site:" + f.url), mark = why !== "" ? root.mode("special") : 0;
                    const it = root.say(mark > place ? "special" : ready ? "feed:" + ready.id : "site:" + f.url, f.name, i.title, i.about, i.url, {
                        side: "news",
                        // Only a watched page brings the same address again.
                        when: i.url === f.url ? i.when : 0,
                        glyph: why !== "" ? "star" : "news"
                    });
                    out.push(it);
                }
            }
        }
        // The same thing told from two sides is told once.
        const new_ = out.filter((i, at) => i && !root.waiting.concat(root.lately).some(w => root.same(w, i)) && out.findIndex(o => o && root.same(o, i)) === at);
        if (new_.length > 0)
            root.waiting = root.waiting.concat(new_).slice(-60);
        if (new_.length > 0 || JSON.stringify([root.told, root.stars]) !== was)
            root.save();
        root.deliver();
    }
    // One thing: the same news, or what GitHub tells in its notes and in the
    // list of what is yours within a few minutes.
    function same(a, b) {
        if (a.url === "" || b.url === "")
            return a.url === b.url && a.from === b.from && a.title === b.title;
        return a.url === b.url && (a.when === b.when || (a.side !== b.side && Math.abs(a.told - b.told) < 600000));
    }
    function kindOf(n) {
        if (n.kind === "release")
            return "release";
        return ({
                review_requested: "review",
                assign: "given",
                mention: "talk",
                team_mention: "talk",
                comment: "talk",
                author: "talk",
                invitation: "talk",
                state_change: "answer",
                approval_requested: "review",
                security_alert: "failed",
                ci_activity: /fail|cancel/i.test(n.title) ? "failed" : "other"
            })[n.why] ?? "other";
    }
    function say(kind, from, title, words, url, more) {
        const m = root.mode(kind);
        return m === 0 ? null : Object.assign({
            from: from,
            title: title,
            words: words,
            url: url,
            loud: m === 2,
            side: "",
            when: 0,
            told: Date.now()
        }, more);
    }

    // ── When
    readonly property bool held: Notifs.hush || ShellState.quiet || !root.within
    property date clock: new Date()
    readonly property bool within: {
        if (Settings.o.ntWhen !== "hours")
            return true;
        const h = root.clock.getHours(), a = Settings.o.ntFrom, b = Settings.o.ntTo, over = a > b && h < b;
        // After midnight the night still is the day's it began on.
        const day = (root.clock.getDay() + (over ? 6 : 0)) % 7;
        return Settings.o.ntDays.includes(String(day)) && (a === b || (a < b ? h >= a && h < b : h >= a || h < b));
    }
    onHeldChanged: if (!root.held)
        calm.restart()
    Timer {
        // Not at the very moment a game is left.
        id: calm
        interval: 2500
        onTriggered: root.deliver()
    }
    Timer {
        interval: 30000
        repeat: true
        running: root.active && (root.waiting.length > 0 || Settings.o.ntWhen === "hours")
        triggeredOnStart: true
        onTriggered: root.clock = new Date()
    }

    // ── Telling
    property var lately: []
    function deliver() {
        root.clock = new Date();
        if (root.held || root.waiting.length === 0)
            return;
        const list = root.waiting;
        root.waiting = [];
        root.lately = list.map(i => ({
                    url: i.url,
                    from: i.from,
                    title: i.title,
                    side: i.side,
                    when: i.when,
                    told: i.told
                })).concat(root.lately).slice(0, 80);
        root.save();
        if (list.length > 3) {
            const card = root.card("SparkFrost", I18n.many("ntMany", list.length), list.slice(0, 5).map(i => i.title).join("\n"), "bell");
            card.actions = [
                {
                    identifier: "open",
                    text: I18n.t(list.length > 8 ? "ntOpenSome" : "ntOpenAll"),
                    invoke: () => list.slice(0, 8).forEach(i => News.open(i.url))
                }
            ];
            Notifs.show(card);
        } else {
            for (const i of list)
                root.show(i);
        }
        if (list.some(i => i.loud))
            Sounds.sign(Settings.o.ntSound, Settings.o.ntVolume);
    }
    function card(from, title, words, glyph) {
        return {
            own: true,
            appName: from,
            summary: title,
            body: words,
            glyph: glyph,
            urgency: 1,
            actions: []
        };
    }
    function show(i) {
        const c = root.card(i.from, i.title, i.words, i.glyph);
        const open = () => {
            News.open(i.url);
            if (i.thread)
                GitHub.read(i.thread);
        };
        if (i.url !== "")
            c.actions = [
                {
                    identifier: "default",
                    text: "",
                    invoke: open
                },
                {
                    identifier: "open",
                    text: I18n.t("ntOpen"),
                    invoke: open
                }
            ].concat(i.thread ? [
                {
                    identifier: "read",
                    text: I18n.t("ghRead"),
                    invoke: () => GitHub.read(i.thread)
                }
            ] : i.glyph === "news" || i.glyph === "star" ? [
                {
                    identifier: "later",
                    text: I18n.t("nwKeep"),
                    invoke: () => {
                        const it = {
                            key: i.from,
                            from: i.from,
                            title: i.title,
                            about: i.words,
                            url: i.url,
                            when: Date.now()
                        };
                        if (!News.keeps(it))
                            News.later(it);
                    }
                }
            ] : []);
        Notifs.show(c);
    }
    // How one looks and sounds (Settings).
    function sample() {
        root.show({
            from: "SparkFrost",
            title: I18n.t("ntSample"),
            words: I18n.t("ntSampleWords"),
            url: "",
            glyph: "star"
        });
        Sounds.sign(Settings.o.ntSound, Settings.o.ntVolume);
    }

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/sparkfrost"
    function save() {
        if (root.sealed || !root.ready || ShellState.retired)
            return;
        // Of places no longer asked, nothing is kept.
        const places = ["git", "yours"].concat(News.asked.map(f => f.url)), t = {};
        for (const k of Object.keys(root.told))
            if (places.includes(k))
                t[k] = root.told[k];
        saved.told = t;
        saved.stars = root.stars;
        saved.waiting = root.waiting;
        file.writeAdapter();
    }
    FileView {
        id: file
        path: root.stateDir + "/alerts.json"
        printErrors: false
        onLoaded: {
            root.told = saved.told ?? {};
            root.stars = saved.stars ?? {};
            root.waiting = Array.from(saved.waiting ?? []).filter(i => i && i.title);
            root.ready = true;
            soon.restart();
        }
        onLoadFailed: error => {
            root.sealed = error !== FileViewError.FileNotFound;
            root.ready = true;
        }
        JsonAdapter {
            id: saved
            property var told: ({})
            property var stars: ({})
            property var waiting: []
        }
    }
}
