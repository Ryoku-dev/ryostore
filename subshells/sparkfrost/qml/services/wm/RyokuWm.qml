pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Inside Ryoku: Ryoku's neutral Wm, the same on every compositor Ryoku runs
// (Hyprland, niri, Wayfire), as its bar-style guide asks: a style never
// talks to a compositor itself. Compositor.qml loads this only inside Ryoku;
// on its own SparkFrost never imports Ryoku.Ui.Singletons.
Scope {
    id: root

    readonly property string kind: "ryoku"
    // "fixed": numbered workspaces (Hyprland); "dynamic": each output keeps
    // its own list (niri).
    readonly property bool fixed: Wm.workspaceModel !== "dynamic"
    readonly property bool perOutput: Wm.workspaceModel === "dynamic"

    readonly property var workspaces: (Wm.workspaces || []).filter(w => w.special !== true).map((w, i) => {
        const key = w.id !== undefined && w.id !== "" ? w.id : w.name;
        const list = Wm.windowsOnWorkspace(key) || [];
        const number = Number(w.index !== undefined ? w.index : w.name);
        return {
            id: key,
            index: Number.isFinite(number) && number > 0 ? number : i + 1,
            name: w.name || String(key),
            output: w.output || "",
            active: w.active === true,
            focused: w.active === true && (w.output || "") === Wm.focusedOutput,
            urgent: w.urgent === true,
            windows: list.length > 0 ? list.length : Math.max(0, Number(w.windows) || 0),
            apps: list.map(x => String(x.appId || "")),
            fullscreen: w.fullscreen === true
        };
    })
    readonly property string focusedOutput: Wm.focusedOutput || ""
    readonly property string focusedTitle: Wm.focusedWindow ? (Wm.focusedWindow.title || "") : ""

    function hasFullscreen(output) {
        return Wm.outputHasFullscreen(output);
    }
    // A numbered slot that does not exist yet is addressed by its number,
    // which Ryoku's fixed model accepts.
    function focusWorkspace(ws) {
        Wm.focusWorkspace(ws?.id !== undefined ? ws.id : String(ws?.index ?? 1));
    }
    function cycleWorkspace(delta, output) {
        Wm.cycleWorkspace(delta);
    }

    // Every open window, with the handle its picture is taken from.
    function openWindows() {
        return (Wm.windows || []).map(w => ({
                    key: "w" + w.id,
                    id: w.id,
                    toplevel: w.toplevel ?? null,
                    appId: w.appId || "",
                    title: w.title || "",
                    workspace: String(w.workspace ?? ""),
                    width: w.width || 0,
                    height: w.height || 0
                }));
    }
    function focusWindow(w) {
        Wm.focusWindow(w.id);
    }
    readonly property bool moves: Wm.caps?.workspaces === true
    function moveWindow(w, ws) {
        Wm.moveWindowToWorkspace(w.id, ws?.id !== undefined ? ws.id : String(ws?.index ?? 1));
    }

    // The next new window of a program goes where the launcher was told: to
    // a workspace, or floating. names: what its class may be.
    readonly property bool places: true
    property var due: null
    function place(names, workspace, floating) {
        root.due = {
            names: names,
            workspace: workspace,
            floating: floating,
            known: (Wm.windows || []).map(w => String(w.id))
        };
        patience.restart();
    }
    function settle() {
        const d = root.due;
        const w = d ? (Wm.windows || []).find(w => !d.known.includes(String(w.id)) && d.names.includes(String(w.appId || "").toLowerCase())) : null;
        if (!w)
            return;
        root.due = null;
        patience.stop();
        if (d.floating && w.floating !== true)
            Wm.floatWindow(w.id);
        if (d.workspace > 0)
            Wm.moveWindowToWorkspace(w.id, String(d.workspace));
    }
    Connections {
        target: Wm
        enabled: root.due !== null
        function onWindowsChanged() {
            Qt.callLater(root.settle);
        }
    }
    Timer {
        id: patience
        interval: 20000
        onTriggered: root.due = null
    }
}
