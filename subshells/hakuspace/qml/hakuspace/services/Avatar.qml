pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Ryoku adapter for upstream services/Avatar.qml. Upstream keeps its own avatar
// copy through avatar_ctl.sh. Here the picture is the account's, where Ryoku's
// AvatarImage and login managers read it: the AccountsService icon, then ~/.face
// and ~/.face.icon. Choosing another picture happens in Ryoku Hub > Users.
QtObject {
    id: root

    readonly property string userName: Quickshell.env("USER") || Quickshell.env("LOGNAME") || ""
    readonly property string home: Quickshell.env("HOME") || ""
    readonly property var candidates: [
        userName !== "" ? "/var/lib/AccountsService/icons/" + userName : "",
        home !== "" ? home + "/.face" : "",
        home !== "" ? home + "/.face.icon" : ""
    ]
    property var present: [false, false, false]
    readonly property string path: present[0] ? candidates[0] : present[1] ? candidates[1] : present[2] ? candidates[2] : ""
    readonly property string source: path ? "file://" + path : ""
    readonly property bool hasAvatar: path.length > 0
    readonly property bool busy: false
    property string lastError: ""
    property int revision: 0
    signal committed(bool success)

    function mark(index, ok) {
        if (present[index] === ok) return
        var next = present.slice()
        next[index] = ok
        present = next
        revision++
    }
    function refresh() {
        probe0.reload(); probe1.reload(); probe2.reload()
    }
    // The picture is chosen in Hub > Users, where AccountsService stores it.
    function setAvatar(localPath) {
        RyokuSession.openHub("users")
    }
    function reportDecodeError(msg) {
        lastError = msg ? msg : "This image could not be opened."
    }

    property FileView probe0: FileView {
        path: root.candidates[0]
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.mark(0, true)
        onLoadFailed: root.mark(0, false)
    }
    property FileView probe1: FileView {
        path: root.candidates[1]
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.mark(1, true)
        onLoadFailed: root.mark(1, false)
    }
    property FileView probe2: FileView {
        path: root.candidates[2]
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.mark(2, true)
        onLoadFailed: root.mark(2, false)
    }
}
