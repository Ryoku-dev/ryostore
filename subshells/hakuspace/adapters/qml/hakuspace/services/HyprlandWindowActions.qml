pragma Singleton
import QtQuick

// Ryoku adapter for upstream services/HyprlandWindowActions.qml. Upstream talks
// to Hyprland directly to minimise windows into a special workspace; Ryoku's Wm
// facade feeds the dock and the window list on every compositor instead.
QtObject {
    readonly property bool shared: false
    readonly property var windows: []
}
