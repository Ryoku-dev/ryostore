import QtQuick
import Quickshell.Services.Pipewire
import "../common"

// The live peak of one node, for a meter in the mixer. Views load it on
// demand (Mixer.peakUrl), so where PwNodePeakMonitor does not exist only
// the meters are missing. It captures only while a panel is open.
Item {
    id: root

    property var node: null
    readonly property real peak: monitor.peak

    // The monitor follows `node` a moment later, after the PipeWire event
    // that changed it has returned (see SafeTracker.qml).
    property var bound: null
    onNodeChanged: rebind.restart()
    Component.onCompleted: rebind.restart()
    Timer {
        id: rebind
        interval: 0
        onTriggered: root.bound = root.node
    }

    PwNodePeakMonitor {
        id: monitor
        node: root.bound
        enabled: root.bound !== null && ShellState.panelOpen
    }
}
