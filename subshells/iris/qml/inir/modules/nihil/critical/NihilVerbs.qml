import QtQuick
import inir
import inir.services
import inir.modules.nihil.state

// How NiHiL answers the shell's shared verbs. The overview's is the shell's launcher key (Super+Space), so it opens
// NiHiL's launcher; the task view is the overview of the windows.
QtObject {
    id: root

    readonly property var verbs: ({
        owner: "nihil",
        dev: {
            close: () => NihilState.closeAll()
        },
        controlPanel: {
            toggle: () => NihilState.toggle("control"),
            open: () => NihilState.show("control"),
            close: () => { NihilState.controlOpen = false }
        },
        vpn: { open: () => NihilState.openVpn() },
        overview: {
            toggle: () => NihilState.toggleLauncher(),
            open: () => NihilState.openLauncher(),
            close: () => NihilState.closeOverview(),
            shown: () => NihilState.launcherOpen,
            clipboardToggle: () => { GlobalStates.clipboardOpen = !GlobalStates.clipboardOpen },
            actionOpen: () => NihilState.openOverview("search"),
            search: text => NihilState.searchFor(text, "all")
        },
        taskview: {
            toggle: () => NihilState.toggleOverview("windows"),
            open: () => NihilState.openOverview("windows"),
            close: () => NihilState.closeOverview()
        }
    })

    Component.onCompleted: GlobalStates.familyVerbs = root.verbs
    Component.onDestruction: if (GlobalStates.familyVerbs === root.verbs) GlobalStates.familyVerbs = ({})
}
