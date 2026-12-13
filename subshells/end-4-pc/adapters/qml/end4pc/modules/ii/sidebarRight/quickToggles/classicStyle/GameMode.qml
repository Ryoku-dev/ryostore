import "../../../../common"
import "../../../../common/widgets"
import "../../../../../services"
import Quickshell
import shell.services as Ryoku

// Game mode is Ryoku's (Flags.gameMode), so the toggle drives it instead of
// rewriting compositor options.
QuickToggleButton {
    id: root
    buttonIcon: "gamepad"
    toggled: Ryoku.Toggles.gameMode

    onClicked: Ryoku.Toggles.toggleGame()

    StyledToolTip {
        text: Translation.tr("Game mode")
    }
}
