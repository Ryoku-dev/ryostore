import QtQuick
import Quickshell
import Quickshell.Io
import "kit"
import "stage"

// The full desktop's own part: the poster and the board on every screen. Every other part is a component that also works alone.
Scope {
    id: root
    required property var modelData
    readonly property bool first: Quickshell.screens.length > 0 && Quickshell.screens[0].name === (modelData?.name ?? "")
    LazyLoader { active: Prefs.loaded && (Prefs.poster || Prefs.board); Stage { modelData: root.modelData } }
    IpcHandler {
        enabled: root.first; target: "stoa"
        function poster(id: string): string { if (id !== "each" && !Posters.all.some(p => p.id === id)) return "unknown"; Prefs.set("series", id); return "ok" }
        function board(): string { Prefs.set("board", !Prefs.board); return "ok" }
    }
}
