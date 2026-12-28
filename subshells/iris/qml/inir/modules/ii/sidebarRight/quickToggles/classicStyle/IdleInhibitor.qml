import inir.modules.common.widgets
import inir.services

QuickToggleButton {
    toggled: Idle.inhibit
    buttonIcon: "coffee"
    onClicked: Idle.toggleInhibit()
    StyledToolTip { text: Translation.tr("Keep system awake") }
}
