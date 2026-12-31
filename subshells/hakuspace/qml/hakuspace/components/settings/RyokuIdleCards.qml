import QtQuick
import Quickshell
import "../../services"

// Ryoku file, not upstream code: Keep Awake through Ryoku's own toggle, and the way to the idle,
// lock and sleep times, which Ryoku sets for every subshell (changing them asks for a password).
Column {
    id: root

    function reveal(id) { return null }

    spacing: Theme.sectionGap

    SettingsSectionCard {
        width: parent.width
        title: "Keep Awake"

        SettingsActionButton {
            width: 220
            height: 36
            text: AppState.idleInhibited ? "Stop keeping awake" : "Keep awake"
            activeFocusOnTab: true
            focused: activeFocus
            onClicked: RyokuBridge.toggleQuickAction("idleInhibit")
            Keys.onReturnPressed: clicked()
            Keys.onSpacePressed: clicked()
        }
    }

    SettingsSectionCard {
        width: parent.width
        title: "Idle, lock and sleep"

        Text {
            width: parent.width
            text: "When to dim, lock, turn the screen off and sleep is set in Ryoku."
            color: Theme.fgDescription
            font.family: Theme.fontFamily
            wrapMode: Text.Wrap
        }

        SettingsActionButton {
            width: 220
            height: 36
            text: "Open Power"
            activeFocusOnTab: true
            focused: activeFocus
            onClicked: {
                UiState.closeSettings();
                Quickshell.execDetached(["ryoku-shell", "hub", "open", "power"]);
            }
            Keys.onReturnPressed: clicked()
            Keys.onSpacePressed: clicked()
        }
    }
}
