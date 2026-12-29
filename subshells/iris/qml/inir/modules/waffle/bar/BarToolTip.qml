import QtQuick
import inir
import inir.modules.waffle.looks
import inir.modules.waffle.state

LToolTip {
    property bool when: true
    readonly property bool paneOpen: GlobalStates.searchOpen || WaffleState.actionCenterOpen
        || WaffleState.notificationCenterOpen || WaffleState.widgetsOpen || WaffleState.altSwitcherOpen
        || WaffleState.clipboardOpen || WaffleState.taskViewOpen

    extraVisibleCondition: when && !paneOpen
}
