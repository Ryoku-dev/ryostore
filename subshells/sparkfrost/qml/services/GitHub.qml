pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "GitHubRead.js" as Read

// Your GitHub: the year's squares, your projects, what is open and what is
// new. Asked for only while something shows it (GitHubFace, the news). With
// the gh program signed in, gh asks, with the key it keeps itself: SparkFrost
// never sees one. Without it, only what everybody can see of the name set in
// Settings. Nothing is saved.
Singleton {
    id: root

    property var holders: []
    function hold(who, on) {
        const others = root.holders.filter(h => h !== who);
        root.holders = on ? others.concat([who]) : others;
    }
    readonly property bool wanted: root.holders.length > 0 && !ShellState.retired

    // "" not asked yet | "gh" | "open" (by name) | "none" (neither)
    property string way: ""
    property bool busy: false
    // "" | "offline"
    property string error: ""
    property var data_: null
    property var notes: []
    readonly property bool ready: root.data_ !== null
    readonly property string login: Privacy.on ? Privacy.dots : root.data_?.login ?? ""
    // GitHub's own picture of you; none on stream.
    readonly property string face: Privacy.on ? "" : root.data_?.face ?? ""
    readonly property string name: Privacy.on ? "" : root.data_?.name ?? ""
    readonly property string bio: Privacy.on ? "" : root.data_?.bio ?? ""
    readonly property int stars: root.repos.reduce((n, r) => n + r.stars, 0)
    readonly property string home: root.data_ ? "https://github.com/" + root.data_.login : ""
    readonly property int total: root.data_?.total ?? 0
    readonly property var days: root.data_?.days ?? []
    readonly property int streak: Read.streak(root.days)
    // On stream a private project does not exist.
    function shown(list) {
        return Privacy.on ? list.filter(i => !i.hidden) : list;
    }
    readonly property var repos: root.shown(root.data_?.repos ?? [])
    readonly property var asks: root.shown(root.data_?.asks ?? [])
    readonly property var issues: root.shown(root.data_?.issues ?? [])
    // What waits for you; only an account that is linked knows.
    readonly property var yours: root.way !== "gh" ? [] : Read.yours(root.asks, root.repos, root.shown(root.data_?.given ?? []))
    readonly property var news: root.shown(root.notes)
    readonly property int askCount: Privacy.on ? root.asks.length : root.data_?.askCount ?? 0
    readonly property int issueCount: Privacy.on ? root.issues.length : root.data_?.issueCount ?? 0

    property double askedAt: 0
    onWantedChanged: if (root.wanted && Date.now() - root.askedAt > 600000)
        settle.restart()
    Connections {
        target: Settings.o
        function onGhNameChanged() {
            if (root.way === "gh")
                return;
            root.data_ = null;
            if (root.wanted)
                settle.restart();
        }
    }
    // The desktop comes first; and a name is typed letter by letter.
    Timer {
        id: settle
        interval: 1500
        onTriggered: root.refresh()
    }
    // Rarely, and never in game mode: nobody looks at the desktop then.
    Timer {
        interval: 60000
        repeat: true
        // Somebody who waits for news (Alerts) is not on the desktop.
        readonly property bool steady: root.holders.includes("alerts")
        running: root.wanted && !ShellState.quiet && (steady || !ShellState.covered)
        onTriggered: if (Date.now() - root.askedAt > (root.error !== "" ? 120000 : root.way === "open" ? 1800000 : Math.min(600000, steady ? Settings.o.ntEvery * 60000 - 5000 : 600000)))
            root.refresh()
    }

    // The name it was asked for: another may be typed while it is away.
    property string askedFor: ""
    readonly property bool stale: root.way !== "gh" && root.askedFor !== Settings.o.ghName
    function rest() {
        root.busy = false;
        if (root.stale && root.wanted)
            settle.restart();
    }
    function refresh(once) {
        if (root.busy || !root.wanted && !once)
            return;
        root.askedAt = Date.now();
        root.askedFor = Settings.o.ghName;
        root.busy = true;
        // gh says nothing at all when nobody is signed in.
        main.run(["sh", "-c", "command -v gh >/dev/null 2>&1 || { echo none; exit; }; gh auth token >/dev/null 2>&1 || { echo none; exit; }; GH_PROMPT_DISABLED=1 timeout 25 gh api graphql -f query=\"$1\" 2>/dev/null || echo offline", "sh", Read.QUERY], text => root.heard(String(text ?? "")));
    }
    function heard(text) {
        const a = Read.answer(text);
        if (a) {
            root.way = "gh";
            root.error = "";
            root.data_ = a;
            root.busy = false;
            const asked = new Date().toISOString();
            side.run(["sh", "-c", "GH_PROMPT_DISABLED=1 timeout 25 gh api 'notifications?per_page=30' 2>/dev/null"], t => {
                const n = Read.news(String(t ?? ""));
                if (!n)
                    return;
                root.notesAt = asked;
                // One put away a moment ago may still be in the answer.
                root.notes = n.filter(i => !root.put.includes(i.thread + i.when));
            });
            return;
        }
        if (text.trim() !== "none") {
            root.rest();
            root.error = "offline";
            return;
        }
        root.notes = [];
        const who = Read.name(root.askedFor);
        if (who === "") {
            root.way = "none";
            root.data_ = null;
            root.error = "";
            root.rest();
            return;
        }
        root.way = "open";
        root.gather(who);
    }
    // By name: the page with the squares, the projects, what is open.
    function gather(who) {
        const curl = ["curl", "-sfL", "--proto", "=https", "--max-time", "15", "--max-filesize", "3000000"];
        main.run(curl.concat(["https://github.com/users/" + who + "/contributions"]), page => {
            const s = Read.squares(page);
            if (s.days.length === 0) {
                root.rest();
                root.error = "offline";
                return;
            }
            // GitHub answers a stranger only so often: what it holds back now
            // stays as it was.
            const was = root.data_?.login === who ? root.data_ : null;
            // Not from inside this one's end: it is still closing.
            Qt.callLater(() => main.run(curl.concat(["https://api.github.com/users/" + who + "/repos?sort=pushed&per_page=30"]), list => {
                    const r = Read.repos(list) ?? was?.repos ?? [];
                    Qt.callLater(() => main.run(curl.concat(["https://api.github.com/search/issues?q=author:" + who + "+is:open&sort=updated&per_page=30"]), open => {
                            const o = Read.found(open) ?? (was ? was.asks.concat(was.issues) : []);
                            const asks = o.filter(i => i.kind === "pull"), issues = o.filter(i => i.kind === "issue");
                            Qt.callLater(() => main.run(curl.concat(["https://api.github.com/users/" + who]), text => {
                            const p = Read.person(text) ?? was ?? {};
                            root.rest();
                            root.error = "";
                            if (root.stale)
                                return;
                            root.data_ = {
                                login: who,
                                face: "https://avatars.githubusercontent.com/" + who + "?size=230",
                                name: p.name ?? "",
                                bio: p.bio ?? "",
                                followers: p.followers ?? 0,
                                following: p.following ?? 0,
                                starred: 0,
                                given: [],
                                total: s.total,
                                days: s.days,
                                repos: r,
                                repoCount: r.length,
                                asks: asks,
                                askCount: asks.length,
                                issues: issues,
                                issueCount: issues.length
                            };
                            }));
                        }));
                }));
        });
    }

    // ── What is new, once it was seen: GitHub itself is told, by gh.
    property string notesAt: ""
    property var put: []
    function read(item) {
        if (root.way !== "gh" || !item || item.thread === "")
            return;
        root.put = root.put.concat([item.thread + item.when]).slice(-60);
        root.notes = root.notes.filter(n => n.thread !== item.thread);
        Quickshell.execDetached(["sh", "-c", "GH_PROMPT_DISABLED=1 timeout 25 gh api -X PATCH \"notifications/threads/$1\" >/dev/null 2>&1", "sh", item.thread]);
    }
    // All of them, up to the last look: what came since stays.
    function readAll() {
        if (root.way !== "gh" || root.notesAt === "")
            return;
        root.put = root.put.concat(root.notes.map(n => n.thread + n.when)).slice(-60);
        root.notes = [];
        Quickshell.execDetached(["sh", "-c", "GH_PROMPT_DISABLED=1 timeout 25 gh api -X PUT notifications -f last_read_at=\"$1\" >/dev/null 2>&1", "sh", root.notesAt]);
    }

    // ── The ways in: GitHub's own pages, a press away.
    readonly property var doors: [["plus", "ghNew", "new"], ["bell", "ghInbox", "notifications"], ["pull", "ghMine", "pulls"], ["issue", "ghMyIssues", "issues"], ["star", "ghStars", "stars"], ["note", "ghGist", "https://gist.github.com/"], ["flame", "ghTrending", "trending"], ["terminal", "ghSpaces", "codespaces"], ["lock", "ghKeys", "settings/keys"], ["gear", "ghSettings", "settings/profile"]].map(d => ({
                icon: d[0],
                label: I18n.t(d[1]),
                url: d[2] === "stars" && root.home !== "" ? root.home + "?tab=stars" : d[2].startsWith("https:") ? d[2] : "https://github.com/" + d[2]
            }))
    function seek(text) {
        const u = Read.sought(text);
        if (u !== "")
            Qt.openUrlExternally(u);
        return u !== "";
    }

    // ── Linking an account: the gh program does it, with a code you type on
    // GitHub's own page, and keeps the key itself.
    // "" | "asking" | "code" | "failed" | "missing" (no gh here)
    property string link: ""
    property bool anew: false
    property string code: ""
    function connect() {
        if (linker.running) {
            // Given up a moment ago and not gone yet: as soon as it is.
            root.anew = root.link === "";
            return;
        }
        root.code = "";
        root.link = "asking";
        linker.running = true;
    }
    function giveUp() {
        root.link = "";
        root.code = "";
        root.anew = false;
        linker.running = false;
    }
    function copy(text) {
        // The desktop never has the keyboard, and only who has it may copy.
        Quickshell.execDetached(["sh", "-c", "printf %s \"$1\" | wl-copy >/dev/null 2>&1", "sh", text]);
    }
    function enterCode() {
        root.copy(root.code);
        Qt.openUrlExternally("https://github.com/login/device");
    }
    Process {
        id: linker
        command: ["sh", "-c", `command -v gh >/dev/null 2>&1 || exit 3
gh auth token >/dev/null 2>&1 && exit 0
exec env NO_COLOR=1 GH_BROWSER=true BROWSER=true timeout 900 gh auth login --hostname github.com --git-protocol https --skip-ssh-key --web 2>&1 </dev/null`]
        stdout: SplitParser {
            onRead: line => {
                const c = Read.code(line);
                if (c === "" || root.link !== "asking")
                    return;
                root.code = c;
                root.link = "code";
            }
        }
        onExited: exit => {
            // Given up: nothing to say.
            if (root.link === "") {
                if (root.anew)
                    Qt.callLater(root.connect);
                root.anew = false;
                return;
            }
            root.code = "";
            root.link = exit === 0 ? "" : exit === 3 ? "missing" : "failed";
            if (exit === 0)
                root.refresh(true);
        }
    }
    function open(url) {
        const u = Read.own(url);
        if (u !== "")
            Qt.openUrlExternally(u);
    }
    // "3 h", "5 d": how long ago.
    function ago(when) {
        const s = (Date.now() - Date.parse(when)) / 1000;
        if (!(s >= 0))
            return "";
        const pick = s < 3600 ? [Math.max(1, s / 60), "agoMin"] : s < 86400 ? [s / 3600, "agoHour"] : s < 86400 * 45 ? [s / 86400, "agoDay"] : s < 86400 * 365 ? [s / 86400 / 30.4, "agoMonth"] : [s / 86400 / 365, "agoYear"];
        const n = Math.floor(pick[0]);
        return n === 1 && /Month|Year/.test(pick[1]) ? I18n.t(pick[1] + "1") : I18n.t(pick[1]).replace("%1", n);
    }

    Cmd {
        id: main
    }
    Cmd {
        id: side
    }
}
