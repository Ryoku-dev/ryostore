import QtQuick
import QtQuick.Window

// Ryoku: upstream's WlSessionLockSurface. Ryoku's lock process owns the
// session lock surface and loads this inside it, so this is a plain FocusScope
// exposing the same `screen` the lock screen reads; the frame-swapped
// "locked" marker upstream wrote for its own scripts has no reader here.
FocusScope {
    id: lockSurface
    readonly property bool keyReaderReady: lockScreen.focus
    required property var sRoot
    required property var sRootLock
    required property var sLockUI
    required property var sSuspendProcess
    required property var sReloadProcess
    required property var sPoweroffProcess

    readonly property var screen: sRoot.screen
    readonly property var output: null

    LockScreen {
        id: lockScreen
        focus: true
        surface: lockSurface
        root: lockSurface.sRoot
        rootLock: lockSurface.sRootLock
        lockUI: lockSurface.sLockUI
        suspendProcess: lockSurface.sSuspendProcess
        reloadProcess: lockSurface.sReloadProcess
        poweroffProcess: lockSurface.sPoweroffProcess
    }
}
