import QtQuick
import Quickshell
import "../../../hakuspace/services"
import "../../../hakuspace/components" as Components
import "../../shared" as Shared

// Ryoku launcher controller for HakuSpace's HakuMenu. Ryoku's route calls
// show/hide/toggle; the surfaces are upstream's, hosted per screen below.
Item {
    id: root
    readonly property bool shown: UiState.activePanel === "hakumenu"
    function show(mon) { UiState.openHakuMenu(root.screenName(mon), "drun", "default", null) }
    function hide() { UiState.closeHakuMenu() }
    function toggle(mon) { if (root.shown) root.hide(); else root.show(mon) }
    function stateDump() { return JSON.stringify({shown: root.shown}) }
    function screenName(mon) { return mon || (Quickshell.screens.length ? Quickshell.screens[0].name : "") }
    Variants {
        model: Quickshell.screens
        Item {
            id: host
            required property var modelData
            Components.HakuMenuPanel { modelData: host.modelData }
        }
    }
    Shared.Utilities {}
}
