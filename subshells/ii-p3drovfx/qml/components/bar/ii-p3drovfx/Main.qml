import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "OnDemand.js" as OnDemand

// ii's bar on its own (Appearance > Bar), in the panel family the item's settings
// choose, as upstream's families switch it (Settings > panel family, or the shell
// chooser): ii's horizontal or vertical bar by the bar's placement, Waffle's
// Windows-style taskbar, or the tablet's status bar pinned to the top. Each makes
// its own window on every allowed screen, so Ryoku hosts this entry once
// (frameHost "primary").
Scope {
    id: root

    property var modelData: null

    Component.onCompleted: PanelHost.onDemand = OnDemand.entries
    Component.onDestruction: PanelHost.clearOnDemand()

    PanelClaim {
        name: "standaloneApps"
        path: "ryoku/StandaloneApps.qml"
    }
    PanelClaim {
        name: "phoneAiBridge"
        path: "ryoku/PhoneAiBridge.qml"
    }

    PanelClaim {
        name: "bar"
        path: "modules/ii/bar/Bar.qml"
        active: PanelHost.booted && PanelFamily.isIi && !BarPlacement.vertical
    }
    PanelClaim {
        name: "verticalBar"
        path: "modules/ii/verticalBar/VerticalBar.qml"
        active: PanelHost.booted && PanelFamily.isIi && BarPlacement.vertical
    }
    PanelClaim {
        name: "wBar"
        path: "modules/waffle/bar/WaffleBar.qml"
        active: PanelHost.booted && PanelFamily.isWaffle
    }
    PanelClaim {
        name: "tabletBar"
        path: "components/bar/ii-p3drovfx/TabletBar.qml"
        active: PanelHost.booted && PanelFamily.isTablet
    }
}
