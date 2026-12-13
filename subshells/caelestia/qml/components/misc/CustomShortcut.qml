import QtQuick
import shell.services as RyokuServices

// Upstream registers a Hyprland GlobalShortcut named caelestia:<name>. Ryoku
// binds chords on every compositor in Settings > Keyboard shortcuts; a chord
// bound to `qs ipc call shell openSurface '' 'caelestia#<name>'` reaches the
// shortcut through Ryoku's surface bus. The bus has no key-up, so released
// follows pressed at once.
QtObject {
    id: root

    property string name: ""
    property string description: ""

    signal pressed
    signal released

    readonly property Connections route: Connections {
        function onSurfaceRequested(id, mon, context): void {
            if (root.name && id === `caelestia#${root.name}`) {
                root.pressed();
                root.released();
            }
        }

        target: RyokuServices.ShellState
    }
}
