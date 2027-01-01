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
    property var due: []
    function place(names, workspace, floating) {
        root.due = root.due.concat([{
                names: names,
                workspace: workspace,
                floating: floating,
                known: (Wm.windows || []).map(w => String(w.id)),
                until: Date.now() + 20000
            }]);
        patience.restart();
    }
    function settle() {
        const left = [], taken = [];
        for (const d of root.due) {
            const w = Date.now() > d.until ? null : (Wm.windows || []).find(w => !d.known.includes(String(w.id)) && !taken.includes(w.id) && d.names.includes(String(w.appId || "").toLowerCase()));
            if (!w) {
                if (Date.now() <= d.until)
                    left.push(d);
                continue;
            }
            taken.push(w.id);
            if (d.floating && w.floating !== true)
                Wm.floatWindow(w.id);
            if (d.workspace > 0)
                Wm.moveWindowToWorkspace(w.id, String(d.workspace));
        }
        // One that found its place is not the next one's.
        for (const d of left)
            d.known = d.known.concat(taken.map(String));
        root.due = left;
    }
    Connections {
        target: Wm
        enabled: root.due.length > 0
        function onWindowsChanged() {
            Qt.callLater(root.settle);
        }
    }
    Timer {
        id: patience
        interval: 20000
        onTriggered: root.due = []
    }
}
