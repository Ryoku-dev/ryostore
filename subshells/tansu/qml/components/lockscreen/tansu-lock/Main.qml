import QtQuick
import "../../../services"
import "../../../modules/tansu/lock"

// Tansu's lock screen (upstream LockHost: the default face or the Calendar
// poster, Settings › General › Launcher & lock) inside Ryoku's lock process,
// once per lock surface. Ryoku keeps the session lock, PAM and unlocking;
// LockContext signs in only through the `lock` object Ryoku passes.
Item {
    id: root
    property var screen: null
    property var lock: null

    // Upstream reads the keys in the look itself (LockSurface or LockCalendar,
    // typing into LockContext). Ready once that look holds the focus of its
    // Loader and the Loader holds it here, so this surface's keys reach it.
    readonly property bool lockReady: !!host.look && host.look.focus && host.look.parent.focus

    focus: true

    LockContext {
        id: ctx
        lock: root.lock
    }

    LockHost {
        id: host
        anchors.fill: parent
        focus: true
        context: ctx
        uiScale: ShellScale.forScreen(root.screen)
        screenName: root.screen ? root.screen.name : ""
        live: true
    }
}
