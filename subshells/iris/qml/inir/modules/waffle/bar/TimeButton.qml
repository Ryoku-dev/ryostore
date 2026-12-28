import QtQuick
import inir.services
import inir.modules.waffle.looks
import inir.modules.waffle.state

BarButton {
    id: root

    readonly property int count: Notifications.list.length
    readonly property bool counted: root.count > 0 && !Notifications.silent && (Lattice.bar.notifications?.showUnreadCount ?? true)

    checked: WaffleState.notificationCenterOpen
    contentWidth: row.implicitWidth
    tip: Translation.locale.toString(DateTime.clock.date, "dddd, MMMM d, yyyy")
        + (root.count > 0 ? "\n" + Translation.tr("%1 notification(s)").arg(root.count) : "")
    onClicked: WaffleState.notificationCenterOpen = !WaffleState.notificationCenterOpen

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Lattice.space3

        Column {
            anchors.verticalCenter: parent.verticalCenter
            LText {
                anchors.right: parent.right
                text: DateTime.timeDisplay
                kind: "caption"
                tabular: true
            }
            LText {
                anchors.right: parent.right
                text: DateTime.date
                kind: "caption"
                tabular: true
            }
        }
        LBadge {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.counted || scale > 0
            text: root.count > 9 ? "9+" : String(root.count)
            scale: root.counted ? 1 : 0
            Behavior on scale { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.OutBack } }
        }
        LIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifications.silent
            name: "alert-snooze"
            color: Lattice.textSecondary
        }
    }
}
