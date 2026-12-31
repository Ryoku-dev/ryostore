import QtQuick
import Quickshell
import "../../../plugins/lock"

// Omarchy's lock look inside Ryoku's lock: PAM, fingerprint and unlocking stay Ryoku's.
Item {
    id: entry

    property var screen
    property var lock

    property string password: ""
    property bool dismissed: false
    property int attempts: 0
    readonly property string config: Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"
    readonly property string shellRoot: (Quickshell.env("RYOKU_SHELL_DIR") || entry.config) + "/quickshell"

    anchors.fill: parent

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // The same feed Ryoku's own lock reads the wallpaper from.
    Loader {
        id: wallpaper
        Component.onCompleted: setSource("file://" + entry.shellRoot + "/shell/modules/wallpaper/Wallpaper.qml",
                                         { screen: entry.screen })
    }

    Connections {
        target: entry.lock
        function onStateChanged() {
            if (entry.lock.state === "busy") entry.dismissed = false
            else if (entry.lock.state === "failed") entry.attempts++
        }
    }

    LockView {
        anchors.fill: parent
        now: clock.date
        backgroundPath: wallpaper.item ? wallpaper.item.wallpaperPath : ""
        fingerprintConfigured: !!entry.lock && entry.lock.fingerprintAvailable
        fingerprintReady: !!entry.lock && entry.lock.fingerprintAvailable
        authenticatingPassword: !!entry.lock && entry.lock.state === "busy"
        failureMessage: entry.lock && entry.lock.state === "failed" && !entry.dismissed ? entry.lock.message : ""
        failedAttempts: entry.attempts
        inputEnabled: !!entry.lock && entry.lock.state !== "busy" && entry.lock.state !== "ok"
        passwordText: entry.password
        onPasswordTextEdited: password => entry.password = password
        onSubmitPassword: password => { entry.password = ""; entry.lock.authenticate(password) }
        onClearFailureRequested: entry.dismissed = true
    }
}
