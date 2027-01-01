pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "NewsRead.js" as Read

// The news on the desktop: the feeds chosen in Settings, read from their own
// sites every half an hour while the news are on the screen, or while you want
// to be told of them (Alerts), and at no other time. Nothing about you goes
// with the question. What you keep for later, and when you last looked, is in
// news.json beside the shell's state.
Singleton {
    id: root

    readonly property var feeds: [
        {
            id: "ryoku",
            name: "Ryoku",
            url: "https://github.com/Ryoku-dev/ryoku/releases.atom"
        },
        {
            id: "github",
            name: "GitHub",
            url: ""
        },
        {
            id: "hyprland",
            name: "Hyprland",
            url: "https://hypr.land/rss.xml"
        },
        {
            id: "quickshell",
            name: "Quickshell",
            url: "https://github.com/quickshell-mirror/quickshell/tags.atom"
        },
        {
            id: "cachyos",
            name: "CachyOS",
            url: "https://cachyos.org/rss.xml"
        },
        {
            id: "kde",
            name: "KDE",
            url: "https://kde.org/announcements/index.xml"
        },
        {
            id: "gaming",
            name: "GamingOnLinux",
            url: "https://www.gamingonlinux.com/article_rss.php"
        },
        {
            id: "proton",
            name: "Proton GE",
            url: "https://github.com/GloriousEggroll/proton-ge-custom/releases.atom"
        },
        {
            id: "steam",
            name: "Steam",
            url: "https://store.steampowered.com/feeds/news/"
        },
        {
            id: "free",
            name: I18n.t("nwFree"),
            url: "https://www.gamerpower.com/rss/giveaways"
        },
        {
            id: "phoronix",
            name: "Phoronix",
            url: "https://www.phoronix.com/rss.php"
        },
        {
            id: "arch",
            name: "Arch Linux",
            url: "https://archlinux.org/feeds/news/"
        },
        {
            id: "lwn",
            name: "LWN",
            url: "https://lwn.net/headlines/newrss"
        },
        {
            id: "hacker",
            name: "Hacker News",
            url: "https://news.ycombinator.com/rss"
        }
    ]
    readonly property bool wanted: root.holders.length > 0 && !ShellState.retired
    property var holders: []
    // The pointer is on the field for a new site.
    property bool under: false
    function hold(who, on) {
        const others = root.holders.filter(h => h !== who);
        root.holders = on ? others.concat([who]) : others;
    }
    readonly property bool withGit: Settings.o.newsFrom.includes("github")
    readonly property bool gitting: root.wanted && root.withGit
    onGittingChanged: GitHub.hold(root, root.gitting)

    // address → { items, name }
    property var got: ({})
    readonly property var asked: root.feeds.filter(f => f.url !== "" && Settings.o.newsFrom.includes(f.id)).map(f => ({
                name: f.name,
                url: f.url
            })).concat(root.sites)
    // Your own: any page's address; where its news are is found by itself.
    readonly property var sites: Array.from(Settings.o.newsOwn).map(u => Read.page(u)).filter(u => u !== "").slice(0, root.mostSites).map(u => ({
                name: Read.host(u) === "github.com" || Read.host(u) === "reddit.com" ? u.split("/").filter(p => p !== "").slice(-1)[0] : root.got[u]?.name || Read.host(u),
                url: u
            }))
    readonly property int mostSites: 12
    // What one of them has, newest first; "" is all of them.
    function ofSite(url) {
        return Read.woven(root.sites.filter(s => url === "" || s.url === url).map(s => (root.got[s.url]?.items ?? []).map(i => Object.assign({}, i, {
                        key: s.url,
                        from: s.name
                    }))));
    }
    // "reading", "none" or "good".
    function how(url) {
        return (root.got[url]?.items ?? []).length > 0 ? "good" : root.pages[url] && !root.missed.includes(url) ? "watched" : root.missed.includes(url) ? "none" : "reading";
    }
    function addSite(text) {
        const u = Read.typed(text), own = Array.from(Settings.o.newsOwn);
        if (u === "" || own.length >= root.mostSites && !own.includes(u))
            return "";
        if (!own.includes(u))
            Settings.o.newsOwn = own.concat([u]);
        // At once, before any other.
        root.missed = root.missed.filter(m => m !== u);
        if (!root.got[u] && u !== root.asking)
            root.queue = [u].concat(root.queue.filter(q => q !== u));
        Qt.callLater(root.go);
        return u;
    }
    function dropSite(url) {
        Settings.o.newsOwn = Array.from(Settings.o.newsOwn).filter(u => Read.page(u) !== url);
        root.queue = root.queue.filter(u => u !== url);
    }
    // On stream your own GitHub is nobody's news.
    readonly property var items: Read.woven(root.asked.map(f => (root.got[f.url]?.items ?? []).map(i => Object.assign({}, i, {
                    key: f.url,
                    from: f.name
                }))).concat([!root.withGit || Privacy.on ? [] : GitHub.news.map(n => ({
                    key: "github",
                    from: "GitHub",
                    title: n.title,
                    about: n.place,
                    url: n.url,
                    when: Date.parse(n.when) || 0
                }))]))
    // Worth more than the rest: your words, or something you have to do.
    readonly property var words: Array.from(Settings.o.newsWords).map(w => String(w).trim()).filter(w => w !== "").slice(0, 40)
    readonly property var special: root.items.filter(i => i.key !== "github" && Read.special(i, root.words) !== "")
    function why(item) {
        return Read.special(item, root.words);
    }
    function addWord(text) {
        const w = String(text).trim().slice(0, 60), own = root.words;
        if (w === "" || own.length >= 40 || own.some(o => o.toLowerCase() === w.toLowerCase()))
            return false;
        Settings.o.newsWords = own.concat([w]);
        return true;
    }
    function dropWord(w) {
        Settings.o.newsWords = root.words.filter(o => o !== w);
    }

    // ── Kept for later
    property var kept: []
    function keeps(item) {
        return root.kept.some(k => (k.url || k.title) === (item.url || item.title));
    }
    function later(item) {
        const on = root.keeps(item);
        root.kept = on ? root.kept.filter(k => (k.url || k.title) !== (item.url || item.title)) : [{
                key: item.key,
                from: item.from,
                title: item.title,
                about: item.about,
                url: item.url,
                pic: item.pic ?? "",
                when: item.when
            }].concat(root.kept).slice(0, 200);
        root.save();
        return !on;
    }

    readonly property bool busy: root.queue.length > 0 || root.asking !== ""
    property var missed: []
    property int tries: 0
    property double triedAt: 0
    // Which one the card shows (NewsFace).
    property int at: 0
    readonly property bool ready: root.items.length > 0

    // What came since you last looked at the whole list.
    property double seenAt: Date.now() - 6 * 3600 * 1000
    readonly property int fresh: root.items.filter(i => i.when > root.seenAt).length
    function seen() {
        root.seenAt = Date.now();
        root.save();
    }

    // ── What outlives a restart
    property bool sealed: true
    // When a thing with no date of its own was first there: { url: { item: ms } }.
    property var born: ({})
    // Pages watched by their words: { url: { print, next, at: [ms] } }.
    property var pages: ({})
    function save() {
        if (root.sealed || ShellState.retired)
            return;
        const mine = o => {
            const out = {};
            for (const k of Object.keys(o))
                if (root.asked.some(f => f.url === k))
                    out[k] = o[k];
            return out;
        };
        saved.seenAt = root.seenAt;
        saved.kept = root.kept;
        saved.born = mine(root.born);
        saved.pages = mine(root.pages);
        file.writeAdapter();
    }
    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/sparkfrost/news.json"
        printErrors: false
        onLoaded: {
            try {
                JSON.parse(file.text());
            } catch (e) {
                Quickshell.execDetached(["cp", "-p", file.path, file.path + ".broken"]);
            }
            if (saved.seenAt > 0 && saved.seenAt <= Date.now())
                root.seenAt = saved.seenAt;
            root.kept = Array.from(saved.kept ?? []).filter(k => k && k.title);
            root.born = saved.born ?? {};
            root.pages = saved.pages ?? {};
            root.sealed = false;
        }
        onLoadFailed: error => root.sealed = error !== FileViewError.FileNotFound
        JsonAdapter {
            id: saved
            property real seenAt: 0
            property var kept: []
            property var born: ({})
            property var pages: ({})
        }
    }

    property double askedAt: 0
    property var queue: []
    readonly property string which: root.asked.map(f => f.url).join("\n")
    onWhichChanged: if (root.wanted)
        settle.restart()
    onWantedChanged: if (root.wanted && Date.now() - root.askedAt > 900000)
        settle.restart()
    Timer {
        id: settle
        interval: 2000
        onTriggered: {
            if (Date.now() - root.askedAt > 900000)
                return root.refresh();
            // One more was chosen: only that one is asked.
            root.queue = root.queue.concat(root.asked.map(f => f.url).filter(u => !root.got[u] && !root.missed.includes(u) && !root.queue.includes(u) && u !== root.asking));
            root.go();
        }
    }
    Timer {
        interval: 60000
        repeat: true
        // Who waits to be told (Alerts) is not on the desktop.
        readonly property bool steady: root.holders.includes("alerts")
        running: root.wanted && !ShellState.quiet && (steady || !ShellState.covered)
        onTriggered: {
            if (Date.now() - root.askedAt > (steady ? Math.min(1800000, Settings.o.ntEvery * 60000 - 5000) : 1800000))
                root.refresh();
            else if (root.missed.length > 0 && Date.now() - root.triedAt > 180000 * Math.pow(2, root.tries))
                root.again();
        }
    }
    // Only those that did not answer, and each time after a longer while.
    function again() {
        root.triedAt = Date.now();
        root.tries++;
        root.queue = root.queue.concat(root.missed.filter(u => root.asked.some(f => f.url === u) && !root.queue.includes(u) && u !== root.asking));
        root.missed = [];
        root.go();
    }
    function refresh() {
        if (!root.wanted)
            return;
        root.askedAt = root.triedAt = Date.now();
        root.tries = 0;
        root.missed = [];
        root.queue = root.asked.map(f => f.url);
        root.go();
    }
    // Where the news of an address turned out to be: { url, page } with `page`
    // for one that has only its headings.
    property var ways: ({})
    // The one being asked, until it is known or given up.
    property string asking: ""
    // One after another.
    function go() {
        if (root.asking !== "" || root.queue.length === 0)
            return;
        const url = root.queue[0], way = root.ways[url];
        root.queue = root.queue.slice(1);
        root.asking = url;
        root.printed = "";
        root.ask(url, way ? way.url : Read.known(url) || url, way ? [] : null, way?.page ?? false, []);
    }
    // `next`: where else to look, null while that is not known; `spare`: the
    // headings of the page itself, if nothing better comes.
    function ask(url, asked, next, asPage, spare) {
        root.fetched(asked, 5, (text, from) => {
            const items = asPage ? Read.headings(text, from) : Read.read(text, "");
            if (items.length > 0)
                return root.keep(url, items, asPage ? "" : Read.titleOf(text), asked, asPage);
            const own = root.sites.some(s => s.url === url), first = next === null;
            if (first && own) {
                const feed = text === "" ? "" : Read.feedOf(text, from);
                // Its own address again would be asked without end.
                next = (feed !== "" && feed !== from && feed !== url ? [feed] : []).concat(asked !== url ? [url] : Read.guesses(url));
                spare = asked === url ? Read.headings(text, from) : [];
                root.printed = asked === url ? Read.print(text) : "";
            }
            if (next !== null && next.length > 0)
                return Qt.callLater(root.ask, url, next[0], next[0] === url && asked !== url ? null : next.slice(1), false, spare);
            if (spare.length > 0)
                return root.keep(url, spare, "", url, true);
            const w = Object.assign({}, root.ways);
            delete w[url];
            root.ways = w;
            if (own && root.printed !== "")
                return root.watch(url, root.printed);
            root.missed = root.missed.concat([url]);
            root.next();
        });
    }
    // A page's text and the address it was at in the end. Each step it is sent
    // on to must be out on the web too, or on the same machine.
    function fetched(from, hops, then) {
        fetch.run(["curl", "-sf", "--proto", "=https", "--max-time", "12", "--max-filesize", "3000000", "-A", "Mozilla/5.0 (compatible; feed reader)", "-w", "\n%{redirect_url}", from], text => {
            const all = String(text ?? ""), end = all.lastIndexOf("\n"), on = all.slice(end + 1).trim();
            if (end < 0 || on === "")
                return then(all.slice(0, Math.max(0, end)), from);
            const to = Read.host(on) === Read.host(from) ? Read.page(on) : Read.outside(on);
            if (to === "" || hops <= 0)
                return then("", from);
            Qt.callLater(root.fetched, to, hops - 1, then);
        });
    }
    // Nothing on it to list: its words are watched. Changed only when a second
    // look finds the same new ones, so that a page that is never twice the
    // same says nothing.
    property string printed: ""
    function watch(url, now) {
        const all = Object.assign({}, root.pages), p = Object.assign({
            print: now,
            next: "",
            at: []
        }, all[url]);
        if (p.print !== now) {
            if (p.next === now) {
                p.print = now;
                p.next = "";
                p.at = [Date.now()].concat(p.at).slice(0, 8);
            } else {
                p.next = now;
            }
        } else {
            p.next = "";
        }
        all[url] = p;
        root.pages = all;
        const g = Object.assign({}, root.got);
        g[url] = {
            items: p.at.map(ms => ({
                        from: "",
                        title: I18n.t("nwChanged").replace("%1", Read.host(url)),
                        about: "",
                        url: url,
                        when: ms
                    })),
            name: ""
        };
        root.got = g;
        root.save();
        root.next();
    }
    function keep(url, items, name, from, asPage) {
        if (items.some(i => i.when === 0)) {
            // No dates: new is what was not there before.
            const was = root.born[url], now = {};
            items = items.map(i => {
                if (i.when > 0)
                    return i;
                const k = i.url || i.title;
                now[k] = was ? was[k] ?? Date.now() : 0;
                return Object.assign({}, i, {
                    when: now[k]
                });
            });
            root.born = Object.assign({}, root.born, {
                [url]: now
            });
            root.save();
        }
        const g = Object.assign({}, root.got), w = Object.assign({}, root.ways);
        g[url] = {
            items: items,
            name: name
        };
        w[url] = {
            url: from,
            page: asPage
        };
        root.got = g;
        root.ways = w;
        root.next();
    }
    Cmd {
        id: fetch
    }
    // This address is done with; the next one.
    function next() {
        root.asking = "";
        Qt.callLater(root.go);
    }
    function open(url) {
        const u = Read.page(url);
        if (u !== "")
            Qt.openUrlExternally(u);
    }
    function valid(url) {
        return Read.typed(url) !== "";
    }
}
