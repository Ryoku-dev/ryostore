import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../kit"

Scope {
    id: root
    property var auth: Ryoku.Polkit
    readonly property bool asking: auth.active
    onAskingChanged: if (asking) hold.active = true
    Component.onCompleted: if (asking) hold.active = true

    LazyLoader {
        id: hold
        Ask {
            screen: Stagehand.screenFor("")
            auth: root.auth
            onGone: hold.active = false
        }
    }
}
