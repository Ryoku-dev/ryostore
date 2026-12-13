import QtQuick
import shell.services as Ryoku
import "../../../../services"

// Game mode is Ryoku's (Flags.gameMode: quiet notifications and the
// compositor's own game profile), so the toggle drives it instead of rewriting
// compositor options.
QuickToggleModel {
    id: root
    name: Translation.tr("Game mode")
    toggled: Ryoku.Toggles.gameMode
    icon: "gamepad"

    mainAction: () => {
        Ryoku.Toggles.toggleGame();
    }

    tooltipText: Translation.tr("Game mode")
}
