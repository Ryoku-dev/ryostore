pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi

// Ryoku adapter for upstream services/UserIdentity.qml. Upstream runs getent for
// the account's full name; here the name is the one the user set in their Ryoku
// profile (Hub), and the login name otherwise.
QtObject {
    id: root

    readonly property string rawUser: Quickshell.env("USER") || Quickshell.env("LOGNAME") || "User"
    readonly property string displayName: String(RyokuUi.ProfileStore.get("text.name", "") || "") || rawUser
    readonly property string subtitle: "--- The Hikaide ---"
}
