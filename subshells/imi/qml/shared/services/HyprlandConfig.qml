pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

// HyprlandConfig is not in this port; members read as empty.
Singleton {
    // No live writer for raw Hyprland options exists in Ryoku; actions that
    // need one check this and are not offered.
    readonly property bool available: false
    property string qml: ""
    function reset() {
    }
    function resetMany() {
    }
    function set() {
    }
    function setMany() {
    }
}
