import Quickshell
import Quickshell.Wayland

// No workspaces to show, only the focused window's name (Compositor.qml).
Scope {
    readonly property string kind: "other"
    readonly property bool fixed: false
    readonly property bool perOutput: false
    readonly property var workspaces: []
    readonly property string focusedOutput: ToplevelManager.activeToplevel?.screens?.[0]?.name ?? ""
    readonly property string focusedTitle: ToplevelManager.activeToplevel?.title ?? ""

    function focusWorkspace(ws) {}
    function cycleWorkspace(delta, output) {}
}
