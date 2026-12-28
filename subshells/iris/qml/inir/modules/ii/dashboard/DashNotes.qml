import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.sidebarRight.notepad

/**
 * Quick notes card. Reuses the sidebar notepad (tabs, autosave to the shared
 * notepad state) so notes stay in sync across surfaces. Fills column height.
 */
DashCard {
    id: root
    title: Translation.tr("Notes")
    icon: "edit_note"
    Layout.fillHeight: true

    NotepadWidget {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 180
    }
}
