import QtQuick
import "../../../modules/lock"

// Caelestia's lock screen (upstream modules/lock) inside Ryoku's lock process,
// once on each locked output. Ryoku keeps the session lock, PAM, fingerprint and
// suspend protection: the surface signs in only through the `lock` object Ryoku
// hands it.
Item {
    id: entry

    property var screen: null
    property var lock: null
    readonly property bool lockReady: !!loader.item && loader.item.lockReady

    anchors.fill: parent

    Loader {
        id: loader

        anchors.fill: parent
        focus: true // A loader is a focus scope: without this the password field never gets the keyboard
        active: !!entry.lock && !!entry.screen

        sourceComponent: LockSurface {
            screen: entry.screen
            lock: entry.lock
        }
    }
}
