import QtQuick
import inir.modules.common
import inir.modules.common.widgets
import inir.services

QuickToggleButton {
    id: root

    toggled: Vpn.connected
    buttonIcon: Vpn.connected ? "vpn_lock" : "vpn_key_off"
    // A press opens the list, where one is chosen, watched or added; a right click is the switch of the last one.
    signal opened()
    onClicked: root.opened()
    altAction: () => Vpn.toggle()
    Component.onCompleted: Vpn.refresh()

    StyledToolTip { text: Translation.tr("VPN") + " · " + Vpn.summary }
}
