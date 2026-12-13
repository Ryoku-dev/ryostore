import "../.."
import "../../widgets"
import "../../../services"
import QtQuick
import shell.services as RyokuServices

// Ryoku's Game Mode, the flag the Hub and every quick-settings panel share.
QuickToggleButton {
    id: root
    buttonIcon: "gamepad"
    toggled: RyokuServices.Toggles.gameMode

    onClicked: RyokuServices.Toggles.toggleGame()

    StyledToolTip {
        text: Translation.tr("Game mode")
    }
}
