pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../../../compat/hyprland"
import ".." as C

// Workspace slots for one screen's bar, read from Ryoku's Wm facade on every
// compositor. Slots are numbered the way Hyprland.qml numbers workspaces:
// globally on a fixed workspace model, per output on a dynamic one.
NestableObject {
    id: root

    required property var screen
    readonly property string monitorName: screen?.name ?? ""

    readonly property var hyprMonitor: Hyprland.monitorFor(screen)
    readonly property var liveMonitorData: root.hyprMonitor

    readonly property Toplevel activeWindow: ToplevelManager.activeToplevel
    readonly property int shownCount: C.Config.options.bar.workspaces.shown

    readonly property var _activeWorkspace: {
        const list = Wm.workspaces || [];
        for (let i = 0; i < list.length; i++)
            if (list[i].active === true && list[i].special !== true && list[i].output === root.monitorName)
                return list[i];
        const o = Wm.outputByName(root.monitorName);
        return o && o.activeWorkspace ? Wm.workspaceById(String(o.activeWorkspace)) : null;
    }

    readonly property int activeNumber: {
        const n = root._activeWorkspace ? Hyprland.workspaceNumber(root._activeWorkspace) : 1;
        return n > 0 ? n : 1;
    }

    // An empty active workspace on a fixed model is "fake": it only exists
    // because it is shown. Dynamic models always keep a real empty one.
    readonly property bool currentWorkspaceNotFake: Wm.workspaceModel === "dynamic"
        || !root._activeWorkspace
        || root._occupiedKey(String(root._activeWorkspace.id))
    readonly property int fakeWorkspace: currentWorkspaceNotFake ? -9999 : activeNumber

    readonly property int group: Math.floor((activeNumber - 1) / shownCount)

    // A scratchpad shown on this output, where the provider reports one.
    readonly property var specialWorkspace: {
        const list = Wm.workspaces || [];
        for (let i = 0; i < list.length; i++)
            if (list[i].special === true && list[i].active === true && list[i].output === root.monitorName)
                return { id: Hyprland.workspaceNumber(list[i], i), name: list[i].name || "special" };
        return null;
    }
    readonly property bool specialWorkspaceActive: (specialWorkspace?.name ?? "") !== ""
    readonly property string specialWorkspaceName: specialWorkspaceActive ? (specialWorkspace.name.replace("special:", "") || "special") : ""

    property list<bool> occupied: []
    readonly property bool shouldShowAppIcons: (C.Config.options.bar?.workspaces?.style ?? "default") === "default" && Boolean(C.Config.options.bar?.workspaces?.showAppIcons || C.Config.options.bar?.workspaces?.indicatorStyle === "icon")
    property list<var> biggestWindow: shouldShowAppIcons ? occupied.map((_, index) => {
        const number = getWorkspaceIdAt(index)
        return root.biggestWindowForNumber(number)
    }) : []

    function getWorkspaceId(group, index) {
        return group * root.shownCount + index + 1
    }
    function getWorkspaceIdAt(index) {
        return root.getWorkspaceId(root.group, index)
    }

    function _keyFor(number) {
        return Hyprland.workspaceKeyFor(number, root.monitorName)
    }

    function _occupiedKey(key) {
        const ws = Wm.workspaceById(key)
        if (ws && ws.windows > 0)
            return true
        const wins = Wm.windows || []
        for (let i = 0; i < wins.length; i++)
            if (String(wins[i].workspace) === key)
                return true
        return false
    }

    // The window covering the most area, in HyprlandData's client shape.
    function biggestWindowForNumber(number) {
        const key = root._keyFor(number)
        if (key === "")
            return null
        let best = null
        let bestArea = -1
        const wins = Wm.windows || []
        for (let i = 0; i < wins.length; i++) {
            const w = wins[i]
            if (String(w.workspace) !== key)
                continue
            const area = (w.width || 0) * (w.height || 0)
            if (area > bestArea || (area === bestArea && best && w.focusOrder >= 0 && (best.focusOrder < 0 || w.focusOrder < best.focusOrder))) {
                best = w
                bestArea = area
            }
        }
        return best ? { class: best.appId || "", title: best.title || "", id: String(best.id), address: String(best.id) } : null
    }

    function updateWorkspaceOccupied() {
        const count = root.shownCount;
        let newOccupied = new Array(count);
        for (let i = 0; i < count; i++) {
            const key = root._keyFor(root.getWorkspaceId(root.group, i));
            newOccupied[i] = key !== "" && root._occupiedKey(key);
        }
        root.occupied = newOccupied;
    }

    Component.onCompleted: updateWorkspaceOccupied()

    Connections {
        target: Wm
        function onWorkspacesChanged() {
            root.updateWorkspaceOccupied()
        }
        function onWindowsChanged() {
            root.updateWorkspaceOccupied()
        }
    }

    onGroupChanged: updateWorkspaceOccupied()
    onShownCountChanged: updateWorkspaceOccupied()
    onMonitorNameChanged: updateWorkspaceOccupied()
}
