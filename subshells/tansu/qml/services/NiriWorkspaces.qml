pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Ryoku adapter for upstream's NiriWorkspaces (niri's event socket, read
// directly). Ryoku's window-manager facade already gives every compositor's
// workspaces in one shape, so this answers from Wm on all of them and the bar
// takes this one path everywhere. Workspaces are numbered per output from 1, in
// the order the window manager lists them (the same numbering as the compat
// Hyprland facade).
//
//   activeOn(output)    the number of the active workspace on that output
//   occupiedOn(output)  the numbers of the workspaces there with windows
//   focus(output, n)    focus the nth workspace on that output (or its last)
Singleton {
    id: root

    readonly property bool running: true

    // The non-special workspaces on `output`, in order.
    function onOutput(output) {
        const list = Wm.workspaces.filter(w => !w.special && (output === "" || w.output === output || w.output === ""))
        return list.slice().sort((a, b) => {
            const ai = typeof a.index === "number" ? a.index : list.indexOf(a)
            const bi = typeof b.index === "number" ? b.index : list.indexOf(b)
            return ai - bi
        })
    }

    function activeOn(output) {
        const list = root.onOutput(output || "")
        const i = list.findIndex(w => w.active)
        return i >= 0 ? i + 1 : 1
    }

    function occupiedOn(output) {
        const list = root.onOutput(output || "")
        const out = []
        for (let i = 0; i < list.length; i++) {
            if (list[i].occupied || (list[i].windows || 0) > 0)
                out.push(i + 1)
        }
        return out
    }

    function focus(output, idx) {
        const list = root.onOutput(output || "")
        if (list.length === 0) {
            console.warn("NiriWorkspaces: no workspaces known on " + output + " yet")
            return
        }
        const n = Number(idx)
        const ws = (Number.isFinite(n) && n >= 1 && list[n - 1]) ? list[n - 1] : list[list.length - 1]
        Wm.focusWorkspace(ws.id)
    }
}
