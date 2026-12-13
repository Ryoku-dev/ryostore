import QtQuick
import "../../../Core"
import "../../../Modules/Bar/Styles/Island" as IslandStyle
import "../../../Modules/Notifications" as NotificationsModule

// Ryoku notification card in minflair's banner look: upstream's notification
// content (icon, sender, message and the countdown bar) on the island pill
// background it unfolds into. Ryoku keeps the notification server, the column
// and dismissal; this card only draws one notification.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    // Upstream's delegate reads a progress value that counts down over the
    // banner's display time; Ryoku hands the lifespan instead.
    QtObject {
        id: notifProxy

        readonly property string appName: root.notification ? (root.notification.appName || "") : ""
        readonly property string summary: root.notification ? (root.notification.summary || "") : ""
        readonly property string body: root.notification ? (root.notification.body || "") : ""
        readonly property string appIcon: root.notification && root.showImages ? (root.notification.appIcon || "") : ""
        readonly property string image: root.notification && root.showImages ? (root.notification.image || "") : ""
        readonly property int urgency: root.notification ? root.notification.urgency : 1
        property real progress: 1
    }

    implicitWidth: 380
    implicitHeight: Math.max(76, content.implicitHeight + Constants.sizeXs)

    NumberAnimation {
        target: notifProxy
        property: "progress"
        from: 1
        to: 0
        duration: Math.max(1, root.lifespanMs)
        running: root.lifespanMs > 0 && root.visible
    }

    IslandStyle.IslandBackground {
        anchors.fill: parent
        radius: Constants.size3Xl

        NotificationsModule.NotificationDelegateContent {
            id: content

            anchors.fill: parent
            notifData: notifProxy
        }

    }

}
