pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Ryoku adapter for upstream's GameModeService: Game Mode is Ryoku's own switch
// (Ryoku.Flags.gameMode, shared with the rest of the shell and the game bar), not
// a Hyprland script. Ryoku turns the compositor's effects down and holds
// notifications back itself; Tansu's own half (the fixed bar, no dock, no desktop
// widgets, the bar's audio tap stopped) still follows `enabled`, as upstream.
//
//   qs ipc call tansu-gamemode toggle | enable | disable | status
Singleton {
    id: root

    // True while Game Mode is on.
    readonly property bool enabled: Ryoku.Flags.gameMode

    // Ryoku's flags file is read before anything asks.
    readonly property bool loaded: true

    readonly property bool busy: false

    function toggle() {
        root.set(!root.enabled)
    }

    function set(want) {
        if ((want === true) !== root.enabled)
            Ryoku.Flags.gameMode = want === true
    }

    IpcHandler {
        target: "tansu-gamemode"

        function toggle(): void { root.toggle() }
        function enable(): void { root.set(true) }
        function disable(): void { root.set(false) }
        function status(): string { return root.enabled ? "on" : "off" }
    }
}
