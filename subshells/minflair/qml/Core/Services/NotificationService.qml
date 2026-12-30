import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import shell.services as Ryoku
import ".."
import "."

// Ryoku adapter for minflair's NotificationService (one instance, created by
// the shell). Upstream ran its own NotificationServer. Ryoku owns the one
// notification server (Ryoku.Notifs), so this never creates one: it follows
// Ryoku's tracked notifications and keeps upstream's lists, grouping, popup
// rules and NotificationData objects on top of them.
// - activeList/historyList keep upstream's roles { id, notifData };
// - a notification already on the server when the shell starts enters the
//   history without a popup;
// - Do Not Disturb is Ryoku's (Ryoku.Flags.dnd; game mode turns it on), and
//   whether a popup is held back follows Ryoku's rule (Ryoku.Notifs.heldByDnd);
// - dismissing dismisses on Ryoku's server, so every Ryoku surface agrees;
//   grouped messages stay on the server and are dismissed with their group;
// - notify() posts a shell-local notification exactly as upstream's did (it
//   never reached the server there either);
// - low battery shows upstream's OSD message; the notification comes from
//   Ryoku's battery alerts through the server.
Item {
    id: root

    property alias activeList: activeListModel
    property alias historyList: historyListModel
    property bool dndEnabled: Ryoku.Flags.dnd
    property int unreadCount: historyListModel.count
    property var notificationObjects: ({
    })
    property var notificationGroups: ({
    })
    property var groupRepresentationIds: ({
    })
    // Server notifications already followed, by id.
    property var trackedById: ({
    })

    function heldByDnd(nd) {
        if (!root.dndEnabled)
            return false;

        return !(Ryoku.Notifs.criticalPassesDnd && nd.urgency === NotificationUrgency.Critical);
    }

    function pruneActiveNotifications() {
        let maxCount = 1;
        while (activeListModel.count > maxCount) {
            let oldItem = activeListModel.get(maxCount);
            if (oldItem && oldItem.notifData)
                oldItem.notifData.popup = false;

            activeListModel.remove(maxCount);
        }
    }

    function pruneForIslandMode() {
        pruneActiveNotifications();
    }

    property real lastLocalId: 0

    function notify(summary, body, icon = "", appName = "System", urgency = NotificationUrgency.Normal, openAction = null) {
        let timestamp = new Date().getTime();
        // Two calls in one millisecond still get their own ids.
        lastLocalId = Math.max(timestamp, lastLocalId + 1);
        const id = lastLocalId;
        let nd = notificationDataComponent.createObject(root, {
            "notificationId": id.toString(),
            "summary": summary,
            "body": body,
            "appName": appName,
            "appIcon": icon,
            "urgency": urgency,
            "openAction": openAction,
            "timestamp": timestamp,
            "isDnd": root.dndEnabled
        });
        notificationObjects[id] = nd;
        historyListModel.insert(0, {
            "id": id,
            "notifData": nd
        });
        if (!heldByDnd(nd)) {
            activeListModel.insert(0, {
                "id": id,
                "notifData": nd
            });
            pruneActiveNotifications();
        }
    }

    function dismissNotification(id) {
        let nd = notificationObjects[id];
        if (nd)
            nd.close();

        dismissGroupMembers(id);
        removeNotification(id);
    }

    // The group's other messages were folded into this one; they leave the
    // server with it.
    function dismissGroupMembers(id) {
        for (let groupKey in groupRepresentationIds) {
            if (groupRepresentationIds[groupKey] != id)
                continue;

            let members = notificationGroups[groupKey] || [];
            for (let i = 0; i < members.length; i++) {
                let n = trackedById[members[i].id];
                if (n && members[i].id != id)
                    Ryoku.Notifs.dismiss(n);

            }
        }
    }

    function getGroupKey(notification) {
        let appsToGroup = ["whatsapp", "telegram", "discord", "slack"];
        let app = (notification.appName || "").toLowerCase();
        for (let i = 0; i < appsToGroup.length; i++) {
            if (app.includes(appsToGroup[i]))
                return appsToGroup[i];

        }
        return "";
    }

    function copyObject(obj) {
        let copy = {
        };
        for (let k in obj) {
            copy[k] = obj[k];
        }
        return copy;
    }

    function removeNotification(id) {
        for (let groupKey in groupRepresentationIds) {
            if (groupRepresentationIds[groupKey] == id) {
                let groups = copyObject(notificationGroups);
                groups[groupKey] = [];
                notificationGroups = groups;
                let reps = copyObject(groupRepresentationIds);
                delete reps[groupKey];
                groupRepresentationIds = reps;
                break;
            }
        }
        if (notificationObjects[id]) {
            notificationObjects[id].destroy(1000);
            delete notificationObjects[id];
        }
        for (var i = 0; i < activeListModel.count; i++) {
            if (activeListModel.get(i).id == id) {
                activeListModel.remove(i);
                break;
            }
        }
        for (var j = 0; j < historyListModel.count; j++) {
            if (historyListModel.get(j).id == id) {
                historyListModel.remove(j);
                break;
            }
        }
    }

    function removeNotifications(ids) {
        if (!ids)
            return ;

        for (let i = 0; i < ids.length; i++) {
            if (ids[i])
                removeNotification(ids[i]);

        }
    }

    // Clearing the history clears it on Ryoku's server too, like Ryoku's own
    // "Clear all".
    function clearHistory() {
        notificationGroups = {
        };
        groupRepresentationIds = {
        };
        for (let id in notificationObjects) {
            notificationObjects[id].destroy();
        }
        notificationObjects = {
        };
        historyListModel.clear();
        activeListModel.clear();
        Ryoku.Notifs.clearAll();
    }

    function removeHistoryItem(index) {
        if (index >= 0 && index < historyListModel.count) {
            let id = historyListModel.get(index).id;
            removeNotification(id);
        }
    }

    function handleNotificationUpdate(notification, initial) {
        let groupKey = getGroupKey(notification);
        if (!groupKey) {
            root.updateNotificationData(notification, initial);
            return ;
        }
        let groups = copyObject(notificationGroups);
        if (!groups[groupKey])
            groups[groupKey] = [];

        let msgIndex = -1;
        for (let i = 0; i < groups[groupKey].length; i++) {
            if (groups[groupKey][i].id == notification.id) {
                msgIndex = i;
                break;
            }
        }
        let msgData = {
            "id": notification.id,
            "summary": notification.summary ? notification.summary : "",
            "body": notification.body ? notification.body : "",
            "timestamp": new Date().getTime()
        };
        if (msgIndex >= 0)
            groups[groupKey][msgIndex] = msgData;
        else
            groups[groupKey].push(msgData);
        notificationGroups = groups;
        let reps = copyObject(groupRepresentationIds);
        let repId = reps[groupKey];
        if (!repId || repId == notification.id) {
            reps[groupKey] = notification.id;
            groupRepresentationIds = reps;
            root.updateNotificationData(notification, initial);
        } else {
            let repData = notificationObjects[repId];
            if (repData) {
                let displayNames = {
                    "whatsapp": "WhatsApp",
                    "telegram": "Telegram",
                    "discord": "Discord",
                    "slack": "Slack"
                };
                let displayName = displayNames[groupKey] || repData.appName;
                let combinedBody = groups[groupKey].map((m) => {
                    return (m.summary ? m.summary + ": " : "") + m.body;
                }).join("\n");
                let combinedSummary = displayName + " (" + groups[groupKey].length + ")";
                repData.summary = combinedSummary;
                repData.body = combinedBody;
                repData.appName = displayName;
                repData.timestamp = new Date().getTime();
                let historyIndex = -1;
                for (let i = 0; i < historyListModel.count; i++) {
                    if (historyListModel.get(i).id == repId) {
                        historyIndex = i;
                        break;
                    }
                }
                if (historyIndex > 0)
                    historyListModel.move(historyIndex, 0, 1);

                if (!initial && !heldByDnd(repData)) {
                    let activeIndex = -1;
                    for (let i = 0; i < activeListModel.count; i++) {
                        if (activeListModel.get(i).id == repId) {
                            activeIndex = i;
                            break;
                        }
                    }
                    repData.popup = true;
                    repData.startProgress();
                    if (activeIndex > 0)
                        activeListModel.move(activeIndex, 0, 1);
                    else if (activeIndex === -1)
                        activeListModel.insert(0, {
                        "id": repId,
                        "notifData": repData
                    });
                    pruneActiveNotifications();
                }
            }
        }
    }

    function updateNotificationData(notification, initial) {
        let nd = notificationObjects[notification.id];
        if (!nd) {
            nd = notificationDataComponent.createObject(root, {
                "notification": notification,
                "isDnd": root.dndEnabled,
                "popup": !initial
            });
            notificationObjects[notification.id] = nd;
        } else {
            if (nd.notification !== notification) {
                nd.notification = notification;
                nd.summary = notification.summary;
                nd.body = notification.body;
                nd.appIcon = notification.appIcon;
                nd.appName = notification.appName;
                nd.image = notification.image;
                nd.urgency = notification.urgency;
            }
            if (!heldByDnd(nd) && !nd.closed) {
                nd.popup = true;
                nd.startProgress();
            }
        }
        if (!nd.isTransient && !notification.transient) {
            let historyUpdated = false;
            for (let i = 0; i < historyListModel.count; i++) {
                if (historyListModel.get(i).id == notification.id) {
                    if (i > 0)
                        historyListModel.move(i, 0, 1);

                    historyUpdated = true;
                    break;
                }
            }
            if (!historyUpdated)
                historyListModel.insert(0, {
                "id": notification.id,
                "notifData": nd
            });

        }
        if (!initial && !heldByDnd(nd) && nd.popup) {
            let activeUpdated = false;
            for (let i = 0; i < activeListModel.count; i++) {
                if (activeListModel.get(i).id == notification.id) {
                    if (i > 0)
                        activeListModel.move(i, 0, 1);

                    activeUpdated = true;
                    break;
                }
            }
            if (!activeUpdated)
                activeListModel.insert(0, {
                "id": notification.id,
                "notifData": nd
            });

            pruneActiveNotifications();
        }
        while (historyListModel.count > 50)removeHistoryItem(historyListModel.count - 1)
    }

    // Follow Ryoku's tracked list: a notification seen for the first time is
    // handled like upstream's onNotification; one that left the server is
    // forgotten here (its NotificationData closes itself).
    function syncTracked(initial) {
        let list = Ryoku.Notifs.tracked || [];
        let next = {
        };
        let fresh = [];
        for (let i = 0; i < list.length; i++) {
            let n = list[i];
            if (!n)
                continue;

            next[n.id] = n;
            if (!root.trackedById[n.id])
                fresh.push(n);

        }
        root.trackedById = next;
        // Oldest first, so the newest ends up on top.
        fresh.sort((a, b) => {
            return (Ryoku.Notifs.arrivalMs[a.id] || 0) - (Ryoku.Notifs.arrivalMs[b.id] || 0);
        });
        for (let j = 0; j < fresh.length; j++) {
            let notification = fresh[j];
            notification.summaryChanged.connect(() => {
                root.handleNotificationUpdate(notification, false);
            });
            notification.bodyChanged.connect(() => {
                root.handleNotificationUpdate(notification, false);
            });
            root.handleNotificationUpdate(notification, initial === true);
        }
    }

    onDndEnabledChanged: {
        if (root.dndEnabled !== Ryoku.Flags.dnd)
            Ryoku.Flags.dnd = root.dndEnabled;

        for (let id in notificationObjects) {
            notificationObjects[id].isDnd = root.dndEnabled;
            if (root.heldByDnd(notificationObjects[id]))
                notificationObjects[id].popup = false;

        }
        if (root.dndEnabled) {
            for (let i = activeListModel.count - 1; i >= 0; i--) {
                if (root.heldByDnd(activeListModel.get(i).notifData))
                    activeListModel.remove(i);

            }
        }
    }
    Component.onCompleted: syncTracked(true)

    Component {
        id: notificationDataComponent

        NotificationData {
        }

    }

    Connections {
        function onTrackedChanged() {
            root.syncTracked(false);
        }

        target: Ryoku.Notifs
    }

    Connections {
        function onDndChanged() {
            root.dndEnabled = Ryoku.Flags.dnd;
        }

        target: Ryoku.Flags
    }

    Connections {
        function onBarIslandModeChanged() {
            root.pruneActiveNotifications();
        }

        target: SettingsService
    }

    Connections {
        function onNotificationRequested(summary, body, icon) {
            root.notify(summary, body, icon, "Pomodoro");
        }

        target: PomodoroService
    }

    Connections {
        property int _prevLevel: -1

        function onBatteryLevelChanged() {
            let status = SystemInfoService.batteryStatus;
            let level = SystemInfoService.batteryLevel;
            if (!SystemInfoService.hasBattery || level <= 0 || level === _prevLevel)
                return ;

            if (_prevLevel !== -1 && status === "Discharging") {
                if ((level <= 5 && _prevLevel > 5) || (level <= 10 && _prevLevel > 10) || (level <= 20 && _prevLevel > 20))
                    OsdService.displayMessage("Low Battery", level + "%", "warning", false);

            }
            _prevLevel = level;
        }

        target: SystemInfoService
    }

    ListModel {
        id: activeListModel
    }

    ListModel {
        id: historyListModel
    }

}
