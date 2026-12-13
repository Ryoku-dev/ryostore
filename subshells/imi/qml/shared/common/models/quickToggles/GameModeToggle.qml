import QtQuick
import shell.services as RyokuServices
import "../../../services"

// Ryoku's Game Mode: the shared flag the Hub and every quick-settings panel
// flip. Ryoku quiets the shell and the compositor's effects while it is on.
QuickToggleModel {
    id: root
    name: Translation.tr("Game mode")
    toggled: RyokuServices.Toggles.gameMode
    icon: "gamepad"

    mainAction: () => RyokuServices.Toggles.toggleGame()

    tooltipText: Translation.tr("Game mode")
}
