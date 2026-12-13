import "../.."
import "../../shared/common"
import "../../shared/common/animations"
import "../../shared/common/widgets"
import "../../shared/services"
import "../../shared/common/notifications"
import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Controls
import QtQuick.Layouts

HyperionShape.StyleRect {
    id: root
    radius: Appearance.rounding.normal
    color: Appearance.colors.colLayer1
    clipContent: true

    property bool collapsed: false
    property int entranceTrigger: -1
    readonly property real contentMargin: 5
    // The collapsed pill keeps the same inset on every edge; the collapsed
    // height therefore carries the vertical margins too, otherwise the status
    // row would be clipped by the card's clip.
    readonly property real collapsedHeight: notificationList.collapsedHeight + contentMargin * 2
    readonly property real minimumExpandedHeight: notificationList.minimumExpandedHeight + contentMargin * 2
    implicitHeight: collapsed ? collapsedHeight : 250

    NotificationList {
        id: notificationList
        anchors.fill: parent
        anchors.margins: root.contentMargin
        collapsed: root.collapsed
        entranceTrigger: root.entranceTrigger
    }
}
