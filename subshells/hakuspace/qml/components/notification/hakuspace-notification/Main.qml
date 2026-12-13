import QtQuick
import "../../../hakuspace/services"
import "../../../hakuspace/components/notification" as Notification

// One HakuSpace notification banner in Ryoku's notification column. Ryoku keeps
// the notification server, the column and the timing; this draws upstream's
// popup card (NotificationCard as NotificationPopup lays it out: compact, no
// border, on the rounded surface group) from upstream's record snapshot of the
// notification. The card's × dismisses it through Ryoku.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false

    // Upstream's popup group width (NotificationPopup.popupWidth).
    readonly property real popupWidth: 450
    readonly property var record: {
        var n = root.notification
        if (!n) return null
        var record = NotificationStore.snapshot(n)
        // Banners the shell sends itself name a Material glyph; the card shows its bell instead.
        if (String(record.appIcon || "").startsWith("material:")) record.appIcon = ""
        return record
    }

    implicitWidth: Math.ceil(root.popupWidth * root.us)
    implicitHeight: Math.ceil(card.implicitHeight * root.us)

    Rectangle {
        width: root.popupWidth
        height: card.implicitHeight
        scale: root.us
        transformOrigin: Item.TopLeft
        radius: Theme.largeRadius + 4
        color: Theme.surface
        clip: true
        visible: root.record !== null

        Notification.NotificationCard {
            id: card
            record: root.record || ({})
            compact: true
            width: parent.width
            cardRadius: 0
            cardPadding: Theme.cardPadding + Theme.spaceXs
            showBorder: false
            color: "transparent"
        }
    }
}
