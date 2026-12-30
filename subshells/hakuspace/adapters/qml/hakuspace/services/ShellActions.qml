pragma Singleton
import QtQuick
import Quickshell
import "."

// Ryoku adapter for upstream services/ShellActions.qml. Upstream runs
// power_ctl.sh, session_exit_ctl.sh and haku_backend.sh; here the session
// actions are Ryoku's (RyokuSession) and there is no second backend to switch to.
QtObject {
    id: root

    readonly property bool backendBusy: false
    property string backendError: ""
    signal backendFinished(bool success)
    readonly property bool sessionBusy: false

    function switchBackend(backendId) { return false }
    function exitSession() { return RyokuSession.power("logout") }
    function reboot() { return RyokuSession.power("reboot") }
    function power(action) { return RyokuSession.power(action) }
}
