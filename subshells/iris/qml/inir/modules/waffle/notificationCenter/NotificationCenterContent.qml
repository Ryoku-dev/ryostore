pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

WBarAttachedPanelContent {
    id: root
    nativeBackdrop: true
    blurPieces: [notificationPane.blurRegion, calendarPane.blurRegion]

    readonly property bool barAtBottom: Config.options?.waffles?.bar?.bottom ?? false
    revealFromSides: true
    revealFromLeft: false

    property bool collapsed: false
    readonly property int notificationCount: Notifications.list.length
    readonly property bool hasNotifications: notificationCount > 0

    property real openCalendarHeight: 0
    Binding on openCalendarHeight {
        when: !root.collapsed
        value: calendarPane.implicitHeight
        restoreMode: Binding.RestoreNone
    }
    readonly property real roomBesideOpenCalendar: root._screenH - Looks.barReach(root._screen) - root.visualMargin * 2
        - root.openCalendarHeight - contentLayout.spacing - Looks.dp(8)
    function fitCalendar(): void {
        if (root.roomBesideOpenCalendar < Looks.dp(200))
            root.collapsed = true
    }
    onPresentedChanged: if (root.presented) root.fitCalendar()
    Component.onCompleted: if (root.presented) Qt.callLater(root.fitCalendar)

    contentItem: ColumnLayout {
        id: contentLayout
        spacing: Looks.dp(12)

        // Notification area
        Item {
            id: notificationArea
            Layout.fillWidth: true
            // the pane grows with its notifications into the room the calendar and the taskbar leave
            readonly property real room: root._screenH - Looks.barReach(root._screen) - root.visualMargin * 2
                - calendarPane.implicitHeight - contentLayout.spacing - Looks.dp(8)
            Layout.preferredHeight: notificationPane.implicitHeight
            implicitWidth: notificationPane.implicitWidth
            visible: notificationArea.room >= paneContent.headerHeight

            WPane {
                id: notificationPane
                nativeBackdrop: root.nativeBackdrop
                anchors.fill: parent
                screenX: root.panelScreenX + root.visualMargin
                screenY: root.panelScreenY + root.visualMargin
                screenWidth: root._screenW
                screenHeight: root._screenH
                contentItem: NotificationPaneContent {
                    id: paneContent
                    implicitWidth: Lattice.s(358)
                    // a pane draws at its content's size: the cap goes to the content
                    maxHeight: Math.max(paneContent.headerHeight, Math.min(Looks.dp(640), notificationArea.room))
                }
            }
        }

        // Calendar pane
        WPane {
            id: calendarPane
            nativeBackdrop: root.nativeBackdrop
            Layout.fillWidth: true
            screenX: root.panelScreenX + root.visualMargin
            screenY: root.panelScreenY + root.visualMargin + notificationArea.height + Looks.dp(12)
            screenWidth: root._screenW
            screenHeight: root._screenH
            contentItem: WPanelPageColumn {
                id: calendarColumnLayout
                DateHeader {
                    Layout.fillWidth: true
                    collapsed: root.collapsed
                    onCollapsedChanged: if (collapsed !== root.collapsed) root.collapsed = collapsed
                }

                CalendarWidget {
                    Layout.fillWidth: true
                    collapsed: root.collapsed
                    onCollapsedChanged: if (collapsed !== root.collapsed) root.collapsed = collapsed
                }

                WPanelSeparator {}

                FocusFooter {
                    Layout.fillWidth: true
                }
            }
        }
    }

    // Keyboard shortcuts
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            root.close()
            event.accepted = true
        } else if (event.key === Qt.Key_Delete && root.hasNotifications) {
            // Delete key clears all notifications
            Notifications.discardAllNotifications()
            event.accepted = true
        } else if (event.key === Qt.Key_D && (event.modifiers & Qt.ControlModifier)) {
            // Ctrl+D toggles Do Not Disturb
            Notifications.silent = !Notifications.silent
            event.accepted = true
        }
    }
}
