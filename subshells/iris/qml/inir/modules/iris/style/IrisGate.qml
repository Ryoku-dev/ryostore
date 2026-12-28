pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import inir.host

// iRiS surfaces open only when the host shell is iNiR: its own shell.qml loads
// families as plugins (Plugins.part). A host that embeds the module under a
// different shell.qml keeps them closed.
QtObject {
    id: root

    readonly property bool official: hostFile.text().includes("Plugins.part(family.modelData")

    property FileView hostFile: FileView {
        path: Host.shellPath("shell.qml")
        blockLoading: true
        printErrors: false
    }

    Component.onCompleted: {
        if (!root.official)
            console.warn("[IrisGate] Shima only runs inside Shima; this host is not Shima, so its surfaces stay closed.")
    }
}
