pragma ComponentBehavior: Bound

import QtQuick
import "../../../shared"
import "../../../shared/common"
import "../../../shared/common/widgets"
import "../../../shared/services"

// Imi's notification card as the notification part: one popup group card
// (the app header, the notification, its actions) in Ryoku's notification
// column, which keeps the server, the queue and the timeouts. Dismissing or
// timing the card out goes through Imi's Notifications service, which hands it
// back to the shell's queue. While Imi's own bar is loaded and no other item's
// notification design is selected, the bar draws its popups itself
// (Runtime.barDraws), so this card stays empty instead of drawing twice.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    readonly property bool barDraws: Runtime.barDraws("notification")
    // NotificationGroup reads the list index its delegates carry; this card is
    // the only one in its slot.
    readonly property int index: 0
    // Imi's wrapper for the shell's notification, made once the card exists.
    property var wrapper: null
    readonly property var group: root.wrapper ? ({
        appName: root.wrapper.appName,
        appIcon: root.wrapper.appIcon,
        notifications: [root.wrapper],
        time: root.wrapper.time
    }) : null

    Component.onCompleted: {
        Runtime.componentUsers++;
        if (root.notification)
            root.wrapper = Notifications.ensureWrapper(root.notification);
    }
    Component.onDestruction: Qt.callLater(() => Runtime.componentUsers--)

    visible: !root.barDraws && root.group !== null
    implicitWidth: Appearance.sizes.notificationPopupWidth
    implicitHeight: root.visible ? card.implicitHeight : 0

    NotificationGroup {
        id: card
        width: root.width
        popup: true
        zoom: Config.options.notifications.zoomPercent / 100
        notificationGroup: root.group
    }
}
