pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"

// The window manager, whichever it is. Nothing else in SparkFrost talks to a
// compositor: the bar, the panels and game mode ask this, and it asks one
// backend (services/wm/):
//
//   ryoku     inside Ryoku: Ryoku's neutral Wm, the same on every compositor
//             Ryoku runs (Hyprland, niri, Wayfire)
//   hyprland  on its own under Hyprland
//   niri      on its own under niri
//   sway      on its own under Sway or i3
//   kde       on its own under KDE Plasma: its virtual desktops, over D-Bus
//   other     anywhere else (COSMIC, labwc, mango, river, Wayfire):
//             ext-workspace, when the compositor has it
//
// Every workspace comes out the same: { id, index, name, output, active,
// focused, urgent, windows, apps }. `id` is only for actions; `index` is the
// number shown; `windows` is -1 where the compositor does not say.
//
// The Ryoku package carries none of the direct backends (tools/pack-subshell.py
// leaves them out), so Ryoku's check lets SparkFrost load on every compositor.
Singleton {
    id: root

    // A Ryoku without the neutral Wm (older or newer than this one): the
    // backends of the compositor itself, after a moment.
    property bool ryokuFailed: false
    readonly property bool ryoku: !ShellState.standalone && !root.ryokuFailed
    // Which compositor this is, on its own (wm/Detect.qml; the Ryoku package
    // has none, and falls back to the neutral protocols).
    readonly property string kind: root.ryoku ? "ryoku" : (detect.item?.kind ?? (root.ryokuFailed ? "other" : ""))
    readonly property var backend: loader.item
    // A Quickshell older than 0.3 has no ext-workspace: the names of windows
    // are all there is then.
    Timer {
        running: root.kind === "other" && !loader.item
        interval: 2000
        onTriggered: root.plain = !loader.item
    }
    property bool plain: false
    // Compositors that blur behind a plate when it asks (Frosted.qml).
    readonly property bool blurs: ["niri", "kde", "other"].includes(root.kind)

    LazyLoader {
        id: detect
        active: !root.ryoku
        // Named only when wanted: naming a file compiles it, and the Ryoku
        // package does not have this one.
        source: root.ryoku ? "" : Qt.resolvedUrl("wm/Detect.qml")
    }
    LazyLoader {
        id: loader
        active: root.kind !== ""
        source: Qt.resolvedUrl({
            ryoku: "wm/RyokuWm.qml",
            hyprland: "wm/HyprlandWm.qml",
            niri: "wm/NiriWm.qml",
            sway: "wm/SwayWm.qml",
            kde: "wm/KdeWm.qml"
        }[root.kind] ?? (root.plain ? "wm/PlainWm.qml" : "wm/GenericWm.qml"))
    }
    Timer {
        running: root.kind === "ryoku" && !loader.item
        interval: 3000
        onTriggered: {
            if (!loader.item) {
                // The package has no GenericWm.
                root.plain = true;
                root.ryokuFailed = true;
                console.warn("SparkFrost: Ryoku's Wm did not load; using the compositor's own backend");
            }
        }
    }

    readonly property var workspaces: root.backend?.workspaces ?? []
    // Numbered slots made on demand (Hyprland, Sway): the bar shows 1..n,
    // empty ones too. Otherwise (niri) only what the compositor keeps.
    readonly property bool fixed: root.backend?.fixed ?? false
    // Workspaces that belong to one output each (niri): each screen's bar
    // shows its own.
    readonly property bool perOutput: root.backend?.perOutput ?? false
    readonly property string focusedOutput: root.backend?.focusedOutput ?? ""
    readonly property string focusedTitle: root.backend?.focusedTitle ?? ""

    function workspacesOn(output) {
        if (!root.perOutput || !output)
            return root.workspaces;
        return root.workspaces.filter(w => w.output === output);
    }
    // The workspace shown on an output (or, failing that, the focused one).
    function activeOn(output) {
        const list = root.workspacesOn(output);
        for (const w of list)
            if (w.active && (!output || !w.output || w.output === output))
                return w;
        for (const w of list)
            if (w.focused)
                return w;
        for (const w of list)
            if (w.active)
                return w;
        return null;
    }
    function hasFullscreen(output) {
        const b = root.backend;
        return b && typeof b.hasFullscreen === "function" ? b.hasFullscreen(output) : false;
    }
    // A window really covers the whole output (a maximized one leaves the bar
    // in view, and some compositors count it above).
    function covers(output) {
        for (const t of ToplevelManager.toplevels?.values ?? [])
            if (t.fullscreen && t.screens.some(s => s?.name === output) && (t.activated || root.hasFullscreen(output)))
                return true;
        return false;
    }
    // The bar goes under the windows of an output with one full screen. It
    // asks for that itself: a compositor may keep a layer that appeared after
    // the window went full screen above it (Hyprland does).
    function barLayer(output) {
        return root.hasFullscreen(output) || root.covers(output) ? WlrLayer.Bottom : WlrLayer.Top;
    }
    // ws: a workspace from the list, or { index } for an empty numbered slot.
    function focusWorkspace(ws) {
        if (root.backend)
            root.backend.focusWorkspace(ws);
    }
    // Compositors step on the output in use. The wheel over another output's
    // bar steps through the workspaces that one has.
    function cycleWorkspace(delta, output) {
        if (!root.backend)
            return;
        if (output && root.backend.focusedOutput && output !== root.backend.focusedOutput) {
            const own = root.backend.workspaces.filter(w => w.output === output).sort((a, b) => a.index - b.index);
            const at = own.findIndex(w => w.active);
            const next = at < 0 ? null : own[at + (delta > 0 ? 1 : -1)];
            if (next)
                root.backend.focusWorkspace(next);
            return;
        }
        root.backend.cycleWorkspace(delta, output);
    }

    // ── Open windows, for the page that shows them all: { key, toplevel,
    // appId, title, workspace, width, height }. `workspace` is the id or the
    // name of one from the list, "" where the compositor does not say. A
    // function, so nothing follows every window's title while no one looks.
    function openWindows() {
        const b = root.backend;
        const own = typeof b?.openWindows === "function" ? b.openWindows() : null;
        if (own && own.length > 0)
            return own;
        return Array.from(ToplevelManager.toplevels?.values ?? []).filter(t => t && (t.title || t.appId)).map(t => ({
                    key: root.keyOf(t),
                    toplevel: t,
                    appId: t.appId || "",
                    title: t.title || "",
                    workspace: "",
                    width: 0,
                    height: 0
                }));
    }
    // Kept in an object, so that naming a window while a list of them is made
    // does not count as a change of that list.
    readonly property var named: ({
            seen: []
        })
    function keyOf(t) {
        let n = root.named.seen.findIndex(s => s?.t === t);
        if (n < 0) {
            const open = Array.from(ToplevelManager.toplevels?.values ?? []);
            const next = 1 + root.named.seen.reduce((a, s) => Math.max(a, s.n), 0);
            root.named.seen = root.named.seen.filter(s => open.includes(s.t)).concat([{
                        t: t,
                        n: next
                    }]);
            return "t" + next;
        }
        return "t" + root.named.seen[n].n;
    }
    function focusWindow(w) {
        if (typeof root.backend?.focusWindow === "function" && w.id !== undefined)
            root.backend.focusWindow(w);
        else
            w.toplevel?.activate();
    }
    readonly property bool moves: root.backend?.moves === true
    function moveWindow(w, ws) {
        if (root.moves && w?.id !== undefined)
            root.backend.moveWindow(w, ws);
    }
    readonly property bool manyScreens: Quickshell.screens.length > 1

    // Whether a program's next window can be placed, and doing it.
    readonly property bool places: root.backend?.places === true
    function place(names, workspace, floating) {
        if (root.places)
            root.backend.place(names, workspace, floating);
    }

    // Compositor effects off while a game plays, and back after. Only where
    // SparkFrost owns them (Hyprland on its own); inside Ryoku, Ryoku's game
    // mode does it on every compositor.
    function calm(on) {
        const b = root.backend;
        if (b && typeof b.calm === "function")
            b.calm(on);
    }

    // Shared with ShellState (which must not import services): the output in
    // focus, where a panel opened from a key opens.
    Binding {
        target: ShellState
        property: "focusedOutput"
        value: root.focusedOutput
    }
    // Whether every screen shows a window full screen (the bar is hidden).
    Binding {
        target: ShellState
        property: "covered"
        value: Quickshell.screens.length > 0 && Quickshell.screens.every(s => root.covers(s.name))
    }
    Binding {
        target: ShellState
        property: "coveredOutputs"
        value: Quickshell.screens.filter(s => root.covers(s.name) && !(ShellState.panelOpen && ShellState.panelScreen === s) && !(ShellState.settingsOpen && ShellState.settingsScreen === s)).map(s => s.name)
    }
    // And the command that names the wallpaper, where one is known.
    Binding {
        target: ShellState
        property: "wallpaperProbe"
        value: root.backend?.wallpaperProbe ?? ""
    }
}
