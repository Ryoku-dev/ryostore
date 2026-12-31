import QtQuick
import Quickshell
import "../../../modules/common"
import "../../../modules/common/panels/lock"
import "../../../services"
import "../../../ryoku"

// Waffle's lock screen (Windows-style: the clock over the wallpaper, a key or click
// slides it up to the blurred sign-in view) inside Ryoku's lock process. PAM, the
// session lock and suspend protection stay Ryoku's: upstream's LockContext is
// replaced by this context, which signs in only through the `lock` object Ryoku
// hands every lock screen, as the ii lock part does.
Item {
    id: root

    property var screen: null
    property var lock: null

    QtObject {
        id: lockContext

        signal shouldReFocus()
        signal unlocked(var targetAction)
        signal failed()
        signal fingerprintFailed()

        property string currentText: ""
        readonly property bool unlockInProgress: root.lock !== null
            && (root.lock.state === "busy" || root.lock.state === "ok")
        property bool showFailure: false
        readonly property bool fingerprintsConfigured: root.lock?.fingerprintAvailable ?? false
        readonly property bool fingerprintIndicatorVisible: lockContext.fingerprintsConfigured
            && (Config.options?.lock?.security?.fingerprint?.showIndicator ?? true)
        readonly property bool fingerprintUnavailable: !lockContext.fingerprintsConfigured
        readonly property int fingerprintMaxTries: 3
        property int fingerprintTriesLeft: lockContext.fingerprintMaxTries
        property var targetAction: LockContext.ActionEnum.Unlock

        function resetTargetAction() {
            lockContext.targetAction = LockContext.ActionEnum.Unlock;
        }
        function clearText() {
            lockContext.currentText = "";
        }
        function resetClearTimer() {
        }
        function reset() {
            lockContext.resetTargetAction();
            lockContext.clearText();
            lockContext.showFailure = false;
        }
        function tryUnlock(alsoInhibitIdle = false) {
            if (root.lock)
                root.lock.authenticate(lockContext.currentText);
        }
    }

    Connections {
        target: root.lock
        function onStateChanged() {
            if (root.lock.state === "failed") {
                lockContext.showFailure = true;
                lockContext.clearText();
                lockContext.failed();
                lockContext.shouldReFocus();
            } else if (root.lock.state === "ok") {
                lockContext.showFailure = false;
                const action = lockContext.targetAction;
                lockContext.unlocked(action);
                // A power button picked on the lock screen runs once the user is signed in.
                if (action === LockContext.ActionEnum.Poweroff)
                    RyokuHost.session.run("shutdown");
                else if (action === LockContext.ActionEnum.Reboot)
                    RyokuHost.session.run("reboot");
            }
        }
    }

    Component.onCompleted: MaterialThemeLoader.reapplyTheme()

    RyokuWallpaperStill {
        id: ryokuStill
        screen: root.screen
    }

    WaffleLockSurface {
        anchors.fill: parent
        focus: true
        context: lockContext
        ryokuWallpaper: ryokuStill.url
    }
}
