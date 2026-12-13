pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi

// Ryoku adapter for Ambxst's AxctlService. Ambxst read compositor state from
// axctl through its daemon and sent Hyprland-style dispatcher strings back.
// Here the state is Ryoku's Wm facade, mapped into the same clients,
// workspaces and monitors shapes, and dispatch() translates the dispatcher
// strings Ambxst's QML sends into Wm actions. Anything else is refused: the
// upstream fallthrough ran `axctl system execute <raw string>`.
Singleton {
    id: root

    readonly property var focusedMonitor: root.monitorByName(RyokuUi.Wm.focusedOutput)
    readonly property var focusedWorkspace: {
        const ws = RyokuUi.Wm.focusedWorkspace;
        return ws ? root.mapWorkspace(ws) : null;
    }
    readonly property var focusedClient: {
        const win = RyokuUi.Wm.focusedWindow;
        if (!win)
            return null;
        return (root.clients.values || []).find(c => c.address === String(win.id)) ?? null;
    }

    readonly property bool overviewOpen: RyokuUi.Wm.overviewOpen
    // Ryoku's overview route picks the selected overview, else the compositor's
    // own; 0xta always asks the route.
    readonly property bool nativeOverviewSupported: false
    // Workspaces appear and disappear with their windows (the provider's
    // dynamic model). Upstream tested the compositor's name for this.
    readonly property bool dynamicWorkspaces: RyokuUi.Wm.workspaceModel === "dynamic"
    // Ryoku names no compositor outside its Wm facade; capability flags above
    // carry what Ambxst decided from the name.
    readonly property string compositorName: ""

    property QtObject clients: QtObject {
        property var values: []
    }

    property QtObject monitors: QtObject {
        property var values: []
    }

    property QtObject workspaces: QtObject {
        property var values: []
    }

    signal rawEvent(var event)

    function workspaceName(value) {
        const name = String(value ?? "");
        if (name.startsWith("special:")) return name;
        const separator = name.lastIndexOf(":");
        return separator >= 0 ? name.slice(separator + 1) : name;
    }

    function workspaceRef(value) {
        const identity = String(value ?? "");
        const name = root.workspaceName(identity);
        const numericId = Number(name);
        return {
            id: Number.isFinite(numericId) ? numericId : (parseInt(name) || 0),
            name: name,
            identity: identity
        };
    }

    function mapWorkspace(ws) {
        const name = root.workspaceName(ws.name || ws.id);
        const numeric = Number(name);
        return {
            id: Number.isFinite(numeric) ? numeric : (ws.index || parseInt(name) || 0),
            name: name || String(ws.index || ""),
            identity: String(ws.id),
            monitor: String(ws.output || ""),
            active: ws.active === true,
            layout: String(ws.layout || ""),
            special: ws.special === true,
            windows: ws.windows || 0
        };
    }

    function monitorByName(name) {
        const values = root.monitors.values || [];
        for (let i = 0; i < values.length; i++) {
            if (values[i].name === name)
                return values[i];
        }
        return null;
    }

    function monitorFor(screen) {
        if (!screen) return null;
        return root.monitorByName(screen.name || screen);
    }

    function workspaceByRef(value) {
        const key = String(value ?? "");
        const values = root.workspaces.values || [];
        return values.find(ws => ws.identity === key)
            || values.find(ws => ws.name === key)
            || values.find(ws => String(ws.id) === key)
            || null;
    }

    function clientByAddress(address) {
        return (root.clients.values || []).find(c => c.address === address) ?? null;
    }

    function rebuild() {
        const wsValues = RyokuUi.Wm.workspaces.map(ws => root.mapWorkspace(ws));
        const wsById = {};
        for (let i = 0; i < wsValues.length; i++)
            wsById[wsValues[i].identity] = wsValues[i];
        root.workspaces.values = wsValues;

        const previous = root.clients.values || [];
        root.clients.values = RyokuUi.Wm.windows.map(win => {
            const ws = wsById[String(win.workspace || "")] || root.workspaceRef(win.workspace);
            const tl = win.toplevel;
            const old = previous.find(c => c.address === String(win.id));
            return {
                address: String(win.id),
                class: win.appId,
                title: win.title,
                workspace: { id: ws.id, name: ws.name, identity: ws.identity ?? String(win.workspace || "") },
                monitor: String(win.output || ""),
                floating: win.floating === true,
                fullscreen: tl ? tl.fullscreen === true : false,
                hidden: tl ? tl.minimized === true : false,
                visible: undefined,
                mapped: true,
                at: [win.x || 0, win.y || 0],
                size: [win.width || 0, win.height || 0],
                xwayland: false,
                is_focused: RyokuUi.Wm.focusedWindow !== null && String(RyokuUi.Wm.focusedWindow.id) === String(win.id),
                focusHistoryID: win.focusOrder >= 0 ? win.focusOrder : (old ? old.focusHistoryID : 999999),
                toplevel: tl
            };
        });

        root.monitors.values = RyokuUi.Wm.outputs.filter(o => o.disabled !== true).map(o => {
            const active = wsById[String(o.activeWorkspace || "")] || null;
            const ref = active ? { id: active.id, name: active.name, identity: active.identity } : { id: 0, name: "", identity: "" };
            return {
                id: o.name,
                name: o.name,
                focused: o.name === RyokuUi.Wm.focusedOutput,
                width: o.width,
                height: o.height,
                refreshRate: 0,
                scale: o.scale || 1,
                x: o.x || 0,
                y: o.y || 0,
                overviewOpen: RyokuUi.Wm.overviewOpen,
                activeWorkspace: ref,
                visibleWorkspace: ref
            };
        });
        root.rawEvent({ service: "compositor", method: "state", data: null });
    }

    Timer {
        id: rebuildLater
        interval: 0
        onTriggered: root.rebuild()
    }

    Connections {
        target: RyokuUi.Wm
        function onWorkspacesChanged() { rebuildLater.restart(); }
        function onWindowsChanged() { rebuildLater.restart(); }
        function onOutputsChanged() { rebuildLater.restart(); }
        function onFocusedOutputChanged() { rebuildLater.restart(); }
        function onFocusedWindowChanged() { rebuildLater.restart(); }
    }

    // Deferred, so singletons that connect to clients/monitors on creation see the first frame.
    Component.onCompleted: rebuildLater.restart()

    function addressOf(text) {
        const match = String(text).match(/address:([^\s,]+)/);
        return match ? match[1] : String(text).trim();
    }

    function refuse(command, why) {
        console.error("0xta AxctlService: refused dispatch '" + command + "': " + why);
    }

    // Dispatcher strings Ambxst's QML sends, translated into Wm actions.
    function dispatch(command) {
        if (!command) return;
        const text = String(command).trim();
        const space = text.indexOf(" ");
        const action = space >= 0 ? text.substring(0, space) : text;
        const args = space >= 0 ? text.substring(space + 1).trim() : "";

        switch (action) {
        case "workspace": {
            const relative = args.match(/^r([+-]\d+)$/);
            if (relative) {
                RyokuUi.Wm.cycleWorkspace(Number(relative[1]));
                return;
            }
            const ws = root.workspaceByRef(args);
            RyokuUi.Wm.focusWorkspace(ws ? ws.identity : args);
            return;
        }
        case "focuswindow":
            RyokuUi.Wm.focusWindow(root.addressOf(args));
            return;
        case "closewindow":
            RyokuUi.Wm.closeWindow(root.addressOf(args));
            return;
        case "movetoworkspacesilent":
        case "movetoworkspace": {
            const parts = args.split(",");
            const ws = root.workspaceByRef(parts[0].trim());
            const target = ws ? ws.identity : parts[0].trim();
            const address = parts.length > 1 ? root.addressOf(parts[1]) : (root.focusedClient ? root.focusedClient.address : "");
            if (!address) {
                root.refuse(text, "no window to move");
                return;
            }
            RyokuUi.Wm.moveWindowToWorkspace(address, target);
            return;
        }
        case "movewindowpixel": {
            const match = args.match(/^exact\s+(-?[\d.]+)%\s+(-?[\d.]+)%\s*,\s*address:([^\s,]+)/);
            if (!match) {
                root.refuse(text, "only 'exact X% Y%, address:<id>' is supported");
                return;
            }
            if (RyokuUi.Wm.caps.windowFloat !== true) {
                root.refuse(text, "this compositor cannot place windows");
                return;
            }
            const client = root.clientByAddress(match[3]);
            const monitor = client ? root.monitorByName(client.monitor) : root.focusedMonitor;
            if (!client || !monitor) {
                root.refuse(text, "unknown window or output");
                return;
            }
            const x = monitor.width * Number(match[1]) / 100;
            const y = monitor.height * Number(match[2]) / 100;
            RyokuUi.Wm.placeWindow(client.address, x, y, client.size[0], client.size[1], monitor.name);
            return;
        }
        case "togglespecialworkspace":
            RyokuUi.Wm.toggleSpecialWorkspace(args);
            return;
        case "overview":
            RyokuUi.Wm.toggleOverview();
            return;
        default:
            root.refuse(text, "no Wm action matches; raw compositor commands are not run");
        }
    }
}
