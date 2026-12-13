pragma Singleton
import QtQuick
import Quickshell
import "."

// Ryoku adapter for upstream services/LockState.qml. Upstream owns the Wayland
// session lock and a PAM conversation. In Ryoku both stay in Ryoku's lock
// process: the hakuspace-lock contribution is loaded there, hands this store
// the `lock` object it receives (`api`), and this store only translates its
// state (idle, busy, failed, ok) into upstream's auth states for the drawing.
// The password goes straight to `lock.authenticate()`; nothing here keeps it.
// Only Quickshell is imported, so it loads inside the lock process.
QtObject {
    id: root

    // Ryoku's lock object: authenticate(password), state, message, user,
    // fingerprintAvailable, cancelFingerprint(). Null outside the lock process.
    property var api: null
    readonly property bool locked: api !== null
    // Ryoku's lock process only shows its surfaces once the session lock is secure.
    readonly property bool secure: api !== null
    property int lockSessionId: 0
    property double lockedSinceMs: 0
    property double successSinceMs: 0
    property bool typing: false
    readonly property string apiState: api ? String(api.state || "idle") : "idle"
    // Upstream's states: Idle | WaitingInput | Authenticating | Failed | Error | Success
    readonly property string authState: !api ? "Idle"
        : apiState === "busy" ? "Authenticating"
        : apiState === "ok" ? "Success"
        : apiState === "failed" ? (typing ? "WaitingInput" : "Failed")
        : "WaitingInput"
    readonly property string statusMessage: authState === "Authenticating" ? "AUTHENTICATING"
        : authState === "Failed" ? (api && api.message ? String(api.message).toUpperCase() : "TRY AGAIN")
        : ""
    property int failureCount: 0
    property int clearGeneration: 0
    readonly property bool reducedMotion: Quickshell.env("HAKUSPACE_REDUCED_MOTION") === "1"

    signal clearInputRequested()
    signal refocusInputRequested()

    onApiChanged: {
        if (!api) return
        lockSessionId += 1
        lockedSinceMs = Date.now()
        successSinceMs = 0
        typing = false
        clearGeneration += 1
        clearInputRequested()
        refocusInputRequested()
    }
    onApiStateChanged: {
        if (apiState === "ok") successSinceMs = Date.now()
        if (apiState === "failed") {
            failureCount += 1
            typing = false
            clearGeneration += 1
            clearInputRequested()
            refocusInputRequested()
        }
    }

    function status() {
        return JSON.stringify({ locked: locked, secure: secure, authState: authState,
            statusMessage: statusMessage, lockSessionId: lockSessionId })
    }

    // Locking is Ryoku's verb, on every compositor and init system.
    function requestLock() {
        RyokuSession.power("lock")
        return "ok"
    }

    function noteUserInput() {
        if (authState === "Failed") typing = true
    }

    function submit(password) {
        if (!api || authState === "Authenticating" || authState === "Success") return false
        var secret = String(password !== undefined && password !== null ? password : "")
        if (secret.length === 0) return false
        typing = false
        api.authenticate(secret)
        return true
    }
}
