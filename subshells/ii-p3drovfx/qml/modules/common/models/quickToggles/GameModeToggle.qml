import QtQuick
import "../../../../services"

QuickToggleModel {
    id: root
    name: Translation.tr("Game mode")
    toggled: RyokuGameMode.active
    icon: "gamepad"

    mainAction: () => RyokuGameMode.set(!RyokuGameMode.active)

    tooltipText: Translation.tr("Game mode")
}
