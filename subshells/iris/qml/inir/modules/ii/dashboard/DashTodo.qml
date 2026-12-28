import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.sidebarRight.todo

/**
 * To-do card. Reuses the sidebar task widget (tabs, add dialog and actions).
 * Fills the column height.
 */
DashCard {
    id: root
    title: Translation.tr("To Do")
    icon: "checklist"
    headerActionIcon: "open_in_full"
    headerActionTooltip: Translation.tr("Open full task list")
    signal requestExpand()
    onHeaderAction: requestExpand()
    Layout.fillHeight: true

    TodoWidget {
        showExpandButton: false
        Layout.fillWidth: true
        Layout.fillHeight: true
        compactActions: true
        Layout.minimumHeight: 256
    }
}
