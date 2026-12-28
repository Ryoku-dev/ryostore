import inir.modules.common
import inir.modules.common.widgets
import inir.services
import QtQuick
import Quickshell

AndroidQuickToggleButton {
    id: root

    name: Translation.tr("Dark Mode")
    statusText: Appearance.m3colors.darkmode ? Translation.tr("Dark") : Translation.tr("Light")

    toggled: Appearance.m3colors.darkmode
    buttonIcon: "contrast"
    
    mainAction: () => {
        MaterialThemeLoader.setDarkMode(!Appearance.m3colors.darkmode)
    }

    StyledToolTip {
        text: Translation.tr("Dark Mode")
    }
}
