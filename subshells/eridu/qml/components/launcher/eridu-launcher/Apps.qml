import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Text
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The installed apps: categories, fuzzy search and the usage order shared with Ryoku's own launchers.
Item {
    id: root
    property string query: ""
    property string tab: "all"
    property var usage: ({})
    property var hidden: []
    property int revision: 0

    readonly property var groups: [
        { key: "all", label: I18n.tr("All"), match: [], tone: Look.voltA },
        { key: "games", label: I18n.tr("Games"), match: ["Game"], tone: Look.elements.fire },
        { key: "web", label: I18n.tr("Web"), match: ["WebBrowser", "Network", "Email", "InstantMessaging"], tone: Look.elements.electric },
        { key: "media", label: I18n.tr("Media"), match: ["AudioVideo", "Audio", "Video", "Graphics"], tone: Look.elements.ether },
        { key: "work", label: I18n.tr("Work"), match: ["Office", "Education", "Science"], tone: Look.elements.ice },
        { key: "code", label: I18n.tr("Code"), match: ["Development", "TerminalEmulator"], tone: Look.elements.physical },
        { key: "tools", label: I18n.tr("Tools"), match: ["Utility", "System", "Settings"], tone: Look.steel }
    ]
    function groupOf(entry) {
        const c = Array.from(entry?.categories ?? []);
        return root.groups.find((g, i) => i > 0 && g.match.some(m => c.includes(m))) ?? root.groups[6];
    }

    readonly property var entries: {
        void root.revision;
        return Array.from(DesktopEntries.applications.values)
            .filter(e => e && !e.noDisplay && !root.hidden.includes(e.id))
            .sort((a, b) => a.name.localeCompare(b.name));
    }
    readonly property var tabs: root.groups.filter((g, i) => i === 0 || root.entries.some(e => root.groupOf(e).key === g.key))

    readonly property var results: {
        const q = root.query.trim();
        if (q.startsWith("=") || q.startsWith(">") || q.startsWith("?")) return [];
        const pool = root.tab === "all" || q ? root.entries : root.entries.filter(e => root.groupOf(e).key === root.tab);
        if (q) return FuzzyRanker.rank(pool, q, root.usage);
        return pool.slice().sort((a, b) => (root.usage[b.id] || 0) - (root.usage[a.id] || 0));
    }

    // ---- sums and the other two prefixes
    readonly property string sum: {
        const q = root.query.trim();
        if (q.startsWith("=")) return q.slice(1).trim();
        return /^[\d\s.,()+\-*\/^%]+$/.test(q) && /\d\s*[+\-*\/^%]\s*[\d(]/.test(q) ? q : "";
    }
    property string answer: ""
    onSumChanged: { root.answer = ""; settle.restart() }
    Timer { id: settle; interval: 70; onTriggered: if (root.sum && !calc.running) { calc.asked = root.sum; calc.running = true } }
    Process {
        id: calc
        property string asked: ""
        command: ["ryoku-cmd-calc", asked]
        stdout: StdioCollector {
            onStreamFinished: {
                if (calc.asked !== root.sum) { settle.restart(); return }
                root.answer = text.trim().replace(/^[=≈]\s*/, "");
            }
        }
    }

    function bump(id) {
        const u = Object.assign({}, root.usage);
        u[id] = (u[id] || 0) + 1;
        root.usage = u;
        store.setText(JSON.stringify(u));
    }
    function run(entry, action) {
        if (!entry) return;
        root.bump(entry.id);
        Ryoku.AppLaunch.run(entry, action ?? null);
    }
    function icon(entry) {
        return entry?.icon ? Ryoku.Icons.path(entry.icon, "application-x-executable") : Ryoku.Icons.path("application-x-executable", true);
    }

    Connections { target: DesktopEntries; function onApplicationsChanged() { root.revision++ } }
    FileView {
        id: store
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/ryoku/launcher-usage.json"
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: { try { root.usage = JSON.parse(text() || "{}") } catch (e) {} }
    }
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/ryoku/launcher.json"
        printErrors: false
        onLoaded: { try { root.hidden = JSON.parse(text()).hiddenApps ?? [] } catch (e) {} }
    }
}
