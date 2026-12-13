import QtQuick
import Quickshell
import "../../../hakuspace/services"
import "../../../hakuspace/components" as Components
import "../../../hakuspace/components/base" as Base

// Ryoku overview controller for HakuSpace's window navigator. Ryoku's route calls
// show/hide/toggle; the surfaces are upstream's, hosted per screen below.
Item {
    id: root
    readonly property bool shown: WindowNavigator.active && WindowNavigator.mode === "overview"
    function show(mon) { WindowNavigator.open("overview", 0) }
    function hide() { WindowNavigator.cancel() }
    function toggle(mon) { if (root.shown) root.hide(); else root.show(mon) }
    function stateDump() { return JSON.stringify({shown: root.shown}) }
    Variants {
        model: Quickshell.screens
        Item {
            id: host
            required property var modelData
            Base.LifecycleLoader {
                requested: WindowNavigator.active && WindowNavigator.screenName === host.modelData.name
                Components.WindowNavigatorOverlay { modelData: host.modelData }
            }
        }
    }
}
