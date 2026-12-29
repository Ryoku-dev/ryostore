pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

// What comes next: small leads with the next event alone; larger lists them, each with its calendar's colour, what
// it is and when.
WaffleWidgetFace {
    id: root

    readonly property date now: DateTime.clock.date
    readonly property var events: Array.from(root.widget.upcomingEvents ?? [])
    readonly property real rowHeight: root.dp(root.large ? 48 : 42)
    readonly property int fits: Math.max(1, Math.floor((root.contentHeight - head.height - root.dp(8)) / root.rowHeight))
    readonly property var shown: root.events.slice(0, root.fits)

    function when(event: var): date {
        return new Date(event?.dateTime ?? event?.startDate ?? 0)
    }
    function titleOf(event: var): string {
        return String(event?.title || event?.summary || Translation.tr("Event"))
    }
    function clock(at: date): string {
        return Translation.locale.toString(at, String(Config.options?.time?.format ?? "hh:mm").replace(/:ss/, ""))
    }
    function whenText(event: var): string {
        const at = root.when(event)
        const today = new Date(root.now)
        today.setHours(0, 0, 0, 0)
        const day = new Date(at)
        day.setHours(0, 0, 0, 0)
        const days = Math.round((day.getTime() - today.getTime()) / 86400000)
        const time = event.allDay ? Translation.tr("All day") : root.clock(at)
        const minutes = Math.round((at.getTime() - root.now.getTime()) / 60000)
        if (!event.allDay && minutes >= 0 && minutes < 60)
            return minutes < 1 ? Translation.tr("Now") : Translation.tr("In %1 min").arg(minutes)
        if (days === 0)
            return time
        if (days === 1)
            return Translation.tr("Tomorrow") + " · " + time
        const name = Translation.locale.toString(at, days < 7 ? "dddd" : "ddd d")
        return name.charAt(0).toUpperCase() + name.slice(1) + " · " + time
    }
    function tint(event: var): color {
        const value = String(event?.sourceColor ?? "")
        return value.length > 0 ? value : root.accent
    }

    FaceHead {
        id: head
        face: root
        glyph: "calendar"
        title: {
            const name = Translation.locale.toString(root.now, "dddd")
            return name.charAt(0).toUpperCase() + name.slice(1)
        }
        trailing: Translation.locale.toString(root.now, root.small ? "d MMM" : "d MMMM")
    }

    FaceBlank {
        face: root
        visible: root.events.length === 0
        anchors.verticalCenterOffset: head.height / 2
        glyph: "calendar"
        title: Translation.tr("Nothing planned")
        detail: Translation.tr("Events from your calendars show here")
    }

    // Small: the next one, its title as large as the room allows, when at the foot.
    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: head.bottom
        anchors.topMargin: root.dp(6)
        anchors.bottom: parent.bottom
        visible: root.small && root.events.length > 0

        Rectangle {
            id: mark
            width: root.dp(3)
            height: parent.height
            radius: width / 2
            color: root.events.length > 0 ? root.tint(root.events[0]) : root.accent
        }
        FaceText {
            anchors.left: mark.right
            anchors.leftMargin: root.dp(10)
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: nextWhen.top
            anchors.bottomMargin: root.dp(5)
            text: root.events.length > 0 ? root.titleOf(root.events[0]) : ""
            wrapMode: Text.Wrap
            maximumLineCount: 3
            verticalAlignment: Text.AlignTop
            font.pixelSize: root.dp(16)
            font.weight: Font.DemiBold
            color: root.foreground
        }
        FaceText {
            anchors.left: mark.right
            anchors.leftMargin: root.dp(10)
            anchors.right: parent.right
            id: nextWhen
            anchors.bottom: parent.bottom
            text: root.events.length > 0 ? root.whenText(root.events[0]) : ""
            font.pixelSize: root.dp(13)
            font.weight: Font.Medium
            color: root.accent
        }
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: head.bottom
        anchors.topMargin: root.dp(8)
        visible: !root.small

        Repeater {
            model: root.small ? [] : root.shown

            delegate: Item {
                id: entry
                required property var modelData
                required property int index
                readonly property string location: String(entry.modelData.location ?? "")

                width: parent.width
                height: root.rowHeight

                Rectangle {
                    id: stripe
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.dp(3)
                    height: parent.height - root.dp(10)
                    radius: width / 2
                    color: root.tint(entry.modelData)
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: stripe.right
                    anchors.right: parent.right
                    anchors.leftMargin: root.dp(10)
                    height: 1
                    visible: entry.index + 1 < root.shown.length
                    color: Qt.alpha(root.foreground, 0.09)
                }
                Column {
                    anchors.left: stripe.right
                    anchors.leftMargin: root.dp(10)
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.dp(2)
                    FaceText {
                        width: parent.width
                        text: root.titleOf(entry.modelData)
                        font.pixelSize: root.dp(root.large ? 15 : 14)
                        font.weight: entry.index === 0 ? Font.DemiBold : Font.Medium
                        color: root.foreground
                    }
                    FaceText {
                        width: parent.width
                        text: root.whenText(entry.modelData)
                            + ((root.widget.showLocation ?? false) && entry.location.length > 0 ? " · " + entry.location : "")
                        font.pixelSize: root.dp(12)
                        color: entry.index === 0 ? root.accent : root.foregroundSecondary
                    }
                }
            }
        }
    }
}
