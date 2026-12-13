import QtQuick
import "../../../hakuspace/services" as Services
import "../../../hakuspace/components/lock" as Lock

// Ryoku lockscreen entry: upstream's LockSurface (liquid orbit, ink droplets,
// auth capsule) inside each WlSessionLockSurface of Ryoku's lock process. It
// reads only the `lock` object; PAM, the session lock and unlocking stay Ryoku's.
//
// Inside the lock process the surface reaches only these item singletons
// (each created on first use): LockState (Quickshell only), Theme
// (Ryoku.Ui.Singletons' palette), ShellSettingsStore and Env (the item's
// settings file, read only here: LockState.locked stops its one-time settings
// move), RyokuSession (Ryoku.Ui only, never called from the lock) and the
// config tokens. None imports shell.services, so no Ryoku service is loaded,
// and nothing here suspends, changes the wallpaper or touches PAM.
FocusScope {
    id: root
    property var screen: null
    property var lock: null
    // The auth capsule reads keys itself (a key buffer, no TextInput). It takes
    // them once the capture animation has emitted inputReady, the same terms
    // LockSurface gives LockAuthPill.interactive; this tells Ryoku's lock so.
    readonly property bool lockReady: surface.interactive && surface.animationsEnabled
        && surface.inputReady && surface.previewPhase === ""
    focus: true
    onLockChanged: Services.LockState.api = root.lock
    Component.onCompleted: Services.LockState.api = root.lock
    Component.onDestruction: if (Services.LockState.api === root.lock) Services.LockState.api = null
    Lock.LockSurface {
        id: surface
        anchors.fill: parent
        interactive: true
        animationsEnabled: root.width > 1 && root.height > 1
    }
}
