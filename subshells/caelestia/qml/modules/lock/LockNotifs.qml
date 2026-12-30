pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../../port/models"
import "../../utils"

// Ryoku: the lock screen runs in Ryoku's lock process, where a second
// notification server must not start. Upstream's dock lists the shell's
// Notifs; this reads the same history the shell's Notifs keeps in
// notifs.json (read only, following its writes) with the fields the dock uses.
Singleton {
    id: root

    property list<NotifData> list: []
    readonly property var groups: index.list

    function parse(text: string): void {
        let data = [];
        try {
            data = JSON.parse(text || "[]");
        } catch (error) {
            data = [];
        }
        for (const old of list) {
            index.remove(old);
            old.release();
        }
        list = (Array.isArray(data) ? data : []).map(n => factory.createObject(root, {
                    createdAt: new Date(n.time).getTime() || 0,
                    appName: String(n.appName ?? ""),
                    summary: String(n.summary ?? ""),
                    body: String(n.body ?? ""),
                    image: String(n.image ?? ""),
                    appIcon: String(n.appIcon ?? ""),
                    urgency: Number(n.urgency ?? 1),
                    progress: Number(n.progress ?? -1)
                })).sort((a, b) => b.createdAt - a.createdAt);
        for (const notif of list) {
            notif.refreshTimeStr();
            index.add(notif);
        }
    }

    NotifGroupIndex {
        id: index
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
            for (const notif of root.list)
                notif.refreshTimeStr();
        }
    }

    Component {
        id: factory

        NotifData {}
    }
}
