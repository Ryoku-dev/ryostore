import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/common/widgets"
import "../../../services"

// One ii notification card for one of Ryoku's notifications. Ryoku keeps the
// server and the column; ii's Notifications seam wraps the same notification,
// so the card keeps upstream's actions, grouping look and swipe to dismiss.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: ""
    property bool showImages: true

    // ii's singletons pull each other in at creation through chains close to the
    // ten nested creations QML allows; one first touched from inside this card's
    // creation fails for good (Translation did: "Property 'tr' ... is not a
    // function"). PanelHost.boot() builds them on an event-loop turn of its own,
    // and the card waits for it.
    readonly property bool ready: PanelHost.booted

    readonly property var wrapper: {
        const n = root.notification;
        if (!n || !root.ready)
            return null;
        return Notifications.list.find(item => item && item.notification === n) ?? null;
    }
    readonly property var group: root.wrapper ? ({
        appName: root.wrapper.appName,
        appIcon: root.wrapper.appIcon,
        notifications: [root.wrapper],
        time: root.wrapper.time
    }) : null

    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }

    // The card the one-slot Repeater below holds.
    property Item card: null

    implicitWidth: root.card ? root.card.implicitWidth : 0
    implicitHeight: root.group && root.card ? root.card.implicitHeight : 0

    // Upstream draws NotificationGroup as a list delegate and reads the
    // delegate's `index` (stacking order, swipe neighbours); a one-slot
    // Repeater gives this lone card that context, as index 0.
    Repeater {
        model: root.ready ? 1 : 0

        NotificationGroup {
            id: card
            width: root.width
            visible: root.group !== null
            popup: true
            notificationGroup: root.group
            Component.onCompleted: root.card = card
            Component.onDestruction: {
                if (root.card === card)
                    root.card = null;
            }
        }
    }
}
