import QtQuick
import Quickshell.Wayland
import "../common"
import "../services"

// The focused window, after a sound-wave marker.
Row {
    id: root

    property real maxWidth: 260

    spacing: 8
    // Hidden when the bar leaves it no room worth having.
    visible: Settings.o.barTitle && title.text !== "" && root.maxWidth >= 40

    Marker {
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.alpha(Theme.text1, 0.55)
    }
    Txt {
        id: title
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Math.max(0, root.maxWidth))
        elide: Text.ElideRight
        // The compositor's own word where it has one (Ryoku, Hyprland, niri),
        // else the foreign-toplevel protocol.
        text: Privacy.on ? "" : Compositor.focusedTitle || (ToplevelManager.activeToplevel?.title ?? "")
        font.pixelSize: 13
        color: Theme.text2
    }
}
