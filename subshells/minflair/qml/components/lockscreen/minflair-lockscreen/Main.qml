// Minflair Lock: the item's lockscreen contribution. Ryoku's lock process loads
// it once inside each WlSessionLockSurface with `screen` and `lock`; PAM, the
// session lock and unlocking stay Ryoku's. It is upstream's LockContent, with
// `controller` standing in for upstream's auth.py IPC controller and signing
// in only through lock.authenticate().
import QtQuick
import Quickshell.Io
import "../../../Core"
import "../../../Modules/LockScreen/Components"

FocusScope {
    id: root

    property var screen: null
    property var lock: null
    property bool capsLock: false
    readonly property string lockState: root.lock ? root.lock.state : "idle"

    focus: true
    onLockStateChanged: {
        if (root.lockState === "failed")
            controller.authFailed = true;
        else if (root.lockState === "busy" || root.lockState === "ok")
            controller.authFailed = false;
    }
    Keys.onReleased: (event) => {
        if (event.key === Qt.Key_CapsLock)
            capsDelay.restart();
    }

    QtObject {
        id: controller

        property bool authFailed: false
        readonly property bool unlocking: root.lockState === "ok"
        readonly property bool authenticating: root.lockState === "busy" || unlocking
        readonly property bool capsLockActive: root.capsLock
        readonly property bool sessionSecure: true

        function submitPassword(password) {
            if (root.lock)
                root.lock.authenticate(password);
        }
    }

    LockContent {
        anchors.fill: parent
        controller: controller
        exitProgress: controller.unlocking ? 1 : 0

        Behavior on exitProgress {
            NumberAnimation {
                duration: Constants.animSlow
                easing.type: Easing.InOutCubic
            }
        }
    }

    // The keyboard LED, read when the lock appears and after each Caps Lock.
    Process {
        id: capsRead

        running: true
        command: ["sh", "-c", "cat /sys/class/leds/*capslock/brightness 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: root.capsLock = /[1-9]/.test(text)
        }
    }

    Timer {
        id: capsDelay

        interval: 100
        onTriggered: capsRead.running = true
    }
}
