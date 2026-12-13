import QtQuick
import QtQuick.Window
import Quickshell
import "../"
import "redactor"
import "LockIntro.js" as LockIntro

// Ryoku: upstream's Lock owns the session lock, PAM (a password and a
// fingerprint conversation, a no-fingerprint PAM tree), the `lock` IPC and the
// grim snapshot. In Ryoku those stay with Ryoku's lock process, which loads
// this file once in each locked output (through components/lockscreen/
// python-lock) and hands it `lockApi`: authenticate(password), state (idle,
// busy, failed, ok), message, user, fingerprintAvailable, cancelFingerprint().
// The state machine below keeps upstream's lockUI, attempt limits, lockout and
// intro pick, and drives them from that object; nothing here touches PAM.
// The object reports no fingerprint misreads (Ryoku's lock re-arms and parks
// its reader itself), so fpState never reaches "failed" or "blocked" and the
// fingerprint attempt limit has nothing to count.
FocusScope {
    readonly property bool keyReaderReady: lockSurface.keyReaderReady
    id: root

    // Ryoku: the output this surface covers and Ryoku's lock object.
    property var screen: null
    property var lockApi: null

    // Ryoku: Ryoku's lock has no pre-lock desktop frame, so the snapshot stays
    // empty and the backdrop takes upstream's no-snapshot path (the wallpaper).
    property string freezeTimestamp: ""
    property bool staticLock: false
    property string introAnimation: "wave"
    property bool isUnlocking: false
    property int resumeRevision: 0

    readonly property int passwordLockoutMs: 30000
    readonly property var lockscreenSettings: Config.getSetting("lockscreen", { "fingerprintEnabled": true, "attemptLimitEnabled": false, "passwordMaxAttempts": 5, "fingerprintMaxAttempts": 5 })
    readonly property bool fingerprintEnabled: lockscreenSettings.fingerprintEnabled !== false
    readonly property bool attemptLimitEnabled: lockscreenSettings.attemptLimitEnabled === true
    readonly property int passwordMaxAttempts: Math.max(1, Math.round(Number(lockscreenSettings.passwordMaxAttempts) || 5))
    readonly property int fingerprintMaxAttempts: Math.max(1, Math.round(Number(lockscreenSettings.fingerprintMaxAttempts) || 5))
    // Ryoku: the reader Ryoku's lock is listening on, unless this lock parked it.
    readonly property bool fingerprintAvailable: !!root.lockApi && root.lockApi.fingerprintAvailable === true
        && root.fingerprintEnabled

    readonly property bool isDesktop: SysData.isDesktop
    readonly property int batCap: SysData.batteryCapacity
    readonly property string batPercent: batCap + "%"
    readonly property string batStatus: SysData.batteryStatus === "Fully Charged" ? "Full" : SysData.batteryStatus
    readonly property bool isCharging: SysData.isCharging
    readonly property string batIcon: SysData.batteryIcon

    readonly property color batDynamicColor: {
        if (batCap <= 15 && !isCharging) return ThemeBackend.red;
        if (batCap <= 25 && !isCharging) return ThemeBackend.peach;
        if (isCharging) return ThemeBackend.green;
        return ThemeBackend.text;
    }

    focus: true

    Component.onCompleted: {
        root.introAnimation = LockIntro.pickOnce(Config.peekSetting("lockscreen", {}));
        SystemInfo.fetch();
        root.applyFingerprintSetting();
        root.syncFingerprintSupport();
    }

    onFingerprintEnabledChanged: root.applyFingerprintSetting()

    // Ryoku: upstream switched to a PAM tree without pam_fprintd when the
    // reader is turned off; here the lock object parks the reader instead.
    function applyFingerprintSetting() {
        if (!root.fingerprintEnabled && root.lockApi && root.lockApi.fingerprintAvailable)
            root.lockApi.cancelFingerprint();
    }

    // Ryoku: the layout's no-reader shift follows Ryoku's reader, the way
    // upstream's store followed its fingerprint probe.
    function syncFingerprintSupport() {
        if (root.lockApi && root.lockApi.fingerprintAvailable)
            LockLayoutStore.setFingerprintSupported(true);
    }

    Timer {
        id: fingerprintSupportTimer
        interval: 1500
        repeat: false
        running: true
        onTriggered: {
            if (root.fingerprintEnabled && !(root.lockApi && root.lockApi.fingerprintAvailable))
                LockLayoutStore.setFingerprintSupported(false);
        }
    }

    Timer {
        id: fingerprintUnlockTimer
        interval: 500
        repeat: false
        onTriggered: root.finishUnlock()
    }

    Timer {
        id: passwordLockoutTimer
        interval: root.passwordLockoutMs
        repeat: false
        onTriggered: {
            lockUI.lockedOut = false;
            lockUI.pwFailures = 0;
            lockUI.failed = false;
            lockUI.statusText = I18n.t("lock.status.locked");
        }
    }

    function submitPassword(text) {
        if (text.length === 0 || lockUI.authenticating || lockUI.lockedOut || root.isUnlocking) return;
        if (!root.lockApi) return;
        lockUI.authenticating = true;
        lockUI.statusText = I18n.t("lock.status.authenticating");
        lockUI.failed = false;
        // Ryoku: the password goes to Ryoku's lock, never to a PAM context here.
        root.lockApi.authenticate(text);
    }

    function startPasswordLockout() {
        lockUI.lockedOut = true;
        lockUI.statusText = I18n.t("lock.status.too_many_attempts", "Too many attempts");
        passwordLockoutTimer.restart();
    }

    function handlePasswordFailed() {
        lockUI.authenticating = false;
        lockUI.failed = true;
        lockUI.statusText = I18n.t("lock.status.access_denied");
        lockUI.pwFailures++;
        if (root.attemptLimitEnabled && lockUI.pwFailures >= root.passwordMaxAttempts)
            root.startPasswordLockout();
    }

    // Ryoku: a success Ryoku's lock reports while no typed password was in
    // flight is the reader's; upstream's fingerprint conversation did the same.
    function handleSucceeded() {
        if (root.isUnlocking) return;
        if (!lockUI.authenticating && root.fingerprintAvailable) {
            lockUI.fpState = "success";
            fingerprintUnlockTimer.restart();
            return;
        }
        lockUI.authenticating = false;
        root.finishUnlock();
    }

    function finishUnlock() {
        if (root.isUnlocking) return;
        root.isUnlocking = true;
        fingerprintUnlockTimer.stop();
    }

    // Ryoku: Ryoku's lock ends the session lock and quits on its own once the
    // unlock went through; nothing is left to tear down here.
    function completeUnlock() {
        passwordLockoutTimer.stop();
    }

    // Ryoku: the unlock helper can still give up after a success; bring the
    // prompt back instead of leaving the folded surface.
    function recoverUnlock() {
        fingerprintUnlockTimer.stop();
        root.isUnlocking = false;
        if (lockUI.fpState === "success") lockUI.fpState = "ready";
    }

    Connections {
        target: root.lockApi
        ignoreUnknownSignals: true
        function onStateChanged() {
            let state = root.lockApi.state;
            if (state === "ok") {
                root.handleSucceeded();
            } else if (state === "failed") {
                if (root.isUnlocking || lockUI.fpState === "success") {
                    root.recoverUnlock();
                    lockUI.authenticating = false;
                    lockUI.failed = true;
                    lockUI.statusText = root.lockApi.message !== "" ? root.lockApi.message : I18n.t("lock.status.access_denied");
                } else if (lockUI.authenticating) {
                    root.handlePasswordFailed();
                }
            } else if (state === "idle") {
                if (root.isUnlocking) root.recoverUnlock();
                if (lockUI.authenticating) {
                    lockUI.authenticating = false;
                    if (!lockUI.lockedOut) lockUI.statusText = I18n.t("lock.status.locked");
                }
            }
        }
        function onFingerprintAvailableChanged() {
            root.applyFingerprintSetting();
            root.syncFingerprintSupport();
        }
    }

    QtObject {
        id: lockUI
        property bool failed: false
        property bool authenticating: false
        property string statusText: I18n.t("lock.status.locked")
        property string fpState: "ready"
        property int fpFailures: 0
        property int pwFailures: 0
        property bool lockedOut: false
        property bool inputActive: false
        property string passwordText: ""
        function submitPassword(text) {
            root.submitPassword(text);
        }
        readonly property string fpLabel: {
            switch (fpState) {
            case "failed": return I18n.t("lock.fingerprint.not_recognized");
            case "success": return I18n.t("lock.fingerprint.recognized");
            case "blocked": return I18n.t("lock.fingerprint.blocked", "Fingerprint disabled");
            default: return I18n.t("lock.fingerprint.ready");
            }
        }
    }

    // Ryoku: the session lock is Ryoku's and already holds this surface.
    QtObject {
        id: rootLock
        property bool locked: true
        property bool secure: true
    }

    // Ryoku: upstream ran scripts/system/{suspend,reboot,poweroff}.sh; the item's
    // power seam is `ryoku-host power` (as the system panel's power actions).
    QtObject {
        id: suspendProcess
        property bool running: false
        onRunningChanged: {
            if (!running) return;
            running = false;
            Quickshell.execDetached(["ryoku-host", "power", "suspend"]);
        }
    }

    QtObject {
        id: reloadProcess
        property bool running: false
        onRunningChanged: {
            if (!running) return;
            running = false;
            Quickshell.execDetached(["ryoku-host", "power", "reboot"]);
        }
    }

    QtObject {
        id: poweroffProcess
        property bool running: false
        onRunningChanged: {
            if (!running) return;
            running = false;
            Quickshell.execDetached(["ryoku-host", "power", "poweroff"]);
        }
    }

    LockSurface {
        id: lockSurface
        anchors.fill: parent
        focus: true
        sRoot: root
        sRootLock: rootLock
        sLockUI: lockUI
        sSuspendProcess: suspendProcess
        sReloadProcess: reloadProcess
        sPoweroffProcess: poweroffProcess
    }
}
