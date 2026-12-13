import "../../../.."
import "../.."
import QtQuick
import Quickshell

// The state the lock surfaces share. Upstream talks to PAM itself; in Ryoku the
// lock surface runs inside Ryoku's lock process, which owns PAM, fingerprint and
// the session lock, and hands the surface a `lock` object. This context keeps
// upstream's members and drives that object instead.
Scope {
    id: root

    enum ActionEnum { Unlock, Poweroff, Reboot }

    signal shouldReFocus()
    signal unlocked(targetAction: var)
    signal failed()

    // Ryoku's lock object: authenticate(password), state, message, user,
    // fingerprintAvailable, cancelFingerprint().
    property var lockApi: null

    property string currentText: ""
    property bool unlockInProgress: false
    property bool showFailure: false
    readonly property bool fingerprintsConfigured: root.lockApi?.fingerprintAvailable ?? false
    property var targetAction: LockContext.ActionEnum.Unlock
    property bool alsoInhibitIdle: false

    function resetTargetAction() {
        root.targetAction = LockContext.ActionEnum.Unlock;
    }

    function clearText() {
        root.currentText = "";
    }

    function resetClearTimer() {
        passwordClearTimer.restart();
    }

    function reset() {
        root.resetTargetAction();
        root.clearText();
        root.unlockInProgress = false;
    }

    Timer {
        id: passwordClearTimer
        interval: 10000
        onTriggered: {
            root.reset();
        }
    }

    onCurrentTextChanged: {
        if (currentText.length > 0) {
            showFailure = false;
            GlobalStates.screenUnlockFailed = false;
        }
        GlobalStates.screenLockContainsCharacters = currentText.length > 0;
        passwordClearTimer.restart();
    }

    function tryUnlock(alsoInhibitIdle = false) {
        if (!root.lockApi)
            return;
        root.alsoInhibitIdle = alsoInhibitIdle;
        root.unlockInProgress = true;
        root.lockApi.authenticate(root.currentText);
    }

    // Ryoku's lock process runs the fingerprint conversation on its own.
    function tryFingerUnlock() {
    }

    function stopFingerPam() {
        root.lockApi?.cancelFingerprint();
    }

    Connections {
        target: root.lockApi
        function onStateChanged() {
            const state = root.lockApi.state;
            if (state === "ok") {
                root.unlocked(root.targetAction);
            } else if (state === "failed") {
                root.clearText();
                root.unlockInProgress = false;
                GlobalStates.screenUnlockFailed = true;
                root.showFailure = true;
                root.failed();
            } else if (state === "idle") {
                root.unlockInProgress = false;
            }
        }
    }
}
