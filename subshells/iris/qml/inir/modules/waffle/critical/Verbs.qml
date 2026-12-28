import QtQuick
import inir
import inir.modules.common
import inir.services
import inir.services.deferred
import inir.modules.waffle.state

QtObject {
    id: root

    function search(prefix: string): void {
        LauncherSearch.ensurePrefix(prefix)
        Panes.open("start")
    }

    readonly property var verbs: ({
        owner: "waffle",
        family: {
            leave: () => Panes.closeAll()
        },
        taskview: {
            toggle: () => Panes.toggle("tasks"),
            open: () => Panes.open("tasks"),
            close: () => Panes.close("tasks")
        },
        controlPanel: {
            toggle: () => Panes.toggle("quick"),
            open: () => Panes.open("quick"),
            close: () => Panes.close("quick")
        },
        overview: {
            toggle: () => Panes.toggle("start"),
            open: () => Panes.open("start"),
            close: () => Panes.close("start"),
            clipboardToggle: () => root.search(Config.options?.search?.prefix?.clipboard ?? ";"),
            actionOpen: () => root.search(Config.options?.search?.prefix?.action ?? "/")
        },
        clipboard: {
            toggle: () => Panes.toggle("clip"),
            open: () => Panes.open("clip"),
            close: () => Panes.close("clip")
        },
        dev: {
            open: surface => {
                switch (surface) {
                case "waffle-search":
                    LauncherSearch.query = DevNavigation.requestedView === "search" ? "a" : ""
                    Panes.open("start")
                    return true
                case "waffle-action-center": Panes.open("quick"); return true
                case "waffle-notification-center": Panes.open("notices"); return true
                case "waffle-widgets": Panes.open("board"); return true
                case "waffle-taskview": Panes.open("tasks"); return true
                }
                return false
            },
            close: () => Panes.closeAll()
        }
    })

    Component.onCompleted: GlobalStates.familyVerbs = root.verbs
    Component.onDestruction: if (GlobalStates.familyVerbs === root.verbs) GlobalStates.familyVerbs = ({})
}
