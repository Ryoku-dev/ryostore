/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../ryoku"
import "../../../modules/notifications"

// Ryoku modular notification card contribution (`pyromaniac-notifications`).
// Loaded by NotificationColumn when Shells.selected("notification") selects this item.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: true

    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    RyokuAdapter {}

    PyroNotifCard {
        id: card
        anchors.fill: parent
        notification: root.notification
        us: root.us
        lifespanMs: root.lifespanMs
        position: root.position
        showImages: root.showImages
    }
}
