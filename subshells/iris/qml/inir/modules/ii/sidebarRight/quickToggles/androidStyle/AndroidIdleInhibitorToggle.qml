import inir.services
import inir.modules.common
import inir.modules.common.widgets
import QtQuick

AndroidQuickToggleButton {
    name: Translation.tr("Keep awake")
    toggled: Idle.inhibit
    buttonIcon: "coffee"
    mainAction: () => Idle.toggleInhibit()
    StyledToolTip { text: Translation.tr("Keep system awake") }
}
