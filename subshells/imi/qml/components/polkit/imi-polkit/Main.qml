import QtQuick
import Quickshell
import "../../../shared"
import "../../../extras/polkit"

// Imi's full-screen password prompt as the polkit part. Ryoku's daemon stays
// the PolicyKit agent and runs the PAM conversation; the prompt reads the
// shell's Polkit service through Imi's PolkitService and answers with its
// submit() and cancel(). Ryoku loads this only while a request is open. When
// the user lets Imi's island draw password prompts, the island takes it.
Scope {
    Component.onCompleted: Runtime.componentUsers++
    Component.onDestruction: Qt.callLater(() => Runtime.componentUsers--)

    Polkit {}
}
