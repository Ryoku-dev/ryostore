pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../../port/i18n"
import "../../utils"

// Ryoku: the lock screen runs in Ryoku's lock process, where a second
// notification server must not start. Upstream's dock lists the shell's
// Notifs; this reads the same history the shell's Notifs keeps in
// notifs.json (read only, following its writes) with the fields the dock uses.
Singleton {
    id: root

    property list<var> list: []
    readonly property list<var> notClosed: list
    property real now: Date.now()

    function age(time: real): string {
        const mins = Math.floor((root.now - time) / 60000);
        if (mins < 1)
            return Tr.tr("now");
        const h = Math.floor(mins / 60);
        const d = Math.floor(h / 24);
        if (d > 0)
            return Tr.trCtx("%1d", "abbreviated notification age, days").arg(d);
        if (h > 0)
            return Tr.trCtx("%1h", "abbreviated notification age, hours").arg(h);
        return Tr.trCtx("%1m", "abbreviated notification age, minutes").arg(mins);
    }

    function parse(text: string): void {
        let data = [];
        try {
            data = JSON.parse(text || "[]");
        } catch (error) {
            data = [];
        }
        root.list = (Array.isArray(data) ? data : []).map(n => ({
                    appName: String(n.appName ?? ""),
                    summary: String(n.summary ?? ""),
                    body: String(n.body ?? ""),
                    image: String(n.image ?? ""),
                    appIcon: String(n.appIcon ?? ""),
                    urgency: Number(n.urgency ?? 1),
                    time: new Date(n.time).getTime() || 0,
                    closed: false,
                    get timeStr() {
                        return root.age(this.time);
                    },
                    lock: () => {},
                    unlock: () => {}
                })).sort((a, b) => b.time - a.time);
    }

    FileView {
        path: `${Paths.state}/notifs.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.parse(text())
    }

    Timer {
        running: root.list.length > 0
        repeat: true
        interval: 60000
        onTriggered: {
            root.now = Date.now();
            root.list = [...root.list];
        }
    }
}
