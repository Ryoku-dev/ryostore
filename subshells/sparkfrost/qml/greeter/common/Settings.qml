pragma Singleton

import QtQuick

// What the lock screen's face reads from the settings.
QtObject {
    readonly property QtObject o: QtObject {
        property bool clock24: true
        // The picture is that of the one who made this theme.
        property bool mine: true
        readonly property bool tagLock: false
        readonly property string titleTag: ""
        readonly property string profileName: ""
        readonly property var avatarFrame: mine ? Look.frame : undefined
        readonly property string avatar: !mine || Look.avatar === "" ? "" : decodeURIComponent(String(Qt.resolvedUrl("../" + Look.avatar)).replace(/^file:\/\//, ""))
    }
}
