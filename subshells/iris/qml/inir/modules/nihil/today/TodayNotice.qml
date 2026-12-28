pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Notifications
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// One notification kept: the app's mark, the summary and when, the body under them. A tap or Enter opens it as its
// sender asks; the cross on the body's line, or Delete, lets it go.
MouseArea {
    id: root

    required property var entry

    readonly property string body: String(root.entry?.body ?? "").replace(/<[^>]*>/g, "").replace(/\s+/g, " ").trim()
    readonly property bool critical: root.entry?.urgency === NotificationUrgency.Critical

    function when(time: real): string {
        const minutes = Math.floor((DateTime.clock.date.getTime() - time) / 60000)
        if (minutes < 1) return Translation.tr("Now")
        if (minutes < 60) return Translation.tr("%1 min").arg(minutes)
        const then = new Date(time)
        if (then.toDateString() === new Date().toDateString())
            return Qt.formatTime(then, Config.options?.time?.format ?? "hh:mm")
        return then.toLocaleDateString(Translation.locale, "d MMM")
    }

    height: Math.max(NihilStyle.s(60), words.implicitHeight + NihilStyle.s(24))
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    // Enter opens it; Delete, which the list it sits in handles, lets it go.
    activeFocusOnTab: true
    Keys.onSpacePressed: root.clicked(null)
    Keys.onReturnPressed: root.clicked(null)
    Accessible.role: Accessible.Button
    Accessible.name: root.entry?.summary ?? ""
    Accessible.description: root.body
    onClicked: Notifications.open(root.entry.notificationId)
    function drop(): void {
        Notifications.discardNotification(root.entry.notificationId)
    }

    Rectangle {
        anchors.fill: parent
        radius: NihilStyle.radiusCard
        color: root.containsMouse || drop.containsMouse || root.activeFocus ? NihilStyle.fillHover : NihilStyle.fill
        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
    }
    NAppIcon {
        id: mark
        x: NihilStyle.s(12)
        anchors.verticalCenter: parent.verticalCenter
        appId: root.entry?.appIcon || root.entry?.appName || ""
        label: root.entry?.appName || root.entry?.appIcon || ""
        size: NihilStyle.s(32)
    }
    Column {
        id: words
        x: mark.x + mark.width + NihilStyle.s(10)
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - NihilStyle.s(12)
        spacing: NihilStyle.s(1)
        Item {
            width: parent.width
            height: title.implicitHeight
            NText {
                id: title
                width: parent.width - time.implicitWidth - NihilStyle.spacing
                text: root.entry?.summary || root.entry?.appName || ""
                font.pixelSize: NihilStyle.textSmall
                font.weight: Font.DemiBold
                color: root.critical ? NihilStyle.danger : NihilStyle.text
            }
            NText {
                id: time
                anchors.right: parent.right
                text: root.when(root.entry?.time ?? Date.now())
                font.pixelSize: NihilStyle.textCaption
                color: NihilStyle.textTertiary
            }
        }
        NText {
            width: parent.width - NihilStyle.s(26)
            visible: text.length > 0
            text: root.body
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 2
            font.pixelSize: NihilStyle.textCaption
            color: NihilStyle.textSecondary
        }
    }
    NButton {
        id: drop
        anchors.right: parent.right
        anchors.rightMargin: NihilStyle.s(6)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: NihilStyle.s(6)
        width: NihilStyle.s(26)
        height: width
        radius: width / 2
        opacity: root.containsMouse || drop.containsMouse || root.activeFocus ? 1 : 0
        icon: "close"
        iconSize: NihilStyle.s(14)
        activeFocusOnTab: false
        Accessible.name: Translation.tr("Dismiss")
        onClicked: root.drop()
    }
    NFocusRing { round: NihilStyle.radiusCard }
}
