pragma ComponentBehavior: Bound

import QtQuick
import shell.services as Platform
import "../../../Singletons"
import "../../.."

/**
 * Ricelin's notification toast as the desktop notification card: the pill's
 * toast content (icon tile, app eyebrow, summary, body, action pills) on the
 * pill body. Ryoku keeps the notification server, the column and each card's
 * lifespan; a click raises the app and lets the card go.
 *
 * While Ricelin's bar runs its pill already grows into each toast in place, so
 * the card then takes no room in Ryoku's column.
 */
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    readonly property bool inPill: Runtime.barUsers > 0
    readonly property real s: root.us * Flags.uiScale
    readonly property real cardWidth: Math.min(root.width > 0 ? root.width : 342 * root.s, 342 * root.s)
    // room for the pill's drop shadow under the body
    readonly property real halo: 8 * root.s

    implicitWidth: 342 * root.s
    implicitHeight: root.inPill || !toast.item ? 0 : Math.ceil(card.height + 2 * root.halo)
    visible: !root.inPill && root.notification !== null

    PillCard {
        id: card
        s: root.s
        y: root.halo
        x: root.position === "Left" ? root.halo
            : root.position === "Center" ? (root.width - width) / 2
            : root.width - width - root.halo
        width: root.cardWidth - root.halo
        height: (toast.item ? toast.item.implicitHeight : 0) + 24 * root.s

        Loader {
            id: toast
            active: root.notification !== null
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: 12 * root.s
            anchors.leftMargin: 16 * root.s
            anchors.rightMargin: 16 * root.s
            sourceComponent: Toast {
                s: root.s
                live: false
                notif: root.notification
                onActivated: Platform.Notifs.removePopup(root.notification)
            }
        }
    }
}
