pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../../utils"

// Upstream's NotifStore, kept in the file the port always kept them in (upstream moved to its own database).
Scope {
    id: root

    property var notifs: [] // newest first
    readonly property var groups: index.list
    property var popups: [] // NotifPopups, one per screen

    readonly property int maxPerGroup: 30
    readonly property int maxTotal: 300
    property bool loaded

    function add(backer: QtObject, popup = true): NotifData {
        const notif = factory.createObject(root, {
            backer
        });
        insert(notif);
        if (popup)
            for (const p of popups)
                p.offer(notif);
        enforceLimits(notif.appName);
        save();
        return notif;
    }

    function clear(): void {
        for (const notif of notifs.slice())
            notif.dismiss();
    }

    function closePopups(): void {
        for (const notif of notifs)
            closePopup(notif);
    }

    function closePopup(notif: NotifData): void {
        for (const p of popups)
            p.close(notif);
    }

    function insert(notif: NotifData): void {
        notif.refreshTimeStr();
        notifs = [notif, ...notifs].sort((a, b) => b.createdAt - a.createdAt);
        index.add(notif);
        notif.closed.connect(() => root.remove(notif));
        notif.changed.connect(() => root.save());
        notif.appNameChanged.connect(() => root.regroup(notif));
        ageTimer.interval = Math.min(ageTimer.running ? ageTimer.interval : 3600000, notif.timeStrInterval());
        ageTimer.restart();
    }

    function remove(notif: NotifData): void {
        closePopup(notif);
        index.remove(notif);
        notifs = notifs.filter(n => n !== notif);
        save();
    }

    function regroup(notif: NotifData): void {
        index.remove(notif);
        index.add(notif);
        for (const p of popups)
            p.regroup(notif);
    }

    // The least urgent, then the oldest, goes first.
    function evict(limit: int, inScope: var): void {
        const scoped = notifs.filter(inScope).sort((a, b) => a.urgency - b.urgency || a.createdAt - b.createdAt);
        for (const notif of scoped.slice(0, Math.max(0, scoped.length - limit)))
            notif.dismiss();
    }

    function enforceLimits(appName: string): void {
        evict(maxPerGroup, n => n.appName === appName);
        evict(maxTotal, () => true);
    }

    function save(): void {
        if (loaded)
            saveTimer.restart();
    }

    NotifGroupIndex {
        id: index
    }

    Timer {
        id: ageTimer

        repeat: true
        running: false
        onTriggered: {
            for (const notif of root.notifs)
                notif.refreshTimeStr();
            if (root.notifs.length)
                interval = Math.min(...root.notifs.map(n => n.timeStrInterval()));
            else
                stop();
        }
    }

    Timer {
        id: saveTimer

        interval: 1000
        onTriggered: storage.setText(JSON.stringify(root.notifs.map(n => ({
                    time: new Date(n.createdAt),
                    id: n.id,
                    summary: n.summary,
                    body: n.body,
                    appIcon: n.appIcon,
                    appName: n.appName,
                    image: n.image,
                    expireTimeout: n.expireTimeout,
                    urgency: n.urgency,
                    resident: n.resident,
                    hasActionIcons: n.hasActionIcons,
                    progress: n.progress,
                    actions: n.actions
                }))))
    }

    FileView {
        id: storage

        printErrors: false
        path: `${Paths.state}/notifs.json`
        onLoaded: {
            for (const saved of JSON.parse(text())) {
                saved.createdAt = new Date(saved.time).getTime();
                delete saved.time;
                delete saved.notificationId;
                // A saved action has lost its sender: choosing it only closes the card.
                saved.actions = [];
                root.insert(factory.createObject(root, saved));
            }
            root.loaded = true;
        }
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound) {
                root.loaded = true;
                Qt.callLater(() => setText("[]"));
            }
        }
    }

    Component {
        id: factory

        NotifData {}
    }
}
