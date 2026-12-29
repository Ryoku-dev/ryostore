import QtQuick
import Quickshell.Bluetooth

// The Bluetooth adapter, in a file of its own: a Quickshell packaged
// without Bluetooth has no such module, and a missing import would take
// down whatever file holds it. Loaded by the control center's toggle.
QtObject {
    readonly property var adapter: Bluetooth.defaultAdapter
}
