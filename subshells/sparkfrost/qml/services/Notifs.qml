pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../common"

// Notifications. Inside Ryoku the shell owns the server, the history and Do
// Not Disturb, and SparkFrost draws the cards and lists the history. On its
// own it runs its own server. Cards show for a few seconds (critical ones
// stay), and everything stays in the list until dismissed.
Singleton {
    id: root

    readonly property bool bridged: Host.inRyoku
    property var popups: []          // Notification objects currently on screen
    readonly property var all: root.bridged ? Host.ryoku.notifications : (loader.item?.trackedNotifications.values ?? [])
    readonly property int count: root.all.length
    readonly property bool dnd: root.bridged ? Host.ryoku.dnd : Settings.o.dnd
    // Do not disturb, or a game playing (Settings → Game mode).
    readonly property bool hush: root.dnd || Privacy.on || (ShellState.quiet && Settings.o.gameDnd)

    // Streaming mode: what a notification says stays off the screen. Its own
    // popups are held back above; Ryoku's are Ryoku's, so Do Not Disturb goes
    // on there for as long, unless it already was.
    readonly property bool covered: Privacy.on && root.bridged
    readonly property bool sealed: Privacy.on
    function summaryOf(n) {
        return root.sealed ? I18n.t("contentHidden") : n?.summary ?? "";
    }
    // As plain words: a body may hold a little markup (<b>, <a>, <img>, &amp;).
    function bodyOf(n) {
        if (root.sealed)
            return "";
        // A command is shown letter for letter.
        if (n?.plain === true)
            return String(n.body ?? "");
        const named = {
            lt: "<",
            gt: ">",
            quot: "\"",
            apos: "'",
            nbsp: " ",
            amp: "&"
        };
        const point = (m, code) => code > 0 && code < 0x110000 ? String.fromCodePoint(code) : m;
        // Only what is markup: "Ana <ana@…>" and "List<Text>" stay.
        return String(n?.body ?? "").replace(/<(br|hr|\/p|\/div|\/li|\/tr|\/h[1-6])(\s[^<>]*)?\/?>/gi, "\n").replace(/<\/?(a|b|i|u|s|p|em|strong|img|span|font|small|big|sub|sup|tt|del|ins|code|pre|div|ul|ol|li|table|tr|td|th|h[1-6])(\s+[a-z-]+\s*=[^<>]*)?\s*\/?>/gi, "").replace(/&(?:#x([0-9a-f]{1,6})|#([0-9]{1,7})|(lt|gt|quot|apos|nbsp|amp));/gi, (m, h, d, k) => k ? named[k.toLowerCase()] : point(m, h ? parseInt(h, 16) : Number(d))).trim();
    }
    function follow() {
        if (!root.bridged)
            return;
        if (Privacy.on && !root.dnd) {
            Settings.o.dndByStream = true;
            root.setDnd(true);
        } else if (!Privacy.on && Settings.o.dndByStream) {
            Settings.o.dndByStream = false;
            root.setDnd(false);
        }
    }
    onCoveredChanged: Qt.callLater(root.follow)
    onBridgedChanged: Qt.callLater(root.follow)

    function setDnd(on) {
        if (root.bridged) {
            if (Host.ryoku.dnd !== on)
                Host.ryoku.toggleDnd();
        } else {
            Settings.o.dnd = on;
        }
    }
    function toggleDnd() {
        root.setDnd(!root.dnd);
    }

    function urgent(n) {
        return n?.urgency === NotificationUrgency.Critical;
    }
    // One of the Claude app's own that waits for you (it marks a finished task
    // as low): it stays until you answer, put it away or look at the app. The
    // app puts its own buttons on the ones that may be answered from here.
    function ofClaude(n) {
        return !!n && n.own !== true && n.alarm !== true && (/^com\.anthropic\.claude(\.desktop)?$/i.test(String(n.desktopEntry ?? "")) || n.appName === "Claude");
    }
    function waits(n) {
        return n?.hold === true || (root.ofClaude(n) && n.urgency !== NotificationUrgency.Low && Alerts.mode("ai:ask") > 0);
    }
    function show(n) {
        const list = [n, ...root.popups.filter(p => p !== n)];
        // No room for all: the oldest goes, an urgent one or an alarm (with
        // its Stop button) after all the others. The new one always shows.
        while (list.length > 4) {
            let at = list.length - 1;
            for (const keep of [p => p.alarm === true || root.waits(p) || root.urgent(p), p => p.alarm === true]) {
                let i = list.length - 1;
                while (i > 0 && keep(list[i]))
                    i--;
                if (i > 0) {
                    at = i;
                    break;
                }
            }
            list.splice(at, 1);
        }
        root.popups = list;
    }
    function dismissPopup(n) {
        root.popups = root.popups.filter(p => p !== n);
        if (root.bridged && n && n.alarm !== true && n.own !== true)
            Host.ryoku.removePopup?.(n);
    }

    // Ryoku's list says what came and what was taken back; how long a card
    // stays is ours (its time does not run while the pointer is on it).
    readonly property var theirs: root.bridged && !ShellState.retired ? Array.from(Host.ryoku.popups ?? []) : []
    property var met: []
    onTheirsChanged: {
        const fresh = root.theirs.filter(n => n && !root.met.includes(n));
        root.met = root.theirs.slice();
        for (const n of fresh.reverse()) {
            if (!root.hush || root.urgent(n))
                root.show(n);
        }
        root.prune();
    }
    onAllChanged: root.prune()
    function prune() {
        if (!root.bridged)
            return;
        const kept = root.popups.filter(p => p && (p.alarm === true || p.own === true || root.all.includes(p) || root.theirs.includes(p)));
        if (kept.length !== root.popups.length)
            root.popups = kept;
    }
    function dismiss(n) {
        root.dismissPopup(n);
        // The shell's own are no more than their card.
        if (n?.own === true || n?.alarm === true)
            return;
        if (root.bridged)
            Host.ryoku.dismiss(n);
        else
            n?.dismiss();
    }
    function clearAll() {
        if (root.bridged) {
            Host.ryoku.clearAll();
        } else {
            for (const n of root.all.slice())
                n.dismiss();
        }
        root.popups = root.popups.filter(p => p?.alarm === true || p?.hold === true);
    }

    // Only when SparkFrost runs on its own: inside Ryoku the shell already
    // owns notifications. Off as well when another daemon owns them
    // (Settings → System).
    LazyLoader {
        id: loader
        active: Settings.o.notifServer && ShellState.standalone

        NotificationServer {
            keepOnReload: false
            actionsSupported: true
            bodySupported: true
            bodyMarkupSupported: false
            imageSupported: true
            persistenceSupported: true

            onNotification: notification => {
                notification.tracked = true;
                notification.closed.connect(() => root.dismissPopup(notification));
                if (!root.hush || notification.urgency === NotificationUrgency.Critical)
                    root.show(notification);
            }
        }
    }
}
