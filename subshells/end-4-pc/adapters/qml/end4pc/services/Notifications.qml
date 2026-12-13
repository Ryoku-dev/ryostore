pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: Ryoku.Notifs owns the one NotificationServer, the popup list
// and its timers, Do Not Disturb and the read cursor. This only wraps each
// tracked notification in upstream's Notif shape and keeps upstream's app
// grouping, so the notification widgets bind unchanged. No server here.

import "../modules/common"
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import shell.services as Ryoku

Singleton {
    id: root

    component Notif: QtObject {
        id: wrapper
        required property int notificationId // Could just be `id` but it conflicts with the default prop in QtObject
        property Notification notification
        property list<var> actions: notification?.actions.map((action) => ({
            "identifier": action.identifier,
            "text": action.text,
        })) ?? []
        // Ryoku's popup list decides what is on screen and for how long.
        readonly property bool popup: wrapper.notification !== null && Ryoku.Notifs.popups.indexOf(wrapper.notification) !== -1
        property bool isTransient: notification?.transient ?? false
        property string appIcon: notification?.appIcon ?? ""
        property string appName: notification?.appName ?? ""
        property string body: notification?.body ?? ""
        property string image: notification?.image ?? ""
        property string summary: notification?.summary ?? ""
        property double time
        property string urgency: notification?.urgency.toString() ?? "normal"
        property Timer timer: null
    }

    function notifToJSON(notif) {
        return {
            "notificationId": notif.notificationId,
            "actions": notif.actions,
            "appIcon": notif.appIcon,
            "appName": notif.appName,
            "body": notif.body,
            "image": notif.image,
            "summary": notif.summary,
            "time": notif.time,
            "urgency": notif.urgency,
        }
    }
    function notifToString(notif) {
        return JSON.stringify(notifToJSON(notif), null, 2);
    }

    // Do Not Disturb is Ryoku's flag; writes go back to it.
    property bool silent: Ryoku.Flags.dnd
    onSilentChanged: {
        if (Ryoku.Flags.dnd !== root.silent)
            Ryoku.Flags.dnd = root.silent;
    }
    Connections {
        target: Ryoku.Flags
        function onDndChanged() {
            root.silent = Ryoku.Flags.dnd;
        }
    }

    readonly property int unread: root.list.filter(notif => notif.time > Ryoku.Notifs.seenMs).length
    property list<Notif> list: []
    property var popupList: list.filter((notif) => notif.popup);
    readonly property bool popupInhibited: Ryoku.Notifs.dnd
    property var latestTimeForApp: ({})
    property var _wrappers: ({})
    property bool _ready: false
    Component {
        id: notifComponent
        Notif {}
    }

    function stringifyList(list) {
        return JSON.stringify(list.map((notif) => notifToJSON(notif)), null, 2);
    }

    onListChanged: {
        // Update latest time for each app
        root.list.forEach((notif) => {
            if (!root.latestTimeForApp[notif.appName] || notif.time > root.latestTimeForApp[notif.appName]) {
                root.latestTimeForApp[notif.appName] = Math.max(root.latestTimeForApp[notif.appName] || 0, notif.time);
            }
        });
        // Remove apps that no longer have notifications
        Object.keys(root.latestTimeForApp).forEach((appName) => {
            if (!root.list.some((notif) => notif.appName === appName)) {
                delete root.latestTimeForApp[appName];
            }
        });
    }

    function appNameListForGroups(groups) {
        return Object.keys(groups).sort((a, b) => {
            // Sort by time, descending
            return groups[b].time - groups[a].time;
        });
    }

    function groupsForList(list) {
        const groups = {};
        list.forEach((notif) => {
            if (!groups[notif.appName]) {
                groups[notif.appName] = {
                    appName: notif.appName,
                    appIcon: notif.appIcon,
                    notifications: [],
                    time: 0
                };
            }
            groups[notif.appName].notifications.push(notif);
            // Always set to the latest time in the group
            groups[notif.appName].time = latestTimeForApp[notif.appName] || notif.time;
        });
        return groups;
    }

    property var groupsByAppName: groupsForList(root.list)
    property var popupGroupsByAppName: groupsForList(root.popupList)
    property list<string> appNameList: appNameListForGroups(root.groupsByAppName)
    property list<string> popupAppNameList: appNameListForGroups(root.popupGroupsByAppName)

    property int idOffset: 0
    signal initDone();
    signal notify(notification: var);
    signal discard(id: int);
    signal discardAll();
    signal timeout(id: var);

    // Rebuild the wrapper list from Ryoku's tracked notifications, oldest
    // first like upstream, reusing wrappers that are still alive.
    function sync() {
        const tracked = Ryoku.Notifs.tracked || [];
        const previous = root._wrappers;
        const next = {};
        const out = [];
        const added = [];
        for (const n of tracked) {
            let w = previous[n.id];
            if (!w) {
                w = notifComponent.createObject(root, {
                    "notificationId": n.id,
                    "notification": n,
                    "time": Ryoku.Notifs.arrivalMs[n.id] || Date.now(),
                });
                added.push(w);
            }
            next[n.id] = w;
            out.push(w);
        }
        for (const id in previous) {
            if (!next[id])
                previous[id].destroy();
        }
        out.sort((a, b) => a.time - b.time);
        root._wrappers = next;
        root.list = out;
        if (root._ready)
            added.forEach((w) => root.notify(w));
    }

    Connections {
        target: Ryoku.Notifs
        function onTrackedChanged() {
            root.sync();
        }
    }

    function findNotification(id) {
        return root._wrappers[id]?.notification ?? null;
    }

    function markAllRead() {
        Ryoku.Notifs.markSeen();
    }

    function discardNotification(id) {
        root.discardNotifications([id]);
    }

    function discardNotifications(ids) {
        ids.forEach((id) => {
            const n = root.findNotification(id);
            if (n)
                Ryoku.Notifs.dismiss(n);
        });
        ids.forEach((id) => root.discard(id)); // Emit signal
    }

    function discardAllNotifications() {
        root.list.slice().forEach((notif) => {
            if (notif.notification)
                Ryoku.Notifs.dismiss(notif.notification);
        });
        root.discardAll();
    }

    function cancelTimeout(id) {
        Ryoku.Notifs.cancelPopupTimeout(id);
    }

    // A timed-out transient notification is gone for good, as upstream did.
    function timeoutNotification(id) {
        const n = root.findNotification(id);
        if (n) {
            if (n.transient && typeof n.expire === "function")
                n.expire();
            else
                Ryoku.Notifs.removePopup(n);
        }
        root.timeout(id);
    }

    function timeoutAll() {
        root.popupList.slice().forEach((notif) => {
            root.timeoutNotification(notif.notificationId);
        });
    }

    function attemptInvokeAction(id, notifIdentifier) {
        const n = root.findNotification(id);
        if (n) {
            const action = n.actions.find((action) => action.identifier === notifIdentifier);
            if (action)
                action.invoke();
            else
                console.warn("[Notifications] Action not found:", notifIdentifier);
        }
        root.discardNotification(id);
    }

    function triggerListChange() {
        root.list = root.list.slice(0)
    }

    function refresh() {
        root.sync()
    }

    Component.onCompleted: {
        root.sync();
        root._ready = true;
        root.initDone();
    }
}
