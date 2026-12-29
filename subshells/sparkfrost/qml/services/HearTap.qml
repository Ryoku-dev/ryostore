import QtQuick
import Quickshell.Services.Pipewire
import "../common"

// The live peak of the device that plays, for the hearing dose
// (Hearing.qml loads it on demand, so where PwNodePeakMonitor does not
// exist only the dose is missing). `peak` is Quickshell's visual (cubic)
// value: the sample peak is its cube.
Item {
    id: root

    property var node: null
    property bool listening: false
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
        enabled: root.listening && root.bound !== null
    }
}
