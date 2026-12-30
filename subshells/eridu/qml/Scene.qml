import QtQuick
import Quickshell
import Quickshell.Io
import "kit"
import "stage"
import "select"

// The full desktop's own part: the agent's stage on every screen and the agent screen. Bar, launcher and the
// rest are separate components, so each can be used without this.
Scope {
    id: root
    required property var modelData
    readonly property string output: modelData?.name ?? ""
    readonly property bool first: Quickshell.screens.length > 0 && Quickshell.screens[0].name === output

    LazyLoader {
        active: Prefs.loaded && Prefs.stage !== "off"
        Stage { modelData: root.modelData }
    }
    LazyLoader {
        active: Stagehand.selecting && Stagehand.selectOn === root.output
        Select { modelData: root.modelData }
    }
    // The first time, the agents introduce themselves.
    Timer {
        interval: 1200
        running: root.first && Prefs.loaded && !Prefs.met && Agents.known && Prefs.stage !== "off"
        onTriggered: { Prefs.set("met", true); if (!Agents.has) Stagehand.openSelect(root.output, true) }
    }
    IpcHandler {
        target: root.first ? "eridu" : ""
        function agents(): string { Stagehand.selecting ? Stagehand.selecting = false : Stagehand.openSelect(""); return "ok" }
        function agent(id: string): string { Agents.pick(id); return Agents.isReady(id) ? "ok" : "fetching" }
        function wear(): string { Stagehand.wear(); return "ok" }
        function widgets(on: string): string { Stagehand.furnish(on !== "off", Stagehand.screenFor("")); return "ok" }
        function cue(clip: string): string { Stagehand.cue(clip); return "ok" }
    }
}
