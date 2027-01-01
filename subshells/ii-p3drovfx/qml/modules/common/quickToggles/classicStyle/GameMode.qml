import "../.."
import "../../widgets"
import "../../../../services"

QuickToggleButton {
    id: root
    buttonIcon: "gamepad"
    toggled: RyokuGameMode.active

    onClicked: RyokuGameMode.set(!RyokuGameMode.active)
    StyledToolTip {
        text: Translation.tr("Game mode")
    }
}