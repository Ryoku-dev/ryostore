pragma Singleton

import QtQuick
import Quickshell

// Upstream scanned the process table for package managers and downloads. Items
// do not probe the system and Ryoku publishes no such feed, so the session
// screen shows no warnings.
Singleton {
    id: root

    property bool packageManagerRunning: false
    property bool downloadRunning: false

    function refresh() {
    }
}
