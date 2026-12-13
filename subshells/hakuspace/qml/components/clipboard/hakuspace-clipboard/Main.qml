import QtQuick
import Quickshell
import "../../../hakuspace/services"
import "../../shared" as Shared

// Ryoku clipboard controller for HakuSpace's clipboard layer. Ryoku's route calls
// show/hide/toggle; the action layer that draws it is hosted by Shared.Utilities.
Item {
    id: root
    readonly property bool shown: UiState.activePanel === "actionMenu" && UiState.actionMenuFlow === "clipboard"
    function show(mon) { UiState.openActionMenu(root.screenName(mon), "clipboard") }
    function hide() { UiState.closeActionMenu() }
    function toggle(mon) { if (root.shown) root.hide(); else root.show(mon) }
    function stateDump() { return JSON.stringify({shown: root.shown}) }
    function screenName(mon) { return mon || (Quickshell.screens.length ? Quickshell.screens[0].name : "") }
    Shared.Utilities {}
}
