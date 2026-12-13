import QtQuick
import Quickshell
import Quickshell.Io
import "../../../maclock"

// MacLock's lock screen inside Ryoku's lock process. MacLock's own shell.qml
// held the session lock and ran PAM; Ryoku keeps both, so this entry builds the
// state object LockScreen reads (upstream `lockState`) on top of Ryoku's `lock`.
Item {
    id: entry

    property var screen
    property var lock

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (entry.home + "/.local/state")
    readonly property string soundDir: decodeURIComponent(String(Qt.resolvedUrl("../../../macshell/ryoku/sounds")).replace(/^file:\/\//, ""))

    // MacLock's LockScreen reads the keys itself (its own key buffer into
    // `lockState.pass`, no TextInput). Ready while it is the focus item here,
    // so this surface's keys reach it.
    readonly property bool lockReady: macLock.focus

    anchors.fill: parent

    FontLoader { source: Qt.resolvedUrl("../../../maclock/fonts/OpenRunde-Regular.otf") }
    FontLoader { source: Qt.resolvedUrl("../../../maclock/fonts/OpenRunde-Semibold.otf") }

    QtObject {
        id: lockState

        property var now: new Date()
        property string wallpaper: ""
        property string wallpaperVideo: ""
        property string userName: entry.lock && entry.lock.user ? entry.lock.user : (Quickshell.env("USER") || "")
        property string avatar: ""
        property int wifiLevel: -1
        property bool ethernet: false
        property string pass: ""
        property bool busy: entry.lock ? entry.lock.state === "busy" : false
        property int fails: 0
        property string message: ""
        property bool engaged: false
        property bool unlocking: false
        property string mediaSlot: "top"
        property bool capsLock: false
        property bool use24h: true
        property var clockCfg: ({})
        property bool artBg: true
        property bool sounds: false
        property string npMode: ""

        // MacShell's lock and unlock sounds, shipped with Gokko
        function sound(name) {
            if (sounds)
                Quickshell.execDetached(["pw-play", "--volume=0.7", entry.soundDir + "/" + name + ".wav"]);
        }
        function setMediaSlot(v) {
            if (v !== mediaSlot)
                mediaSlot = v;
        }
        function checkCaps() {
        }
        function poke() {
            engaged = true;
            idleTimer.restart();
        }
        function submit() {
            if (busy || unlocking || pass.length === 0 || !entry.lock)
                return;
            message = "";
            entry.lock.authenticate(pass);
        }
        function fail(msg) {
            pass = "";
            message = msg;
            fails++;
            msgTimer.restart();
        }
        function unlock() {
            unlocking = true;
        }
    }

    Connections {
        target: entry.lock
        ignoreUnknownSignals: true
        function onStateChanged() {
            if (entry.lock.state === "failed")
                lockState.fail(entry.lock.message || qsTr("Incorrect password"));
            else if (entry.lock.state === "ok")
                lockState.unlock();
        }
    }

    Timer { interval: 1000; running: entry.visible; repeat: true; triggeredOnStart: true; onTriggered: lockState.now = new Date() }
    Timer { id: idleTimer; interval: 9000; onTriggered: if (lockState.pass.length === 0 && !lockState.busy) lockState.engaged = false }
    Timer { id: msgTimer; interval: 3500; onTriggered: lockState.message = "" }

    // Ryogami's current wallpaper, and the clock look MacShell's settings chose.
    FileView {
        path: entry.stateHome + "/ryoku-wallpaper"
        printErrors: false
        onLoaded: lockState.wallpaper = text().trim().split("\n")[0].replace(/^file:\/\//, "")
    }
    FileView {
        path: entry.home + "/.face"
        printErrors: false
        onLoaded: lockState.avatar = path
    }
    FileView {
        path: entry.home + "/.config/macbar/settings.json"
        printErrors: false
        onLoaded: {
            try {
                const o = JSON.parse(text());
                lockState.use24h = o.use24h !== false;
                lockState.artBg = o.lockArtBackground !== false;
                // "Play user interface sound effects", and not in Game Mode (upstream MacLock)
                lockState.sounds = o.uiSounds !== false && o.gamingMode !== true;
                lockState.clockCfg = {
                    "f": o.lockClockFont, "w": o.lockClockWeight, "m": o.lockClockMaterial,
                    "d": o.lockClockDate, "i": o.lockClockIntensity, "c": o.lockClockTint
                };
            } catch (e) {
            }
        }
    }
    FileView {
        path: entry.home + "/.config/maclock/settings.json"
        printErrors: false
        onLoaded: {
            try {
                lockState.mediaSlot = JSON.parse(text()).mediaSlot === "bottom" ? "bottom" : "top";
            } catch (e) {
            }
        }
    }

    LockScreen {
        id: macLock
        anchors.fill: parent
        st: lockState
        isPrimary: !entry.screen || Quickshell.screens.length === 0 || entry.screen === Quickshell.screens[0]
        focus: true
    }
}
