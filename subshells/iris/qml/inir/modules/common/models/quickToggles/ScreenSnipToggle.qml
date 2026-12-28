import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

QuickToggleModel {
    name: Translation.tr("Screen snip")
    hasStatusText: false
    toggled: false
    icon: "screenshot_region"

    // Ryoku: a panel that closes on the tap takes this model with it, so the wait cannot be a Timer here.
    mainAction: () => {
        GlobalStates.sidebarRightOpen = false;
        Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec ryoku-cmd-ryoshot"]);
    }

    tooltipText: Translation.tr("Screen snip")
}
