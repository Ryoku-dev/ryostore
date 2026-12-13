pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku-only: the link between Tansu's surfaces and its one phone. The scene sets
// `panel` to the Quick Panel while the subshell runs (null otherwise), so the bar,
// the dock, the cheat sheet and the power menu reach the same phone. A launcher
// asked for from the phone opens Ryoku's launcher on that screen (whichever
// launcher is chosen in Hub), with the phone put away first.
Singleton {
    id: root

    property var panel: null

    function openLauncher(screen) {
        if (root.panel) {
            if (typeof root.panel.dismissForSurface === "function")
                root.panel.dismissForSurface()
            else if (typeof root.panel.close === "function")
                root.panel.close()
        }
        const slice = screen ? Ryoku.ShellState.forScreen(screen) : Ryoku.ShellState.forActive()
        if (slice)
            slice.launcherOpen = true
    }
}
