import QtQuick
import "../parts"
import "../lib/format.js" as Format

// The notification history, do not disturb and clear all.
PanelBody {
    id: root

    objectName: "panel-notifications"
    title: root.look.tr("Notifications")
    meta: root.backend.notifications.length > 0
        ? root.look.tr(root.backend.notifications.length === 1 ? "%1 new (one)" : "%1 new",
            [root.backend.notifications.length]) : ""
    spacing: 8

    // the time the ages are counted from, refreshed while the panel is open
    property double stamp: Date.now()
    Timer {
        interval: 30000
        repeat: true
        running: true
        onTriggered: root.stamp = Date.now()
    }

    T {
        visible: root.backend.notifications.length === 0
        width: parent.width
        height: 48
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        look: root.look
        text: root.look.tr("No notifications")
        color: root.look.muted
    }
    Flickable {
        visible: root.backend.notifications.length > 0
        width: parent.width
        height: visible ? Math.min(contentHeight, 4 * 56 - 6) : 0
        contentHeight: list.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
            id: list
            width: parent.width
            Repeater {
                model: root.backend.notifications
                delegate: Item {
                    id: entry
                    required property var modelData
                    required property int index
                    readonly property var age: Format.ago(entry.modelData.time,
                        root.backend.fixedNow !== null ? root.backend.fixedNow.getTime() : root.stamp)
                    objectName: "note-" + entry.modelData.key
                    width: list.width
                    height: 56
                    HoverHandler { id: over }
                    ListRow {
                        y: 4
                        width: parent.width
                        look: root.look
                        title: entry.modelData.app || entry.modelData.summary
                        detail: entry.modelData.app ? entry.modelData.summary || entry.modelData.body
                            : entry.modelData.body
                        appIcon: entry.modelData.icon
                        trailing: over.hovered ? "✕"
                            : entry.modelData.time > 0 ? root.look.tr(entry.age.text, entry.age.args) : ""
                        onClicked: root.backend.dismiss(entry.modelData.key)
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        visible: entry.index < root.backend.notifications.length - 1
                        color: root.look.line
                    }
                }
            }
        }
    }
    Meta {
        visible: root.backend.notifications.length > 4
        look: root.look
        label: root.look.tr("+%1 more", [root.backend.notifications.length - 4])
    }
    Divider { look: root.look; width: parent.width }
    Item {
        width: parent.width
        height: 26
        T {
            anchors.verticalCenter: parent.verticalCenter
            look: root.look
            text: root.look.tr("Do not disturb")
        }
        Switch {
            objectName: "dnd"
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            look: root.look
            on: root.backend.dnd
            onToggled: on => root.backend.setDnd(on)
        }
    }
    Button {
        objectName: "clearAll"
        width: parent.width
        look: root.look
        label: root.look.tr("Clear all")
        onClicked: root.backend.clearNotifications()
    }
}
