pragma Singleton

import QtQuick

// What the lock screen's face reads from the settings.
QtObject {
    readonly property QtObject o: QtObject {
        property bool clock24: true
        readonly property bool tagLock: false
        readonly property string titleTag: ""
        readonly property string profileName: ""
        readonly property var avatarFrame: Look.frame
        readonly property string avatar: Look.avatar === "" ? "" : decodeURIComponent(String(Qt.resolvedUrl("../" + Look.avatar)).replace(/^file:\/\//, ""))
    }
}
