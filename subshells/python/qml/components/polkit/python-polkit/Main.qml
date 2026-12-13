// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
// Ryoku adapter: Python's authentication prompt (polkit/PythonPolkit.qml) as
// Ryoku's polkit component. It only draws the Polkit service's state. The
// complete Python subshell already carries the same prompt in its Scene, so
// this one stays out of the way while that Scene is up.
import QtQuick
import Quickshell
import "../../.."
import "../../../polkit" as Policy

Scope {
    id: root

    Component.onCompleted: Runtime.acquire("polkit")
    Component.onDestruction: Qt.callLater(function() { Runtime.release("polkit"); })

    LazyLoader {
        active: !Runtime.subshellActive
        component: Policy.PythonPolkit {}
    }
}
