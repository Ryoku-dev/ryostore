pragma Singleton

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Quickshell.Hyprland's API over Ryoku's window service, so the carried files keep
// upstream's code on every window manager Ryoku runs.
Singleton {
    id: root

    readonly property bool usingLua: true
    readonly property bool canFloat: Wm.caps.windowFloat === true
    readonly property HyprlandObjects monitors: HyprlandObjects {}
    readonly property HyprlandObjects workspaces: HyprlandObjects {}
    readonly property HyprlandObjects toplevels: HyprlandObjects {}

    property HyprlandMonitor focusedMonitor: null
    readonly property HyprlandWorkspace focusedWorkspace: focusedMonitor?.activeWorkspace ?? null
    property HyprlandToplevel activeToplevel: null

    // Some window managers count workspaces per output, so two can share a number. A
    // zero-width space per output keeps the addresses apart and still reads as a number.
    property bool sharedNumbers: false

    signal rawEvent(event: HyprlandEvent)

    function numberAddress(monitor: HyprlandMonitor, number: int): string {
        return number + (sharedNumbers ? "﻿".repeat(monitor?.id ?? 0) : "");
    }

    function monitorFor(screen: ShellScreen): HyprlandMonitor {
        return monitors.values.find(m => m.name === screen?.name) ?? null;
    }

    function focus(wmId: string, special: bool): void {
        if (special)
            Wm.toggleSpecialWorkspace(wmId.replace(/^special:/, ""));
        else
            Wm.focusWorkspace(wmId);
    }

    function refreshMonitors(): void {}
    function refreshWorkspaces(): void {}
    function refreshToplevels(): void {}

    // Upstream's requests are Lua dispatcher calls; these are the ones its files make.
    function dispatch(request: string): void {
        const call = request.match(/^hl\.dsp\.([a-z_.]+)\((.*)\)$/);
        if (!call)
            return console.warn("caelestia: unsupported dispatch:", request);

        const arg = name => call[2].match(new RegExp(`\\b${name} = "([^"]*)"`))?.[1] ?? "";
        const client = toplevels.values.find(t => `address:0x${t.address}` === arg("window"));
        const find = key => workspaces.values.find(w => w.address === key || w.name === key);

        switch (call[1]) {
        case "focus":
            const step = arg("workspace").match(/^[re]([+-])1$/);
            if (step)
                Wm.cycleWorkspace(step[1] === "+" ? 1 : -1);
            else if (find(arg("workspace")))
                find(arg("workspace")).activate();
            else
                Wm.focusWorkspace(arg("workspace").trim());
            break;
        case "workspace.toggle_special":
            Wm.toggleSpecialWorkspace(call[2].replace(/^"|"$/g, "").replace(/^special:/, ""));
            break;
        case "window.move":
            if (client)
                Wm.moveWindowToWorkspace(client.wmId, find(numberAddress(client.monitor, Number(arg("workspace"))))?.wmId ?? arg("workspace"));
            break;
        case "window.float":
            if (client)
                Wm.floatWindow(client.wmId);
            break;
        case "window.kill":
            if (client)
                Wm.closeWindow(client.wmId);
            break;
        default:
            console.warn("caelestia: unsupported dispatch:", request);
        }
    }

    // Keeps one object per key across updates: upstream compares them and watches their properties.
    function reconcile(model: HyprlandObjects, component: Component, rows: var): void {
        const old = new Map(model.values.map(o => [o.wmId ?? o.name, o]));
        const next = rows.map(row => {
            const object = old.get(row.wmId ?? row.name) ?? component.createObject(root);
            old.delete(row.wmId ?? row.name);
            for (const key in row) {
                if (key !== "lastIpcObject" || JSON.stringify(object[key]) !== JSON.stringify(row[key]))
                    object[key] = row[key];
            }
            return object;
        });
        if (next.length !== model.values.length || next.some((o, i) => o !== model.values[i]))
            model.values = next;
        for (const gone of old.values())
            gone.destroy(1000);
    }

    function sync(): void {
        const numbers = Wm.workspaces.filter(w => !w.special).map(w => w.index);
        sharedNumbers = new Set(numbers).size < numbers.length;

        reconcile(monitors, monitorComponent, Wm.outputs.filter(o => !o.disabled).map((o, i) => ({
                    id: i,
                    name: o.name,
                    x: o.x ?? 0,
                    y: o.y ?? 0,
                    width: o.width,
                    height: o.height,
                    scale: o.scale || 1,
                    focused: o.name === Wm.focusedOutput
                })));
        const monitorOf = name => monitors.values.find(m => m.name === name) ?? null;

        reconcile(workspaces, workspaceComponent, Wm.workspaces.map((w, i) => ({
                    wmId: String(w.id),
                    address: w.special ? String(w.id) : numberAddress(monitorOf(w.output), w.index || i + 1),
                    name: String(w.name || w.index || i + 1),
                    active: w.active,
                    focused: w.active && w.output === Wm.focusedOutput,
                    urgent: w.urgent,
                    hasFullscreen: w.fullscreen,
                    monitor: monitorOf(w.output),
                    lastIpcObject: {
                        type: w.special ? "special" : "regular",
                        windows: w.windows
                    }
                })));
        const workspaceOf = id => workspaces.values.find(w => w.wmId === String(id)) ?? null;

        reconcile(toplevels, toplevelComponent, Wm.windows.map(w => ({
                    wmId: String(w.id),
                    address: String(w.id).replace(/^0x/, ""),
                    title: w.title,
                    activated: w.id === Wm.focusedWindow?.id,
                    workspace: workspaceOf(w.workspace),
                    monitor: monitorOf(w.output),
                    wayland: w.toplevel,
                    lastIpcObject: {
                        class: w.appId,
                        initialClass: w.appId,
                        mapped: true,
                        at: [w.x, w.y],
                        size: [w.width, w.height],
                        floating: w.floating,
                        pinned: false,
                        xwayland: false,
                        tags: [],
                        fullscreen: w.toplevel?.fullscreen ? 2 : w.toplevel?.maximized ? 1 : 0
                    }
                })));

        for (const ws of workspaces.values) {
            const held = toplevels.values.filter(t => t.workspace === ws);
            if (held.length !== ws.toplevels.values.length || held.some((t, i) => t !== ws.toplevels.values[i]))
                ws.toplevels.values = held;
        }
        for (const mon of monitors.values) {
            const shown = workspaces.values.filter(w => w.monitor === mon && w.active);
            const special = shown.find(w => w.lastIpcObject.type === "special");
            const ipc = {
                specialWorkspace: {
                    address: special?.address ?? "",
                    name: special?.name ?? ""
                }
            };
            mon.activeWorkspace = shown.find(w => w !== special) ?? null;
            if (JSON.stringify(mon.lastIpcObject) !== JSON.stringify(ipc))
                mon.lastIpcObject = ipc;
        }
        focusedMonitor = monitorOf(Wm.focusedOutput) ?? monitors.values[0] ?? null;
        activeToplevel = toplevels.values.find(t => t.activated) ?? null;
    }

    Component.onCompleted: sync()

    Connections {
        function onOutputsChanged(): void {
            Qt.callLater(root.sync);
        }
        function onWorkspacesChanged(): void {
            Qt.callLater(root.sync);
        }
        function onWindowsChanged(): void {
            Qt.callLater(root.sync);
        }
        function onFocusedWindowChanged(): void {
            Qt.callLater(root.sync);
        }
        function onFocusedOutputChanged(): void {
            Qt.callLater(root.sync);
        }

        target: Wm
    }

    Component {
        id: monitorComponent

        HyprlandMonitor {}
    }

    Component {
        id: workspaceComponent

        HyprlandWorkspace {}
    }

    Component {
        id: toplevelComponent

        HyprlandToplevel {}
    }
}
