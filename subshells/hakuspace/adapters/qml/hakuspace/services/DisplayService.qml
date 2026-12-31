pragma Singleton
import QtQuick
import "."

// Ryoku adapter for upstream services/DisplayService.qml. Outputs, scaling and
// screen sharing are Ryoku's (Settings > Displays), so only the night light the
// bar's button asks for is answered, by Ryoku's own.
QtObject {
    readonly property bool nightLightEnabled: RyokuBridge.nightLight
    readonly property bool nightLightBusy: false
    readonly property string nightLightError: ""
    function toggleNightLight() { RyokuBridge.toggleNightLight() }
    function setNightLight(enabled) { if (enabled !== nightLightEnabled) toggleNightLight() }
    function refreshNightLight() {}
    // nothing of the displays is edited here
    readonly property bool anyBusy: false
    readonly property bool dirty: false
    readonly property string anyError: ""
    readonly property string draftProblem: ""
    function applyPendingDrafts() {}
    function discardDrafts() {}
}
