pragma Singleton

import Quickshell
import shell.services as Host

Singleton {
    function toggle(surface, monitor): void {
        Host.ShellState.requestSurfaceActive(surface, monitor || "");
    }

    function show(surface, monitor): void {
        const screen = Quickshell.screens.find(screen => screen.name === monitor);
        const state = screen ? Host.ShellState.forScreen(screen) : Host.ShellState.forActive();
        if (!state || !state[surface + "Open"])
            toggle(surface, monitor);
    }

    function hide(surface, monitor): void {
        Host.ShellState.closeSurface(surface, monitor || "");
    }
}
