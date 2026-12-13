pragma ComponentBehavior: Bound

import QtQuick
import shell.services as Ryoku
import "../../../modules/theme"
import "../../../modules/components"
import "../../../modules/services"
import "../../../modules/notifications"

// One 0xta notification card for Ryoku's notification column. Ryoku keeps the
// server, the column and each card's lifespan; the card is upstream's popup
// notification (NotificationDelegate as NotificationPopup lays it out) in the
// island's popup plate. Dismiss, actions and hover-pause go through the item's
// Notifications service, which forwards them to Ryoku's Notifs.
Item {
    id: root
    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    // In the whole 0xta desktop the island already shows each popup (upstream's
    // notch view), so the card stays empty instead of drawing it twice.
    readonly property bool island: OxtaDesktop.hosted("notification")

    // 0xta's own record of this notification (its resolved icon path), once
    // Notifications has mirrored it from Ryoku's server.
    readonly property var mirrored: root.notification
        ? (Notifications.list.find(n => n.id === root.notification.id) ?? null) : null

    // The notification in the shape upstream's delegate reads.
    readonly property var entry: {
        const n = root.notification;
        if (!n)
            return null;
        const m = root.mirrored;
        return {
            id: n.id,
            appName: m?.appName || n.appName || "Unknown",
            appIcon: m?.appIcon || n.appIcon || "",
            cachedAppIcon: m?.cachedAppIcon || "",
            image: root.showImages ? (n.image || "") : "",
            cachedImage: "",
            summary: n.summary || "",
            body: n.body || "",
            time: m?.time || Ryoku.Notifs.arrivalMs[n.id] || Date.now(),
            urgency: n.urgency,
            actions: Array.from(n.actions || []).map(a => ({ identifier: a.identifier, text: a.text })),
            isCached: false,
            popup: true
        };
    }
    readonly property bool drawn: !root.island && root.entry !== null
        && (root.entry.summary !== "" || root.entry.body !== "")

    visible: root.drawn
    implicitWidth: 420 + 48
    implicitHeight: root.drawn ? plate.implicitHeight : 0

    StyledRect {
        id: plate
        variant: "bg"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: delegate.implicitHeight + 32
        radius: Styling.radius(20)

        layer.enabled: root.drawn
        layer.effect: Shadow {}

        // Upstream's popup holds every timeout while the pointer rests on it.
        HoverHandler {
            enabled: root.drawn
            onHoveredChanged: {
                if (hovered)
                    Notifications.pauseAllTimers();
                else
                    Notifications.resumeAllTimers();
            }
        }

        NotificationDelegate {
            id: delegate
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 16
            notificationObject: root.entry
            expanded: true
            onlyNotification: true
        }
    }
}
