import QtQuick
import QtQuick.Window

// Where the compositor keeps the pointer to itself (niri), whatever of ours fills a screen's width passes on what it hears over its whole window.
Item {
    id: root
    HoverHandler {
        parent: root.Window.contentItem
        enabled: Prefs.gaze && !Pointing.live
        onPointChanged: if (hovered) Pointing.moved(root.Screen.name, point.scenePosition.x / root.Screen.width, point.scenePosition.y / root.Screen.height)
    }
}
