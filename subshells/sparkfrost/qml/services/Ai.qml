pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../common"
import "AiList.js" as List
import "AiAsk.js" as Ask

// The AI programs on this computer: which there are, which run, how much of
// their limits is spent, and what they ask of you.
//
// The limits come from Ryoku's own collectors, which write one small file
// each (~/.cache/claude-usage.json and so on); the shell reads those numbers
// and never an account, a key or a conversation. Questions and news come from
// Claude Code and Codex once you tie them to the shell (ai-link.py adds our
// line to their hooks): they arrive on a socket in your own runtime folder.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string linker: String(Qt.resolvedUrl("ai-link.py")).replace("file://", "")
    // What it puts in your own folder, for the programs to run.
    readonly property string hook: String(Qt.resolvedUrl("ai-hook.py")).replace("file://", "")

    // Somebody looks: the panel, or the settings page.
    property int watchers: 0
    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
        if (root.watchers > 0) {
            root.find();
            root.freshen(60);
        }
    }
    readonly property bool shown: Settings.o.barAi && root.list.length > 0
    readonly property bool active: !ShellState.retired && (root.watchers > 0 || (root.shown && !AmbientClock.resting && !ShellState.quiet))

    // ── Which there are
    property var bins: ({})
    property bool looked: false
    readonly property var entries: DesktopEntries.applications.values.filter(e => e && !e.noDisplay && e.name)
    readonly property var all: {
        const own = Array.from(Settings.o.aiOwn ?? []), out = [], taken = [];
        for (const k of List.KNOWN) {
            const entry = List.entryOf(k, root.entries), bin = k.bins.map(b => root.bins[b]).find(p => !!p) ?? "";
            if (!entry && bin === "")
                continue;
            if (entry)
                taken.push(entry.id);
            out.push(root.made(k, entry, bin));
        }
        for (const o of own) {
            const entry = o?.app ? root.entries.find(e => e.id === o.app) ?? null : null;
            if (o?.app ? !entry || taken.includes(o.app) : !o?.cmd)
                continue;
            const word = String(o.cmd ?? "").split(" ")[0];
            out.push(root.made({
                id: "own:" + (o.app || o.cmd),
                name: o.name || entry?.name || word,
                kind: entry ? "app" : "cli",
                bins: entry ? [] : [word.split("/").pop()],
                own: true,
                cmd: o.cmd ?? ""
            }, entry, root.bins[word] ?? ""));
        }
        return out;
    }
    readonly property var list: root.all.filter(a => !Array.from(Settings.o.aiHidden).includes(a.id))
    // Programs that call themselves AI and are not in the list.
    readonly property var guesses: {
        const have = root.all.map(a => a.entry?.id ?? "");
        return root.entries.filter(e => !have.includes(e.id) && !e.runInTerminal && List.looksLike(e)).slice(0, 8);
    }
    function made(k, entry, bin) {
        const doors = (k.doors ?? []).map(d => ({
                    label: I18n.t(d[0]),
                    icon: d[1],
                    args: d[2]
                }));
        // Its own shortcuts, as its desktop entry gives them.
        if (doors.length === 0 && entry)
            for (const a of Array.from(entry.actions ?? []).slice(0, 3))
                doors.push({
                    label: a.name,
                    icon: "chevron-right",
                    action: a
                });
        return {
            id: k.id,
            name: k.name,
            mark: k.mark ?? "",
            icon: entry?.icon || k.icon || "",
            kind: k.kind,
            entry: entry,
            bin: bin,
            bins: k.bins,
            run: k.run ?? [],
            cmd: k.cmd ?? "",
            own: k.own === true,
            limits: k.limits ?? "",
            link: k.link ?? "",
            doors: doors
        };
    }
    function find() {
        probe.run(["sh", "-c", List.PROBE, "sh"].concat(List.bins(Array.from(Settings.o.aiOwn ?? []))), out => {
            const got = List.readProbe(out);
            if (JSON.stringify(got) !== JSON.stringify(root.bins))
                root.bins = got;
            root.looked = true;
            root.see();
        });
    }
    Connections {
        target: Settings.o
        function onAiOwnChanged() {
            root.find();
        }
    }
    Component.onCompleted: later.start()
    Timer {
        // Not among what the bar needs at once.
        id: later
        interval: 2500
        onTriggered: {
            root.find();
            link.run(["python3", root.linker, "state"], root.linked);
        }
    }
    Cmd {
        id: probe
    }

    function add(item) {
        const key = item.app || item.cmd, rest = Array.from(Settings.o.aiOwn ?? []).filter(o => (o.app || o.cmd) !== key);
        Settings.o.aiOwn = rest.concat([item]);
    }
    function forget(id) {
        Settings.o.aiOwn = Array.from(Settings.o.aiOwn ?? []).filter(o => "own:" + (o.app || o.cmd) !== id);
    }
    function hide(id, on) {
        const rest = Array.from(Settings.o.aiHidden).filter(k => k !== id);
        Settings.o.aiHidden = on ? rest.concat([id]) : rest;
    }

    // ── Which run
    property var alive: []
    function see() {
        if (root.list.length === 0)
            return;
        seer.run(["sh", "-c", List.RUNNING, "sh", [].concat(...root.list.map(a => a.bins)).join(" ")], out => {
            const got = String(out).split("\n").filter(w => w !== "").sort();
            if (got.join() !== root.alive.join())
                root.alive = got;
        });
    }
    Cmd {
        id: seer
    }
    Timer {
        interval: root.watchers > 0 ? 4000 : 20000
        repeat: true
        running: root.active && root.list.length > 0
        triggeredOnStart: true
        onTriggered: root.see()
    }
    function windowsOf(a) {
        return a.entry ? Apps.windowsOf({
            kind: "app",
            entry: a.entry
        }) : [];
    }
    function runs(a) {
        return root.windowsOf(a).length > 0 || a.bins.some(b => root.alive.includes(b));
    }
    readonly property var running: root.list.filter(a => root.runs(a))
    onRunningChanged: {
        // The one started last is the one in use.
        const ids = root.running.map(a => a.id), fresh = ids.find(id => !root.before.includes(id));
        if (fresh && root.before.length > 0)
            Settings.o.aiLast = fresh;
        root.before = ids;
    }
    property var before: []
    readonly property var current: {
        const last = root.list.find(a => a.id === Settings.o.aiLast) ?? null;
        if (last && root.running.includes(last))
            return last;
        return root.running.find(a => root.limits[a.limits]) ?? root.running[0] ?? last ?? root.list.find(a => root.limits[a.limits]) ?? root.list[0] ?? null;
    }

    // ── Starting one
    function open(a, door) {
        if (!a)
            return;
        Settings.o.aiLast = a.id;
        soon.restart();
        if (door?.action) {
            Apps.start(a.entry, door.action, []);
            return;
        }
        if (a.kind === "app" || a.kind === "local") {
            const win = door || a.run.length > 0 ? null : root.windowsOf(a)[0];
            if (win) {
                win.window.activate();
                return;
            }
            const args = door?.args ?? a.run;
            if (args.length === 0 && a.entry) {
                Apps.start(a.entry, null, []);
                return;
            }
            if (a.bin !== "")
                Quickshell.execDetached(Session.clean([a.bin].concat(args)));
            else if (args.length === 1 && /^[a-z]+:\/\//.test(args[0]))
                Quickshell.execDetached(Session.clean(["xdg-open", args[0]]));
            else if (a.entry)
                Apps.start(a.entry, null, []);
            return;
        }
        const line = a.cmd !== "" ? ["sh", "-c", a.cmd] : a.kind === "localcli" ? ["sh", "-c", "\"$1\" list; exec \"${SHELL:-sh}\"", "sh", a.bin] : [a.bin].concat(door?.args ?? a.run);
        Quickshell.execDetached({
            command: Session.clean(Session.inTerminal(line)),
            workingDirectory: root.placeOf(a) || root.home || "/"
        });
    }
    // The folder it last worked in, where that is known.
    function placeOf(a) {
        const s = Object.values(root.sessions).filter(s => s.from === a.link).sort((x, y) => y.at - x.at)[0];
        return a.link !== "" && s ? s.cwd : "";
    }
    Timer {
        id: soon
        interval: 1500
        onTriggered: root.see()
    }

    // You look at the Claude app: its cards are seen.
    readonly property bool facing: /^(com\.anthropic\.claude|claude-desktop)$/i.test(ToplevelManager.activeToplevel?.appId ?? "")
    onFacingChanged: if (root.facing)
        Notifs.popups.filter(n => Notifs.ofClaude(n)).forEach(n => Notifs.dismissPopup(n))
    // Its own way to the conversation, and its window to the front.
    function face(action) {
        action?.invoke();
        const app = root.all.find(a => a.id === "claude");
        const win = app ? root.windowsOf(app)[0] : null;
        if (win)
            win.window.activate();
        else if (!action && app)
            root.open(app, null);
    }

    // ── Limits
    property var limits: ({})
    property var readAt: ({})
    property real now: Math.floor(Date.now() / 1000)
    readonly property var kinds: ["claude", "codex", "opencode", "grok"].filter(k => root.list.some(a => a.limits === k))
    // Once for each: Claude and Claude Code spend from the same one.
    readonly property var spent: root.kinds.filter(k => root.limits[k]).map(k => Object.assign({
            ai: root.running.find(a => a.limits === k) ?? root.list.find(a => a.limits === k)
        }, root.limits[k]))
    function near(l) {
        return l?.list.find(w => w.mins < 1440) ?? null;
    }
    function week(l) {
        return l?.list.find(w => w.mins >= 1440) ?? null;
    }
    // The figure for the bar: the one nearest to its end, short or weekly.
    function worst(l) {
        return (l?.list ?? []).reduce((m, w) => !m || w.pct > m.pct ? w : m, null);
    }
    property real asked: 0
    function freshen(atLeast) {
        root.now = Math.floor(Date.now() / 1000);
        if (root.kinds.length === 0)
            return;
        const start = root.now - root.asked >= atLeast;
        if (start)
            root.asked = root.now;
        meter.run(["sh", "-c", (start ? "{ command -v ryoku-host >/dev/null 2>&1 && ryoku-host svc --user start ryoku-ai-usage.service || ryoku-ai-usage; } >/dev/null 2>&1; " : "") + "for k in \"$@\"; do f=\"$HOME/.cache/$k-usage.json\"; [ -f \"$f\" ] && [ \"$(stat -Lc %s \"$f\")\" -lt 400000 ] && printf '%s %s ' \"$k\" \"$(stat -Lc %Y \"$f\")\" && tr -d '\\n' < \"$f\" && echo; done; :", "sh"].concat(root.kinds), out => {
            const got = {}, at = {};
            for (const line of String(out).split("\n")) {
                const m = line.match(/^(\w+) (\d+) (\{.*)$/);
                const l = m ? List.readLimits(m[1], m[3], root.now) : null;
                if (!l)
                    continue;
                l.old = l.stale || root.now - Number(m[2]) > 1800;
                got[m[1]] = l;
                at[m[1]] = Number(m[2]);
            }
            root.readAt = at;
            if (JSON.stringify(got) !== JSON.stringify(root.limits)) {
                root.warn(got);
                root.limits = got;
            }
        });
    }
    Cmd {
        id: meter
    }
    onKindsChanged: if (root.kinds.length > 0)
        root.freshen(60)
    Timer {
        interval: root.watchers > 0 ? 30000 : 60000
        repeat: true
        running: root.active && root.kinds.length > 0
        onTriggered: root.freshen(root.watchers > 0 ? 60 : 290)
    }
    function spentAt(w) {
        return List.spentAt(w, root.now);
    }
    function when(at) {
        if (!(at > 0))
            return "";
        const d = new Date(at * 1000), same = d.toDateString() === new Date(root.now * 1000).toDateString();
        return (same ? "" : d.toLocaleDateString(I18n.locale, "ddd") + " ") + I18n.time(d, false);
    }
    function tokens(n) {
        return List.tokens(n);
    }

    // Told once for each window that runs out.
    property var toldNear: []
    function warn(got) {
        const first = Object.keys(root.limits).length === 0;
        for (const k of Object.keys(got)) {
            if (got[k].old)
                continue;
            for (const w of got[k].list) {
                const key = k + ":" + w.mins, was = root.limits[k]?.list.find(o => o.mins === w.mins), name = root.list.find(a => a.limits === k)?.name ?? k;
                if (w.pct >= 90 && !root.toldNear.includes(key)) {
                    root.toldNear = root.toldNear.concat([key]);
                    if (!first)
                        root.tell("near", name, I18n.t("aiNearFull").replace("%1", w.pct + "%").replace("%2", root.span(w.mins)), w.reset > 0 ? I18n.t("aiRenews").replace("%1", root.when(w.reset)) : "");
                } else if (w.pct < 50 && root.toldNear.includes(key)) {
                    root.toldNear = root.toldNear.filter(t => t !== key);
                    if (was)
                        root.tell("new", name, I18n.t("aiRenewed").replace("%1", root.span(w.mins)), "");
                }
            }
        }
    }
    function span(mins) {
        return mins === 10080 ? I18n.t("aiWeek") : mins % 1440 === 0 ? I18n.many("aiDays", mins / 1440) : I18n.many("aiHours", Math.round(mins / 60));
    }

    // ── The tie to Claude Code and Codex
    property var ties: ({})
    readonly property bool tied: Object.values(root.ties).includes("on")
    function linked(out) {
        try {
            root.ties = JSON.parse(out);
        } catch (e) {
            root.ties = {};
        }
    }
    function tie(who, on) {
        link.run(["python3", root.linker, on ? "on" : "off", who], root.linked);
    }
    Cmd {
        id: link
    }

    readonly property string dir: (Quickshell.env("XDG_RUNTIME_DIR") || "") + "/sparkfrost-ai"
    property bool dug: false
    onTiedChanged: if (root.tied && !root.dug && !root.dir.startsWith("/sparkfrost"))
        digger.run(["sh", "-c", "mkdir -p -m 700 \"$1\" && [ -O \"$1\" ] && chmod 700 \"$1\" && echo ok", "sh", root.dir], out => root.dug = String(out).trim() === "ok")
    Cmd {
        id: digger
    }
    SocketServer {
        active: root.tied && root.dug && !ShellState.retired
        path: root.dir + "/" + (Quickshell.processId ?? 0) + ".sock"
        handler: Socket {
            id: line
            property int ask: 0
            parser: SplitParser {
                onRead: data => root.hear(line, data)
            }
            onConnectedChanged: if (!line.connected && line.ask > 0)
                root.gone(line.ask)
            Component.onDestruction: if (line.ask > 0)
                root.gone(line.ask)
        }
    }

    // ── What they say
    // { session: {from, cwd, since, at, busy, free} }
    property var sessions: ({})
    property var asks: []
    property int serial: 0
    readonly property bool working: Object.values(root.sessions).some(s => s.busy && root.now - s.at / 1000 < (root.running.some(a => a.link === s.from) ? 1200 : 300))
    // One that was broken off says nothing of it: time tells.
    Timer {
        interval: 60000
        repeat: true
        running: root.active && Object.values(root.sessions).some(s => s.busy)
        onTriggered: {
            root.now = Math.floor(Date.now() / 1000);
            if (!root.working)
                root.rest();
        }
    }
    function rest() {
        const all = Object.assign({}, root.sessions);
        for (const k of Object.keys(all))
            all[k] = Object.assign({}, all[k], {
                busy: false
            });
        root.sessions = all;
    }
    function note(id, what) {
        const all = Object.assign({}, root.sessions);
        all[id] = Object.assign({
            from: "",
            cwd: "",
            since: 0,
            busy: false,
            free: false
        }, all[id], what, {
            at: Date.now()
        });
        const ids = Object.keys(all);
        if (ids.length > 30)
            delete all[ids.reduce((a, b) => all[a].at < all[b].at ? a : b)];
        root.sessions = all;
    }
    function nameOf(from) {
        return root.all.find(a => a.link === from)?.name ?? (from === "codex" ? "Codex" : "Claude Code");
    }
    function folder(cwd) {
        return cwd === root.home ? "~" : String(cwd).split("/").pop();
    }
    function hear(line, data) {
        let m = null;
        try {
            m = JSON.parse(data);
        } catch (e) {
            return;
        }
        if (!m || !["claude", "codex"].includes(m.from) || typeof m.session !== "string")
            return;
        const s = root.sessions[m.session];
        // News needs no answer.
        if (m.event !== "PermissionRequest")
            line.connected = false;
        switch (m.event) {
        case "UserPromptSubmit":
            root.settle(m.session);
            root.note(m.session, {
                from: m.from,
                cwd: m.cwd,
                since: Date.now(),
                busy: true
            });
            return;
        case "Stop":
            root.settle(m.session);
            root.note(m.session, {
                from: m.from,
                cwd: m.cwd,
                busy: false
            });
            if (s?.busy && Date.now() - s.since > 20000)
                root.tell("done", root.nameOf(m.from), I18n.t("aiDone"), I18n.t("aiDoneIn").replace("%1", root.folder(m.cwd)).replace("%2", root.lasted(Date.now() - s.since)));
            return;
        case "SessionEnd":
            root.settle(m.session, true);
            if (s) {
                const all = Object.assign({}, root.sessions);
                delete all[m.session];
                root.sessions = all;
            }
            return;
        case "PermissionRequest":
            root.consider(line, m);
        }
    }
    function lasted(ms) {
        const min = Math.round(ms / 60000);
        return min < 1 ? Math.round(ms / 1000) + " s" : min < 60 ? min + " min" : Math.floor(min / 60) + " h " + min % 60 + " min";
    }

    // ── Leave to go on
    property int passed: 0
    property string passedLast: ""
    function consider(line, m) {
        m.home = root.home;
        const it = Ask.read(m);
        root.note(m.session, {
            from: m.from,
            cwd: m.cwd
        });
        const how = root.sessions[m.session].free ? "most" : Settings.o.aiAuto;
        if (Ask.granted(it, how)) {
            root.reply(line, "allow");
            root.passed++;
            root.passedLast = it.what.split("\n")[0];
            return;
        }
        root.serial++;
        line.ask = root.serial;
        const ask = {
            id: root.serial,
            line: line,
            session: m.session,
            agent: String(m.agent ?? ""),
            from: m.from,
            name: root.nameOf(m.from),
            place: root.folder(m.cwd),
            kind: it.kind,
            what: it.what,
            note: it.note ?? "",
            why: it.why,
            at: Date.now(),
            card: null
        };
        if (Alerts.mode("ai:ask") > 0 && !Notifs.hush && !ShellState.quiet && ShellState.openPanel !== "ai") {
            ask.card = root.cardOf(ask);
            Notifs.show(ask.card);
            if (Alerts.mode("ai:ask") === 2)
                Sounds.sign(Settings.o.ntSound, Settings.o.ntVolume);
        }
        root.asks = root.asks.concat([ask]);
    }
    // The panel shows them too.
    Connections {
        target: ShellState
        function onOpenPanelChanged() {
            if (ShellState.openPanel === "ai")
                root.asks.filter(a => a.card).forEach(a => Notifs.dismissPopup(a.card));
        }
    }
    function title(ask) {
        return I18n.t("aiAsk_" + ask.kind);
    }
    function cardOf(ask) {
        const c = Alerts.card(ask.name, root.title(ask), I18n.t("aiIn").replace("%1", ask.place) + (root.reason(ask) !== "" ? ". " + root.reason(ask) : "") + (ask.what !== "" ? "\n" + ask.what : ""), "");
        c.hold = true;
        c.plain = true;
        c.ai = root.all.find(a => a.link === ask.from) ?? null;
        // What only you can answer there (a question, a plan) is only told.
        const whole = {
            identifier: "default",
            text: "",
            invoke: () => ShellState.toggle("ai", null, -1)
        };
        c.actions = ask.kind === "talk" ? [whole] : [
            whole,
            {
                identifier: "allow",
                text: I18n.t("aiAllow"),
                invoke: () => root.answer(ask.id, "allow")
            },
            {
                identifier: "free",
                text: I18n.t("aiFree"),
                invoke: () => root.free(ask.id)
            },
            {
                identifier: "deny",
                text: I18n.t("aiDeny"),
                invoke: () => root.answer(ask.id, "deny")
            }
        ];
        return c;
    }
    function reason(ask) {
        return ask.why === "" || ask.why === "talk" ? "" : I18n.t("aiWhy_" + ask.why);
    }
    function reply(line, answer) {
        if (!line?.connected)
            return;
        line.write(JSON.stringify({
            answer: answer
        }) + "\n");
        line.flush();
        line.connected = false;
    }
    function answer(id, how) {
        const ask = root.asks.find(a => a.id === id);
        if (!ask)
            return;
        root.reply(ask.line, how);
        root.gone(id);
    }
    // This one, and the rest of its conversation but for the risky.
    function free(id) {
        const ask = root.asks.find(a => a.id === id);
        if (!ask)
            return;
        root.note(ask.session, {
            free: true
        });
        for (const a of root.asks.filter(a => a.session === ask.session && (a.id === id || Ask.granted(a, "most"))))
            root.answer(a.id, "allow");
    }
    // Answered, here or in its own window.
    function gone(id) {
        const ask = root.asks.find(a => a.id === id);
        if (!ask)
            return;
        root.asks = root.asks.filter(a => a.id !== id);
        if (ask.card)
            Notifs.dismissPopup(ask.card);
    }
    // The turn is over, and its questions with it; what a helper in the
    // background asks still waits, unless `all` ends.
    function settle(session, all) {
        for (const a of root.asks.filter(a => a.session === session && (all === true || a.agent === ""))) {
            if (a.line?.connected)
                a.line.connected = false;
            root.gone(a.id);
        }
    }

    function tell(kind, from, title, words) {
        const mode = Alerts.mode("ai:" + kind);
        if (mode === 0 || Notifs.hush || ShellState.quiet)
            return;
        const c = Alerts.card(from, title, words, "");
        c.ai = root.all.find(a => a.name === from) ?? null;
        Notifs.show(c);
        if (mode === 2)
            Sounds.sign(Settings.o.ntSound, Settings.o.ntVolume);
    }
}
