import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../services"
import "../../../modules/waffle/notificationCenter"

// One Waffle toast for one of Ryoku's notifications: upstream's WSingleNotification
// (app header, body, image, actions, swipe and the dismiss slide). Ryoku keeps the
// server and the column; the item's Notifications seam wraps the same
// notification, so actions and dismiss reach Ryoku's server.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: ""
    property bool showImages: true

    // ii's singletons build on an event-loop turn of their own (see the ii card)
    readonly property bool ready: PanelHost.booted

    readonly property var wrapper: {
        const n = root.notification;
        if (!n || !root.ready)
            return null;
        return Notifications.list.find(item => item && item.notification === n) ?? null;
    }

    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }

    implicitWidth: 396
    implicitHeight: card.item ? card.item.implicitHeight : 0

    Loader {
        id: card
        width: root.width
        active: root.wrapper !== null
        sourceComponent: WSingleNotification {
            width: card.width
            notification: root.wrapper
        }
    }
}
