import inir
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.services
import QtQuick
import Quickshell

AndroidQuickToggleButton {
    id: root

    name: Translation.tr("Screen snip")
    statusText: ""
    toggled: false
    buttonIcon: "screenshot_region"

    mainAction: () => {
        GlobalStates.sidebarRightOpen = false;
        delayedActionTimer.start()
    }
    Timer {
        id: delayedActionTimer
        interval: 300
        repeat: false
        onTriggered: {
            ShellExec.ipc("region", "screenshot")
        }
    }

    StyledToolTip {
        text: Translation.tr("Screen snip")
    }
}
