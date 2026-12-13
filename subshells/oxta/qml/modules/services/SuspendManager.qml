pragma Singleton

import QtQuick
import Quickshell

/**
 * Ryoku adapter for Ambxst's SuspendManager. Upstream's daemon called its
 * `suspend` IPC target around logind's PrepareForSleep so services could pause
 * pollers. Ryoku's daemon owns suspend and quiesces the shell itself, so no
 * sleep events reach an item: the shell is never mid-suspend while it runs,
 * the signals stay for the services that connect to them, and no IPC target
 * is registered.
 */
Singleton {
    id: root

    readonly property bool isSuspending: false
    readonly property bool wakeReady: true

    signal preparingForSleep()
    signal wakingUp()
}
