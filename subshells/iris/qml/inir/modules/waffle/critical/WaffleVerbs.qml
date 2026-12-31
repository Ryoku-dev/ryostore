import QtQuick
import inir.modules.waffle.actionCenter
import inir
import inir.modules.common
import inir.services
import inir.services.deferred
import inir.modules.waffle.state

// How Waffle answers the shell's shared verbs: Task View, its own clipboard and the Start search for the overview,
// its dev destinations; Orbit stays Material's. Cleared when Waffle goes.
QtObject {
    id: root

    function _search(prefix: string): void {
        LauncherSearch.ensurePrefix(prefix)
        GlobalStates.searchOpen = true
    }

    readonly property var verbs: ({
        owner: "waffle",
        // Leaving Waffle closes its panels, so they don't come back open with it.
        family: {
            leave: () => WaffleState.closeAll()
        },
        taskview: {
            toggle: () => { if (WaffleState.taskViewOpen) WaffleState.taskViewOpen = false; else WaffleState.openTaskView("") },
            open: () => { WaffleState.openTaskView("") },
            close: () => { WaffleState.taskViewOpen = false }
        },
        controlPanel: {
            toggle: () => { WaffleState.actionCenterOpen = !WaffleState.actionCenterOpen },
            open: () => { WaffleState.actionCenterOpen = true },
            close: () => { WaffleState.actionCenterOpen = false }
        },
        vpn: { open: () => { ActionCenterContext.ask("vpn"); WaffleState.actionCenterOpen = true } },
        overview: {
            toggle: () => { GlobalStates.searchOpen = !GlobalStates.searchOpen },
            open: () => { GlobalStates.searchOpen = true },
            close: () => { GlobalStates.searchOpen = false },
            search: text => { LauncherSearch.query = text; GlobalStates.searchOpen = true },
            clipboardToggle: () => root._search(Config.options?.search?.prefix?.clipboard ?? ";"),
            actionOpen: () => root._search(Config.options?.search?.prefix?.action ?? "/")
        },
        dev: {
            open: surface => {
                switch (surface) {
                case "waffle-search":
                    LauncherSearch.query = DevNavigation.requestedView === "search" ? "a" : ""
                    GlobalStates.searchOpen = true
                    return true
                case "waffle-action-center": WaffleState.actionCenterOpen = true; return true
                case "waffle-notification-center": WaffleState.notificationCenterOpen = true; return true
                case "waffle-widgets": WaffleState.widgetsOpen = true; return true
                case "waffle-taskview": WaffleState.openTaskView(""); return true
                }
                return false
            },
            close: () => WaffleState.closeAll()
        },
        clipboard: {
            open: () => { WaffleState.clipboardOpen = true },
            close: () => { WaffleState.clipboardOpen = false },
            toggle: () => { WaffleState.clipboardOpen = !WaffleState.clipboardOpen },
            shown: () => WaffleState.clipboardOpen
        }
    })

    Component.onCompleted: GlobalStates.familyVerbs = root.verbs
    Component.onDestruction: if (GlobalStates.familyVerbs === root.verbs) GlobalStates.familyVerbs = ({})
}
