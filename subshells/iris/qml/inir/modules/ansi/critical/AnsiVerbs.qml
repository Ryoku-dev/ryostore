import QtQuick
import inir
import inir.services
import inir.modules.ansi.state

// How ANSi answers the shell's shared verbs. The launcher key opens the command line; the task view is the compositor's own.
QtObject {
    id: root
    readonly property var verbs: ({
        wallpaperSelector: { online: source => { AnsiState.asked = { source: source === "live" ? "motionbgs" : source, words: "" }; AnsiState.browseWeb() } },
        owner: "ansi",
        dev: { close: () => AnsiState.close() },
        controlPanel: { toggle: () => AnsiState.toggle("controls"), open: () => AnsiState.open("controls"), close: () => AnsiState.close() },
        vpn: { open: () => AnsiState.open("vpn") },
        overview: {
            toggle: () => AnsiState.toggle("launcher"),
            open: () => AnsiState.open("launcher"),
            close: () => AnsiState.close(),
            search: text => { AnsiState.query = text; AnsiState.show("launcher", "", "", -1, AnsiState.edge) },
            clipboardToggle: () => { GlobalStates.clipboardOpen = !GlobalStates.clipboardOpen },
            actionOpen: () => AnsiState.open("launcher")
        },
        altSwitcher: {
            open: list => AnsiState.askSwitcher("open", list),
            close: list => AnsiState.askSwitcher("close", list),
            toggle: list => AnsiState.askSwitcher("toggle", list),
            next: list => AnsiState.askSwitcher("next", list),
            previous: list => AnsiState.askSwitcher("previous", list)
        },
        taskview: {
            toggle: () => NiriService.toggleOverview(),
            open: () => { if (!NiriService.inOverview) NiriService.toggleOverview() },
            close: () => { if (NiriService.inOverview) NiriService.toggleOverview() }
        }
    })
    Component.onCompleted: GlobalStates.familyVerbs = root.verbs
    Component.onDestruction: if (GlobalStates.familyVerbs === root.verbs) GlobalStates.familyVerbs = ({})
}
