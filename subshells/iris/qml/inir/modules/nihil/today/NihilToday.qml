pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.nihil.style
import inir.modules.nihil.state

// The day, on the slab pulled from under the clock: the month and what comes next, then what arrived, newest first. A
// panel of its own stacks them; the dashboard sets them side by side.
Item {
    id: root

    property var screen: null
    property bool open: false
    property bool slim: false

    readonly property bool narrow: root.slim || root.width < NihilStyle.s(600) || root.height < NihilStyle.s(456)
    readonly property real side: NihilStyle.s(16)
    readonly property var notices: [...Notifications.list].sort((a, b) => b.time - a.time)
    readonly property real idealWidth: NihilStyle.s(348)
    readonly property real idealHeight: Math.min(NihilStyle.s(640), stream.topPad + stack.implicitHeight + root.side)

    Component.onCompleted: Notifications.ensureInitialized()

    function go(at: int): void {
        if (at < 0) return calendar.forceActiveFocus()
        notes.itemAt(Math.min(at, notes.count - 1))?.forceActiveFocus()
    }

    TodayCalendar {
        id: calendar
        parent: root.narrow ? calendarSlot : root
        x: root.narrow ? 0 : root.side
        y: root.narrow ? 0 : root.side
        width: root.narrow ? root.width - root.side * 2 : Math.round(NihilStyle.clamp(root.width * 0.42, NihilStyle.s(280), NihilStyle.s(340)))
        height: implicitHeight
        cell: root.narrow ? NihilStyle.s(34) : NihilStyle.s(40)
        live: root.open
    }

    NScroller {
        id: stream
        x: root.narrow ? 0 : calendar.x + calendar.width + NihilStyle.s(10)
        width: root.width - x
        height: root.height
        sidePad: root.side
        topPad: root.side
        bottomPad: root.side

        Column {
            id: stack
            width: parent.width
            spacing: NihilStyle.s(6)

            Item {
                id: calendarSlot
                width: parent.width
                visible: root.narrow
                height: root.narrow ? calendar.height + NihilStyle.s(10) : 0
            }
            TodayAgenda {
                id: agenda
                width: parent.width
                selected: calendar.selected
                entries: calendar.entries
            }
            NHead {
                id: head
                width: parent.width
                title: Translation.tr("Notifications")
                note: root.notices.length > 0 ? String(root.notices.length) : ""
                NButton {
                    width: NihilStyle.s(30)
                    height: width
                    tone: "transparent"
                    icon: Notifications.silent ? "notifications_paused" : "bell"
                    iconSize: NihilStyle.s(16)
                    highlighted: Notifications.silent
                    Accessible.name: Translation.tr("Do not disturb")
                    onClicked: Notifications.toggleSilent()
                }
                NButton {
                    visible: root.notices.length > 0
                    width: NihilStyle.s(30)
                    height: width
                    tone: "transparent"
                    icon: "delete_sweep"
                    iconSize: NihilStyle.s(16)
                    Accessible.name: Translation.tr("Clear all")
                    onClicked: Notifications.discardAllNotifications()
                }
            }

            Item {
                width: parent.width
                height: Math.max(emptyState.implicitHeight + NihilStyle.s(8), root.narrow ? NihilStyle.s(88)
                    : stream.height - stream.topPad - stream.bottomPad - agenda.height - head.height - stack.spacing * 2)
                visible: root.notices.length === 0
                NEmpty {
                    id: emptyState
                    compact: true
                    anchors.centerIn: parent
                    width: parent.width
                    icon: Notifications.silent ? "notifications_paused" : "notifications"
                    title: Translation.tr("All caught up")
                    note: Notifications.silent ? Translation.tr("Do not disturb is on") : Translation.tr("New notifications land here")
                }
            }

            Repeater {
                id: notes
                // Delete draws the list anew: the keys stay at the same place in it.
                property int held: -1
                model: root.notices.slice(0, 60)
                onModelChanged: if (notes.held >= 0) Qt.callLater(() => {
                    root.go(Math.min(notes.held, notes.count - 1))
                    notes.held = -1
                })
                delegate: TodayNotice {
                    id: notice
                    required property var modelData
                    required property int index
                    width: stack.width
                    entry: notice.modelData
                    Keys.onDeletePressed: { notes.held = notice.index; notice.drop() }
                    Keys.onUpPressed: root.go(notice.index - 1)
                    Keys.onDownPressed: root.go(notice.index + 1)
                }
            }
        }
    }
}
