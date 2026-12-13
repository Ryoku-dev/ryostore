pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import ".."
import "../modules/common"

// Present the shell's existing Polkit conversation without changing the
// session's credential helpers or installing a command wrapper.
Singleton {
    id: root

    readonly property var options: Config.ready ? Config.options.bar.floatingNotch : null
    readonly property bool polkitOnIsland: GlobalStates.islandOwnsAskpass && root.options?.askpassPolkit === true
    readonly property string currentStyle: root.options?.askpassStyle === "pill" ? "pill" : "card"
    readonly property int waitingCount: 0
    property int revision: 0
    property var current: null
    readonly property bool wanted: root.polkitOnIsland && PolkitService.active && !!PolkitService.flow
    onWantedChanged: root.syncPrompt()
    Component.onCompleted: root.syncPrompt()

    function syncPrompt() {
        if (root.wanted === !!root.current)
            return;
        root.revision++;
        root.current = root.wanted ? {
            id: root.revision, kind: "polkit", route: "askpass",
            prompt: PolkitService.cleanPrompt, command: PolkitService.cleanMessage,
            echo: PolkitService.flow?.responseVisible ?? false,
            confirm: false, info: false, requester: 0, attempt: 0, pending: false,
            racesFinger: false, fingerprintOver: false, windowClass: "", windowTitle: "",
            focusNow: true, resolved: true, arrivedAt: Date.now()
        } : null;
    }

    function submit(secret) {
        if (!root.current || root.current.pending || !PolkitService.interactionAvailable)
            return false;
        root.current = Object.assign({}, root.current, { pending: true });
        root.revision++;
        PolkitService.submit(secret);
        return true;
    }

    function cancel() {
        if (!root.current)
            return;
        root.current = null;
        root.revision++;
        PolkitService.cancel();
    }

    Connections {
        target: PolkitService
        function onInteractionAvailableChanged() {
            if (!root.current || !PolkitService.interactionAvailable)
                return;
            root.current = Object.assign({}, root.current, {
                attempt: root.current.attempt + (root.current.pending ? 1 : 0),
                pending: false, prompt: PolkitService.cleanPrompt,
                echo: PolkitService.flow?.responseVisible ?? false
            });
            root.revision++;
        }
    }
}
