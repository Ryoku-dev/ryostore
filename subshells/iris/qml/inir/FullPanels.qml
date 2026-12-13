import QtQuick
import Quickshell
import Quickshell.Io
import inir
import inir.services
import inir.modules.common
import inir.modules.closeConfirm
import inir.modules.regionSelector
import shell.services as Ryoku

Item {
    Component.onCompleted: { void GlobalActions.allActions; void KeybindCatalogue.categories }
    CloseConfirm {}
    RegionSelectorRouter {}
    Connections {
        target: Ryoku.ShellState
        function onSurfaceRequested(id, mon, context) {
            if (id === "cheatsheet") GlobalStates.cheatsheetOpen = !GlobalStates.cheatsheetOpen
            else if (id === "tools") GlobalStates.overlayOpen = !GlobalStates.overlayOpen
        }
    }
    IpcHandler {
        target: "cheatsheet"
        function open(): void { GlobalStates.cheatsheetOpen = true }
        function close(): void { GlobalStates.cheatsheetOpen = false }
        function toggle(): void { GlobalStates.cheatsheetOpen = !GlobalStates.cheatsheetOpen }
    }
    IpcHandler {
        target: "overlay"
        function toggle(): void { GlobalStates.overlayOpen = !GlobalStates.overlayOpen }
        function tool(identifier: string, action: string): string {
            const state = Persistent.states.overlay
            if (!state || typeof state[identifier] !== "object") return "Unknown tool"
            const open = Array.from(state.open ?? []).includes(identifier)
            const wanted = action === "on" ? true : action === "off" ? false : !open
            state.open = wanted ? Array.from(state.open ?? []).filter(id => id !== identifier).concat([identifier])
                : Array.from(state.open ?? []).filter(id => id !== identifier)
            return wanted ? "on" : "off"
        }
    }
}
