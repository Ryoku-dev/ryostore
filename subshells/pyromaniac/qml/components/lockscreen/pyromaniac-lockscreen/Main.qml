/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../modules/lockscreen"

// Ryoku modular lockscreen contribution (`pyromaniac-lockscreen`).
// Loaded by qylock `lock_shell.qml` inside WlSessionLock.
Item {
    id: root

    required property var screen
    required property var lock
    readonly property bool lockReady: true

    anchors.fill: parent

    PyroLockscreen {
        anchors.fill: parent
        screen: root.screen
        lock: root.lock
    }
}
