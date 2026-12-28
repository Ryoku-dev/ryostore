import inir
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.services
import QtQuick
import Quickshell

AndroidQuickToggleButton {
    id: root

    name: Translation.tr("Color picker")
    statusText: ""
    toggled: false
    buttonIcon: "colorize"

    // The picker waits for the sidebar to leave before it reads the screen.
    mainAction: () => {
        GlobalStates.sidebarRightOpen = false;
        GlobalStates.screenColorPickerOpen = true;
    }

    StyledToolTip {
        text: Translation.tr("Color picker")
    }
}
