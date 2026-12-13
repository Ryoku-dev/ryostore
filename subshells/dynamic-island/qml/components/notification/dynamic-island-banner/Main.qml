pragma ComponentBehavior: Bound

import QtQuick
import shell.services as Shell
import "../../.."

// The island's glass notification banner as one card in the shell's
// notification column. The shell keeps the server, the column, the queue and
// the timeouts; this draws the upstream `banner` variant of NotifCard and
// answers its gestures against the shell's queue. While this item's own bar
// is loaded the island lifts toasts into its stacked banners itself
// (Notifs.takesBanners), so the card stays empty instead of drawing twice.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    readonly property bool islandDraws: Notifs.takesBanners && Config.s.notifications

    visible: !root.islandDraws
    implicitWidth: 400
    implicitHeight: root.islandDraws ? 0 : card.implicitHeight

    NotifCard {
        id: card
        width: root.width
        notif: root.notification
        variant: "banner"

        // a click runs the default action; without one it opens the island's
        // Notification Center while the island is on screen
        onActivated: {
            const n = root.notification;
            if (!n) return;
            const acts = n.actions || [];
            for (let i = 0; i < acts.length; i++) {
                if (acts[i].identifier === "default") {
                    acts[i].invoke();
                    Shell.Notifs.removePopup(n);
                    return;
                }
            }
            Shell.Notifs.removePopup(n);
            if (Runtime.barUsers > 0 && !Notifs.centerOpen)
                Notifs.toggleCenter("");
        }
        // swiped away: off the screen, still in the history
        onHidden: if (root.notification) Shell.Notifs.removePopup(root.notification)
        onCleared: if (root.notification) Shell.Notifs.dismiss(root.notification)
    }
}
