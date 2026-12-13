// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
// Ryoku adapter: Serpantinum's lock screen (lock/Lock.qml) as Ryoku's
// lockscreen part. Ryoku's lock process loads this once in each locked output
// with `screen` and `lock`; PAM, the session lock, unlocking and suspend
// protection stay Ryoku's, and the password field signs in only through
// lock.authenticate(). The lock screen reads keys itself (a key press opens
// the panel and starts typing), hence `lockReady`.
import QtQuick
import "." as PyLock

FocusScope {
    id: root

    property var screen: null
    property var lock: null
    readonly property bool lockReady: lockView.keyReaderReady

    focus: true

    PyLock.Lock {
        id: lockView
        anchors.fill: parent
        focus: true
        screen: root.screen
        lockApi: root.lock
    }
}
