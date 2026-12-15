import QtQml

// Sizes in KiB.
QtObject {
    property string mount
    property real used
    property real total
    readonly property real free: Math.max(0, total - used)
    readonly property real perc: total > 0 ? used / total : 0
    property bool hasRoot
}
