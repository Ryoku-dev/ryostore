import QtQuick

// The groups of a set of notifications, the group with the newest one first.
QtObject {
    id: root

    property var list: []

    function groupOf(notif: NotifData): NotifGroup {
        return list.find(g => g.notifs.includes(notif)) ?? null;
    }

    function add(notif: NotifData): void {
        let group = list.find(g => g.appName === notif.appName);
        if (!group)
            group = factory.createObject(root, {
                appName: notif.appName
            });
        group.notifs = [notif, ...group.notifs].sort((a, b) => b.createdAt - a.createdAt);
        place(group, list.filter(g => g !== group));
    }

    function remove(notif: NotifData): void {
        const group = groupOf(notif);
        if (!group)
            return;
        const rest = group.notifs.filter(n => n !== notif);
        const others = list.filter(g => g !== group);
        // An emptied group keeps its last rows for the delegate that is animating out.
        if (rest.length) {
            group.notifs = rest;
            place(group, others);
        } else {
            list = others;
            group.release();
        }
    }

    function place(group: NotifGroup, others: var): void {
        const newest = group.notifs[0].createdAt;
        const at = others.findIndex(g => g.notifs[0].createdAt <= newest);
        others.splice(at < 0 ? others.length : at, 0, group);
        if (others.length !== list.length || others.some((g, i) => g !== list[i]))
            list = others;
    }

    readonly property Component factory: Component {
        NotifGroup {}
    }
}
