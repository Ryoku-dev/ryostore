import QtQuick
import Quickshell.Services.Notifications
import shell.services as Ryoku
import "../../../modules/tansu/notificationPopup"

// One Tansu notification card (upstream NotificationPopupCard) inside Ryoku's
// notification column. Ryoku keeps the server, the column and the timing;
// the card reports clicks: a click runs the app's default action (else hides
// the popup), a middle click hides it, a right click or swipe dismisses it.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false

    readonly property string iconSource: {
        const n = root.notification
        if (!n)
            return ""
        // "material:<glyph>" marks a notification the shell sent itself; the card
        // draws those as a badge, so the name passes through unchanged.
        if (String(n.appIcon || "").startsWith("material:"))
            return n.appIcon
        if (root.showImages && n.image)
            return Ryoku.Notifs.imageUrl(n.image, false)
        return n.appIcon ? Ryoku.Notifs.imageUrl(n.appIcon, true) : ""
    }

    implicitWidth: card.width * root.us
    implicitHeight: card.height * root.us

    function defaultAction() {
        const actions = root.notification ? (root.notification.actions || []) : []
        return actions.find(a => a.identifier === "default") ?? null
    }

    NotificationPopupCard {
        id: card
        scale: root.us
        transformOrigin: Item.TopLeft

        key: root.notification ? String(root.notification.id) : ""
        app: root.notification ? (root.notification.appName || "") : ""
        title: root.notification ? (root.notification.summary || "") : ""
        body: root.notification ? (root.notification.body || "") : ""
        urgency: root.notification ? Number(root.notification.urgency) : NotificationUrgency.Normal
        icon: root.iconSource
        leaving: false

        onActivated: {
            const action = root.defaultAction()
            if (action)
                action.invoke()
            else
                Ryoku.Notifs.removePopup(root.notification)
        }
        onClosed: Ryoku.Notifs.removePopup(root.notification)
        onDismissed: Ryoku.Notifs.dismiss(root.notification)
    }
}
