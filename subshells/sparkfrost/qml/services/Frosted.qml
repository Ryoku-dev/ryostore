import QtQuick
import Quickshell
import "../common"

// Put in a window, with the plate that is its glass: on compositors that blur
// on request (niri, KDE Plasma, COSMIC) what is behind the plate goes soft.
// Hyprland is asked in its own way (wm/HyprlandWm.qml), and inside Ryoku the
// blur is Ryoku's. Anywhere else this does nothing.
Scope {
    id: root

    required property var window
    required property Item plate
    property bool on: true

    LazyLoader {
        id: loader
        active: ShellState.standalone && Settings.o.hyprBlur && Compositor.blurs
        source: loader.active ? Qt.resolvedUrl("wm/Blur.qml") : ""
        onItemChanged: {
            const blur = loader.item;
            if (!blur)
                return;
            blur.plate = root.plate;
            blur.on = Qt.binding(() => root.on);
            blur.window = root.window;
        }
    }
}
