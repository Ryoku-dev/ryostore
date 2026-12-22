import QtQuick
import QtQuick.Layouts
import "../../../../../Core"
import "../../../../../Core/Components"
import "../../../../../Core/Services"

QuickSettingsTile {
    id: root

    isActive: DisplayProfileService.gameModeActive
    icon: isActive ? "gamepad-filled" : "gamepad"
    label: "Game Mode"
    subtitle: DisplayProfileService.gameModeSubtitle
    onMenuClicked: clicked()
    onClicked: {
        if (CompositorService.isNiri && DisplayProfileService.niriProfileError) {
            DisplayProfileService.applyNiriProfile();
            return;
        }

        DisplayProfileService.autoActivatedByDaemon = false;
        DisplayProfileService.gameModeActive = !DisplayProfileService.gameModeActive;
    }
}
