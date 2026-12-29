pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../common"

// Whether the screen is being shared or recorded through the desktop portal
// (Discord, OBS, a browser call): the portal then offers a picture stream in
// PipeWire, under its own name. A webcam has another name and does not count.
// A recorder that grabs the screen some other way is not seen from here.
Singleton {
    id: root

    readonly property var portal: /^(xdph|xdg-desktop-portal|niri|kwin|gnome-shell|cosmic|hyprland)/i
    readonly property bool sharing: Settings.o.streamAuto && Pipewire.nodes.values.some(n => n && !n.audio && root.portal.test(n.name ?? ""))

    Binding {
        target: ShellState
        property: "sharing"
        value: root.sharing
    }
}
