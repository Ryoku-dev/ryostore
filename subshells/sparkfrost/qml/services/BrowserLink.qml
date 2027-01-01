pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"

// The browser's half of the player (assets/browser): a small extension with
// which YouTube, Shorts and other music pages take "next" and "previous" and
// say where their cover is, in the background too. A browser only takes one by
// your own hand, so this lays it in a folder of its own, which stays when the
// shell is updated, and takes you to where it is put in.
Singleton {
    id: root

    readonly property string from: decodeURIComponent(String(Qt.resolvedUrl("../assets/browser")).replace(/^file:\/\//, ""))
    // In plain sight: a browser's window for choosing a folder leaves out the
    // hidden ones. The one before was hidden, and may be in use.
    readonly property string where: Quickshell.env("HOME") + "/SparkFrost-browser"
    readonly property string before: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/sparkfrost/browser-link"
    // A browser here has it in and plays something.
    readonly property bool linked: Media.linked
    property bool ready: false
    property bool failed: false

    // Kept as new as the shell, once it has been laid there.
    readonly property string lay: 'cmp -s "$1/page.js" "$2/page.js" && cmp -s "$1/manifest.json" "$2/manifest.json" || { mkdir -p "$2" && cp -f "$1/page.js" "$1/manifest.json" "$2/"; }'

    // Everything up to the two steps a browser keeps for your own hand: the
    // folder laid, the browser in front at its page of extensions, and the
    // folder in the file manager, ready to be dragged over.
    function prepare() {
        maker.run(["sh", "-c", root.lay + ' && printf ok; command -v wtype >/dev/null && printf " keys"; printf "\\n"; xdg-settings get default-web-browser 2>/dev/null', "sh", root.from, root.where], text => {
            const [done, mine] = String(text).split("\n");
            root.ready = done.startsWith("ok");
            root.failed = !root.ready;
            if (!root.ready)
                return;
            root.entry = root.pick(String(mine ?? "").trim().replace(/\.desktop$/, ""));
            root.types = done.endsWith("keys");
            Quickshell.clipboardText = root.page;
            if (!root.entry) {
                root.show();
                return;
            }
            root.known = root.windows();
            root.ticks = 0;
            ShellState.closeAll();
            Quickshell.execDetached(Session.clean(Array.from(root.entry.command).filter(a => !/^%[a-zA-Z]$|^@@u?$/.test(a)).concat("--new-window")));
            wait.restart();
        });
    }
    readonly property string page: "chrome://extensions"
    readonly property var kin: /helium|chrom|brave|vivaldi|microsoft-edge|opera|thorium|cromite/i
    property var entry: null
    property bool types: false
    property var known: []
    property int ticks: 0
    // Yours, if it is one that takes it; else the first one here that does.
    function pick(id) {
        const all = Array.from(DesktopEntries.applications.values).filter(e => e && !e.noDisplay && root.kin.test(e.id) && Array.from(e.categories ?? []).includes("WebBrowser"));
        return all.find(e => e.id === id) ?? all[0] ?? null;
    }
    function windows() {
        return Array.from(ToplevelManager.toplevels?.values ?? []);
    }
    // The address is not taken from a command line, so it is typed, and only
    // into the new window of that browser while it is in front.
    Timer {
        id: wait
        interval: 100
        repeat: true
        property int since: 0
        onTriggered: {
            const w = ToplevelManager.activeToplevel;
            if (++root.ticks > 150) {
                wait.finish();
                return;
            }
            if (!w || root.known.includes(w) || !root.kin.test(w.appId)) {
                wait.since = 0;
                return;
            }
            // It takes a moment to have its address bar.
            if (++wait.since < 12)
                return;
            wait.stop();
            if (root.types)
                hand.run(["wtype", "-s", "60", "-M", "ctrl", "-k", "l", "-m", "ctrl", "-s", "150", root.page, "-s", "150", "-k", "Return", "-s", "700"], () => wait.finish());
            else
                wait.finish();
        }
        function finish() {
            wait.stop();
            wait.since = 0;
            root.show();
        }
    }
    // By name: what opens a folder is a terminal on some computers.
    function show() {
        maker.run(["sh", "-c", 'gdbus call --session --timeout 10 -d org.freedesktop.FileManager1 -o /org/freedesktop/FileManager1 -m org.freedesktop.FileManager1.ShowItems "[\'$2\']" "" || xdg-open "$1"', "sh", root.where, "file://" + encodeURI(root.where).replace(/'/g, "%27")]);
        Quickshell.execDetached(["notify-send", "-a", "SparkFrost", "-t", "60000", I18n.t("mpLink"), I18n.t("mpLinkHand")]);
    }
    Cmd {
        id: maker
    }
    Cmd {
        id: hand
    }
    Timer {
        interval: 15000
        running: true
        onTriggered: fresh.run(["sh", "-c", 'for d in "$2" "$3"; do [ -d "$d" ] || continue; set -- "$1" "$d" "$3"; ' + root.lay + '; done', "sh", root.from, root.where, root.before])
    }
    Cmd {
        id: fresh
    }
}
