import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../services"

// Ryoku adapter: the password side of upstream's lockscreen, inside Ryoku's lock
// process. Ryoku owns the session lock, PAM and the fingerprint reader; this keeps
// upstream's members (what's typed, the failure line, the fingerprint hint, the
// Calendar lockscreen's power keys) and signs in only through the `lock` object
// Ryoku's lock entry passes in: lock.authenticate(password), lock.state
// (idle | busy | failed | ok), lock.message, lock.fingerprintAvailable and
// lock.cancelFingerprint(). Sleep, restart and shut down go through
// Ryoku.SessionActions. Shared by every monitor's LockSurface (the keyboard only
// reaches one of them, but the dots show on all).
Scope {
    id: root

    // Ryoku's lock object (see the header); null outside a lock.
    property var lock: null
    readonly property string lockState: root.lock ? String(root.lock.state) : "idle"

    property string currentText: ""
    readonly property bool unlockInProgress: root.lockState === "busy"

    // "" = nothing to say, otherwise the message under the field.
    property string failureText: ""
    // Bumped on every failed attempt, so the surface can shake even when
    // two failures in a row leave failureText unchanged.
    property int failureCount: 0

    // The fingerprint hint: on while the reader is Ryoku's to use and the
    // Settings switch (`lock.fingerprint`) asks for it.
    property bool fprintActive: false
    readonly property bool fprintListening: root.fprintActive && root.lock !== null && root.lock.fingerprintAvailable === true
    property bool fprintExhausted: false
    property string fprintMessage: ""
    property bool fprintMessageIsError: false

    signal unlocked()
    // Asks the surface(s) to grab keyboard focus again.
    signal focusRequested()
    // Notifies every lock surface after a resume.
    signal resumed()

    // Ctrl+A: the whole password is "selected" (the dots light up). The next
    // key typed replaces it, Backspace / Delete wipes it. Any change to the
    // text, or an empty field, drops the selection.
    property bool allSelected: false
    function selectAll() {
        if (unlockInProgress || currentText.length === 0)
            return
        allSelected = true
    }

    // ===== keys that act on the whole session (the Calendar lockscreen) =====
    // True while Ctrl is held: the Calendar lockscreen's Enter key is then the
    // coffee key (sleep).
    property bool ctrlHeld: false

    // Restart and Shut down ask twice: the first press arms one of them ("reboot" or
    // "poweroff") for a few seconds, the second one, on the same key, does it. "" =
    // nothing armed. While one is armed the key looks for an install or a download
    // that would be cut off (PowerBusyService), and says so.
    property string armed: ""

    function powerPress(kind) {
        if (root.lock === null || (kind !== "reboot" && kind !== "poweroff"))
            return
        if (root.armed !== kind) {
            root.armed = kind
            armTimer.restart()
            return
        }
        armTimer.stop()
        root.armed = ""
        Ryoku.SessionActions.run(kind === "reboot" ? "reboot" : "shutdown")
    }

    // Suspend to RAM. The session is already locked, so it wakes up on this screen.
    function sleep() {
        if (root.lock === null)
            return
        root.armed = ""
        root.clearText()
        Ryoku.SessionActions.run("suspend")
    }

    Timer {
        id: armTimer
        interval: 4000
        onTriggered: root.armed = ""
    }

    Binding {
        target: PowerBusyService
        property: "watching"
        value: true
        when: root.armed !== ""
    }

    function typeText(t) {
        if (unlockInProgress)
            return
        if (allSelected)
            currentText = t
        else
            currentText += t
    }

    function backspace() {
        if (unlockInProgress)
            return
        if (allSelected)
            currentText = ""
        else
            currentText = currentText.slice(0, -1)
    }

    function clearText() {
        currentText = ""
    }

    // A fresh lock: no half-typed password or old failure message.
    function reset() {
        root.fprintExhausted = false
        currentText = ""
        failureText = ""
        ctrlHeld = false
        armed = ""
        startFp()
    }

    function startFp() {
        if (!SettingsService.flag("lock.fingerprint"))
            return
        if (root.lock === null || root.unlockInProgress || root.fprintActive || root.fprintExhausted)
            return
        root.fprintActive = true
        root.fprintMessage = "Or touch the fingerprint reader"
        root.fprintMessageIsError = false
    }

    function clearFpMessage() {
        root.fprintMessage = ""
        root.fprintMessageIsError = false
    }

    function stopFp() {
        fprintResumeTimer.stop()
        if (root.fprintActive && root.lock !== null)
            root.lock.cancelFingerprint()
        root.fprintActive = false
        clearFpMessage()
    }

    // After a resume the surfaces are told, and the hint comes back once Ryoku's
    // reader has settled.
    function resumeFromSleep() {
        root.resumed()
        fprintResumeTimer.restart()
    }

    Timer {
        id: fprintResumeTimer
        interval: 600
        onTriggered: root.startFp()
    }

    function tryUnlock() {
        if (root.lock === null || unlockInProgress || currentText.length === 0)
            return
        root.fprintExhausted = false
        failureText = ""
        root.lock.authenticate(currentText)
    }

    // Ryoku's answer: "ok" unlocks, "failed" says why (lock.message) and clears the field.
    onLockStateChanged: {
        if (root.lockState === "ok") {
            root.currentText = ""
            root.failureText = ""
            root.unlocked()
        } else if (root.lockState === "failed") {
            root.currentText = ""
            root.failureCount++
            root.failureText = root.lock && root.lock.message ? String(root.lock.message) : "Wrong password"
        }
    }

    onCurrentTextChanged: {
        allSelected = false
        if (currentText.length > 0)
            failureText = ""
        idleClear.restart()
    }

    // Walked away mid-password: don't leave it sitting on the screen.
    Timer {
        id: idleClear
        interval: 15000
        onTriggered: {
            if (!root.unlockInProgress)
                root.clearText()
        }
    }

    Component.onCompleted: root.reset()
    onLockChanged: {
        if (root.lock !== null)
            root.startFp()
    }
}
