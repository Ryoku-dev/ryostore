pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../config"

// Ryoku: upstream ran three PAM conversations here (password, fprintd, howdy)
// on its own session lock. In Ryoku's lock process PAM, fingerprint and face
// sign-in stay Ryoku's: this keeps upstream's Pam API for the lock's controls
// and answers it from the `lock` object Ryoku hands the entry
// (authenticate(password), state, message, fingerprintAvailable,
// cancelFingerprint()). Ryoku's fingerprint reader draws its own prompt above
// every lock screen, so `fprint` reports availability and never runs itself;
// face sign-in has no Ryoku counterpart and reports unavailable.
QtObject {
    id: root

    enum PamState {
        None,
        Error,
        MaxTries,
        Failed
    }

    required property var lock

    readonly property PamContextState passwd: PamContextState {
        active: root.lock?.state === "busy"
        message: root.lock?.message ?? ""

        function start(): void {
            if (!root.lock || root.lock.state === "busy" || !root.buffer)
                return;
            root.lock.authenticate(root.buffer);
            root.buffer = "";
        }

        function abort(): void {
        }
    }

    readonly property PamContextState fprint: PamContextState {
        available: root.lock?.fingerprintAvailable ?? false
        // Ryoku's reader listens whenever it is available
        active: available && enabled
        enabled: GlobalConfig.lock.enableFprint
        maxTries: GlobalConfig.lock.maxFprintTries

        function abort(): void {
            root.lock?.cancelFingerprint?.();
        }
    }

    readonly property PamContextState face: PamContextState {
        enabled: GlobalConfig.lock.enableFaceAuth
        maxTries: GlobalConfig.lock.maxFaceAuthTries
    }
    readonly property string faceAuthProvider: GlobalConfig.lock.faceAuthProvider === FaceAuthProvider.Visage ? "visage" : "howdy"

    property string lockMessage
    readonly property string passwordErrorMessage: passwd.errorMessage
    property int state
    property string buffer

    signal flashMsg
    signal unlock

    function handleKey(event: KeyEvent): void {
        if (passwd.active || state === Pam.MaxTries)
            return;

        if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return) {
            passwd.start();
        } else if ((event.key === Qt.Key_Backspace || event.key === Qt.Key_U) && (event.modifiers & Qt.ControlModifier)) {
            buffer = "";
        } else if (event.key === Qt.Key_Backspace) {
            buffer = buffer.slice(0, -1);
        } else if (/^[^\x00-\x1F\x7F-\x9F]+$/.test(event.text)) {
            // Allow anything except control characters
            buffer += event.text;
        }
    }

    function restartFprint(): void {
    }

    function clearTransientState(): void {
        if (state !== Pam.MaxTries)
            state = Pam.None;
    }

    readonly property Connections lockState: Connections {
        function onStateChanged(): void {
            const s = root.lock.state;
            if (s === "ok") {
                root.unlock();
            } else if (s === "failed") {
                root.clearTransientState();
                root.state = Pam.Failed;
                root.flashMsg();
                pwdStateReset.restart();
            }
        }

        function onMessageChanged(): void {
            const message = root.lock.message ?? "";
            if (message.startsWith("The account is locked"))
                root.lockMessage = message;
            else if (root.lockMessage && message.endsWith(" left to unlock)"))
                root.lockMessage += "\n" + message;
        }

        target: root.lock
    }

    readonly property Timer pwdStateReset: Timer {
        interval: 4000
        onTriggered: {
            if (root.state !== Pam.MaxTries)
                root.state = Pam.None;
        }
    }

    component PamContextState: QtObject {
        property bool enabled: true
        property int maxTries: 3
        property bool available
        property int tries
        property int errorTries
        property int state
        property bool active
        property string message
        property string errorMessage
        readonly property bool canAttempt: available && enabled && tries < maxTries

        function start(): void {
        }

        function abort(): void {
        }

        function reset(): void {
            tries = 0;
            errorTries = 0;
            state = Pam.None;
        }
    }
}
