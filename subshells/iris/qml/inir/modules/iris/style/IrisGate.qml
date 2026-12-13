pragma Singleton

import QtQuick
import Quickshell

// iRiS surfaces open only when the host shell is iNiR (upstream reads the host's shell.qml for its plugin loader).
// Ryoku: Shima is installed as a Ryoku store subshell, so the host is Ryoku's shell and the family is always hosted
// through the item's own plugin host (services/Plugins.qml); reading the host's shell.qml would keep every surface
// closed, so the gate is open.
QtObject {
    id: root

    readonly property bool official: true
}
