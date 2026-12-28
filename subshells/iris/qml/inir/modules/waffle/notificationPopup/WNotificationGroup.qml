pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.notificationCenter

/**
 * Windows 11 style notification group with swipe-to-dismiss
 */
Item {
    id: root
    
    required property var notificationGroup
    property int index: 0
    property var qmlParent: root?.parent?.parent
    
    readonly property var notifications: (notificationGroup?.notifications ?? []).slice().reverse()
    readonly property int notificationCount: notifications.length
    readonly property bool multipleNotifications: notificationCount > 1
    readonly property bool hasCritical: notifications.some(n => n.urgency === NotificationUrgency.Critical)
    property bool expanded: false
    
    implicitHeight: background.height
    
    function dismissAll() {
        for (let i = 0; i < notifications.length; i++) {
            Notifications.discardNotification(notifications[i].notificationId)
        }
    }

    // Swipe to dismiss (when collapsed)
    DragManager {
        id: dragManager
        anchors.fill: parent
        interactive: !root.expanded
        automaticallyReset: false
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton

        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                root.dismissAll()
            } else if (mouse.button === Qt.LeftButton && !moved) {
                const point = mapToItem(collapsedSummaries, mouse.x, mouse.y)
                const row = collapsedSummaries.visible ? collapsedSummaries.childAt(point.x, point.y) : null
                const notification = root.notifications[row?.index ?? 0]
                if (notification) Notifications.open(notification.notificationId)
            }
        }

        onDragReleased: (diffX, diffY) => {
            if (Math.abs(diffX) > 80) {
                root.dismissAll()
            } else {
                dragManager.resetDrag()
            }
        }
    }

    // Cancel timeout on hover
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        
        onContainsMouseChanged: {
            if (containsMouse) {
                const notifs = root.notifications
                for (let i = 0; i < notifs.length; i++) {
                    Notifications.cancelTimeout(notifs[i].notificationId)
                }
            }
        }
    }

    // Shadow behind the card
    WRectangularShadow {
        visible: Appearance.effectsEnabled
        target: background
    }

    Rectangle {
        id: background
        width: parent.width
        height: content.implicitHeight + 2 * Lattice.body
        x: root.expanded ? 0 : dragManager.dragDiffX
        color: Lattice.flyout
        radius: Lattice.radiusPanel
        border.color: root.hasCritical ? Lattice.critical : Lattice.strokeSurface
        border.width: 1

        ColumnLayout {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Lattice.body
            spacing: Lattice.s(6)

            RowLayout {
                Layout.fillWidth: true
                spacing: Lattice.space3
                WNotificationAppIcon {
                    icon: root.notificationGroup?.appIcon ?? ""
                    implicitSize: Lattice.iconSize
                }
                LText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: root.notificationGroup?.appName || root.notifications[0]?.appName || ""
                    kind: "caption"
                    color: Lattice.textSecondary
                }
                WText {
                    text: NotificationUtils.getFriendlyNotifTimeString(root.notificationGroup?.time)
                    font.pixelSize: Lattice.caption
                    color: Lattice.textSecondary
                }

                LBadge { visible: root.multipleNotifications; count: root.notificationCount }
                LButton {
                    visible: root.multipleNotifications || (root.notifications[0]?.actions ?? []).some(action => action.identifier !== "default")
                    implicitHeight: Lattice.space7
                    iconSize: Lattice.caption
                    kind: "subtle"
                    icon: root.expanded ? "chevron-up" : "chevron-down"
                    tip: root.expanded ? Translation.tr("Collapse") : Translation.tr("Expand")
                    onClicked: root.expanded = !root.expanded
                }
                LButton {
                    implicitHeight: Lattice.space7
                    iconSize: Lattice.caption
                    kind: "subtle"
                    icon: "dismiss"
                    tip: root.multipleNotifications ? Translation.tr("Dismiss all") : Translation.tr("Dismiss")
                    onClicked: root.dismissAll()
                }
            }

            LText {
                Layout.fillWidth: true
                visible: !root.multipleNotifications && text !== ""
                text: root.notifications[0]?.summary ?? ""
                textFormat: Text.PlainText
                strong: true
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            // Collapsed: show first notification body
            WText {
                visible: !root.expanded && !root.multipleNotifications && text !== ""
                opacity: visible ? 1 : 0
                Layout.fillWidth: true
                text: {
                    const body = root.notifications[0]?.body ?? ""
                    const appName = root.notifications[0]?.appName ?? root.notifications[0]?.summary ?? ""
                    return NotificationUtils.processNotificationBody(body, appName).replace(/\n/g, " ")
                }
                font.pixelSize: Lattice.body
                color: Lattice.textSecondary
                elide: Text.ElideRight
                maximumLineCount: 4
                wrapMode: Text.Wrap
                
                Behavior on opacity {
                    NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                }
            }

            Column {
                id: collapsedSummaries
                visible: !root.expanded && root.multipleNotifications
                opacity: visible ? 1 : 0
                Layout.fillWidth: true
                spacing: 2
                
                Behavior on opacity {
                    NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                }

                Repeater {
                    model: Math.min(root.notificationCount, 3)

                    WText {
                        required property int index
                        width: parent.width
                        text: root.notifications[index]?.summary ?? ""
                        font.pixelSize: Lattice.body
                        color: Lattice.textSecondary
                        elide: Text.ElideRight
                        opacity: index === 2 ? 0.5 : 1
                    }
                }
            }

            // Expanded: show full items with staggered animation
            Column {
                id: expandedColumn
                visible: root.expanded
                opacity: root.expanded ? 1 : 0
                Layout.fillWidth: true
                spacing: 10

                Behavior on opacity {
                    NumberAnimation {
                        duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Looks.transition.easing.bezierCurve.decelerate
                    }
                }

                Repeater {
                    model: root.expanded ? root.notifications : []

                    WNotificationItem {
                        id: notifItem
                        required property int index
                        required property var modelData
                        width: parent.width
                        notification: modelData
                        onlyNotification: root.notificationCount === 1
                        
                        // Staggered entrance animation
                        opacity: 0
                        transform: Translate { id: itemTranslate; y: 10 }
                        
                        Component.onCompleted: {
                            // Stagger based on index
                            entranceTimer.interval = 30 * index
                            entranceTimer.start()
                        }
                        
                        Timer {
                            id: entranceTimer
                            onTriggered: entranceAnim.start()
                        }
                        
                        ParallelAnimation {
                            id: entranceAnim
                            NumberAnimation {
                                target: notifItem
                                property: "opacity"
                                to: 1
                                duration: Looks.transition.enabled ? Looks.transition.duration.medium : 0
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Looks.transition.easing.bezierCurve.decelerate
                            }
                            NumberAnimation {
                                target: itemTranslate
                                property: "y"
                                to: 0
                                duration: Looks.transition.enabled ? Looks.transition.duration.panel : 0
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Looks.transition.easing.bezierCurve.decelerate
                            }
                        }
                    }
                }
            }
        }
    }
}
