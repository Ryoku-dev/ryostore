pragma Singleton
import QtQuick

// Ryoku adapter for upstream services/WindowModeSettings.qml. The floating or
// tiling mode and hyprbar are compositor configuration, which Ryoku owns, so
// HakuMenu's window rows are not offered.
QtObject {
    readonly property bool supported: false
    readonly property bool installed: false
    readonly property bool barsEnabled: false
    readonly property bool canToggleBars: false
    readonly property bool canTiling: false
    readonly property bool canFloating: false
    readonly property string displayedMode: ""
    readonly property string actionError: ""
    readonly property string readError: ""
    function acquire(owner) {}
    function release(owner) {}
    function setBarsVisible(visible) {}
    function submit(value) {}
}
