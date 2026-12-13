import QtQuick
import "../../../modules/lockscreen"

// 0xta's lock screen (upstream LockScreen), drawn by Ryoku's lock process
// inside each locked output with `screen` and `lock`. PAM, the session lock,
// unlocking and suspend protection stay Ryoku's: the password pill signs in
// only through lock.authenticate().
FocusScope {
    id: root

    property var screen: null
    property var lock: null

    focus: true

    LockScreen {
        anchors.fill: parent
        focus: true
        screen: root.screen
        lock: root.lock
    }
}
