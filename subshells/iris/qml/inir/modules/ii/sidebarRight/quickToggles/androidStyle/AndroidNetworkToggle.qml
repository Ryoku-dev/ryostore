import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import QtQuick

AndroidQuickToggleButton {
    id: root
    
    name: Translation.tr("Internet")
    statusText: Network.networkName

    toggled: Network.wifiStatus !== "disabled"
    buttonIcon: Network.materialSymbol
    mainAction: () => Network.toggleWifi()
    altAction: () => root.openMenu()
    StyledToolTip {
        text: Translation.tr("%1 | Right-click to configure").arg(Network.connectionTooltip())
    }
}

