import QtQuick
import Quickshell
import "../../../kit"

// Ryoku hands the dock one screen; the window is its own surface.
Item {
    id: root
    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: loader.item
    width: 0; height: 0
    LazyLoader {
        id: loader
        active: Prefs.dock !== "off" && (root.surfaceVisible || root.stageEditing) && !!root.screen
        Strip { screen: root.screen; stageEditing: root.stageEditing }
    }
}
