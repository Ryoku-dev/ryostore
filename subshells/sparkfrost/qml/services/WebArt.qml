pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "MediaMatch.js" as Match
import "../common"

// The page behind a song in a Chromium browser. Those send a cover the size
// of a stamp (about 150 px) and no address, so no sharper one can be asked
// for. With Settings → Sound → "Sharp covers from the browser" on (off by
// default), the page is found on this computer, by its title, in the
// browser's own history; from a YouTube page comes the video's picture, from
// a SoundCloud page its cover. The history is only read, only for that one
// title, and nothing of it is kept or sent.
Singleton {
    id: root

    // title → { url, fallback }; an empty url while, or when, nothing is found.
    property var known: ({})
    property var line: []
    property bool busy: false

    function pictureFor(title) {
        return Settings.o.webCovers && title ? (root.known[title] ?? null) : null;
    }
    function ask(title) {
        if (!Settings.o.webCovers || !title || root.known[title] !== undefined)
            return;
        root.learn(title, null);
        root.line.push({
            title: title,
            tries: 0
        });
        root.pump();
    }
    function learn(title, picture) {
        const next = {};
        // The last few songs are enough.
        for (const k of Object.keys(root.known).slice(-11))
            next[k] = root.known[k];
        next[title] = picture;
        root.known = next;
    }
    function pump() {
        if (root.busy || root.line.length === 0)
            return;
        const job = root.line.shift();
        root.busy = true;
        finder.run(["python3", "-I", "-c", root.script, job.title], out => {
            const url = String(out).trim();
            const id = Match.youtubeId(url);
            if (id !== "")
                root.learn(job.title, Match.sharpArt(Match.youtubeThumb(url)));
            else if (url.startsWith("https://"))
                root.learn(job.title, Match.sharpArt(url));
            else if (job.tries < 2 && Settings.o.webCovers) {
                // A page just opened reaches the history a few seconds later.
                job.tries++;
                again.jobs.push(job);
                again.restart();
            }
            root.busy = false;
            Qt.callLater(root.pump);
        });
    }
    Timer {
        id: again
        property var jobs: []
        interval: 6000
        onTriggered: {
            root.line = root.line.concat(again.jobs);
            again.jobs = [];
            root.pump();
        }
    }
    Connections {
        target: Settings.o
        function onWebCoversChanged() {
            root.known = {};
            root.line = [];
        }
    }

    // Chromium keeps a lock on the file while it runs; "immutable" reads it
    // as it is. SoundCloud says itself which picture a page has.
    readonly property string script: `
import glob, json, os, sqlite3, sys, urllib.parse, urllib.request
title = sys.argv[1]
home = os.path.expanduser("~")
roots = [os.environ.get("XDG_CONFIG_HOME") or home + "/.config", home + "/.var/app/*/config"]
files = []
for r in roots:
    for depth in ("/*/Default/History", "/*/Profile */History", "/*/*/Default/History", "/*/*/Profile */History"):
        files += glob.glob(r + depth)
def age(f):
    try:
        return os.path.getmtime(f)
    except OSError:
        return 0
files = sorted(set(files), key=age, reverse=True)[:6]
best = (0, "")
like = title.replace("!", "!!").replace("%", "!%").replace("_", "!_")
for f in files:
    try:
        db = sqlite3.connect("file:" + urllib.parse.quote(f) + "?mode=ro&immutable=1", uri=True, timeout=1)
        for t, u in db.execute(
            "select last_visit_time, url from urls where (title = ? or title = ? or title like ? escape '!' or title like ? escape '!')"
            " and (url like 'https://www.youtube.com/%' or url like 'https://music.youtube.com/watch%' or url like 'https://soundcloud.com/%')"
            " order by last_visit_time desc limit 1", (title, title + " - YouTube", "(%) " + like + " - YouTube", "%" + like + " by %SoundCloud")):
            best = max(best, (t, u))
        db.close()
    except Exception:
        pass
url = best[1]
if url.startswith("https://soundcloud.com/"):
    try:
        q = "https://soundcloud.com/oembed?format=json&url=" + urllib.parse.quote(url.split("?")[0], safe="")
        url = json.load(urllib.request.urlopen(q, timeout=6)).get("thumbnail_url") or ""
    except Exception:
        url = ""
print(url)
`

    Cmd {
        id: finder
    }
}
