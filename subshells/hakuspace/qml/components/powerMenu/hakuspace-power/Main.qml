import QtQuick
import Quickshell
import "../../../hakuspace/services"
import "../../shared" as Shared

// Ryoku powerMenu controller for HakuSpace's power layer. Ryoku's route calls
// show/hide/toggle; the action layer that draws it is hosted by Shared.Utilities.
Item {
    id: root
    readonly property bool shown: UiState.activePanel === "actionMenu" && UiState.actionMenuFlow === "power"
    function show(mon) { UiState.openActionMenu(root.screenName(mon), "power") }
    function hide() { UiState.closeActionMenu() }
    function toggle(mon) { if (root.shown) root.hide(); else root.show(mon) }
    function stateDump() { return JSON.stringify({shown: root.shown}) }
    function screenName(mon) { return mon || (Quickshell.screens.length ? Quickshell.screens[0].name : "") }
    Shared.Utilities {}
}
