pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi
import "."
import "WindowNavigatorModel.js" as Model

// Ryoku adapter for upstream services/WindowNavigator.qml. Upstream reads
// Hyprland's toplevels and dispatches focus to Hyprland, so it only ran there.
// Here the windows, workspaces and focus come from Ryoku's Wm facade, which
// behaves the same on every compositor Ryoku supports, and a commit asks Wm to
// focus the window. Each Wm window carries its Wayland toplevel, so previews
// still capture it. Sessions, MRU order, the switcher and the overview are
// upstream's. Upstream's three Hyprland global shortcuts (appid "hakuspace":
// next, previous, commit) need Quickshell.Hyprland, so they are the item's IPC
// verbs instead (`hakuspace windowNext|windowPrevious|windowCommit`, in
// qml/components/shared/Utilities.qml; see data/KEYBINDINGS.md).
QtObject {
    id: root
    readonly property bool supported: RyokuUi.Wm.ready
    readonly property bool available: supported && !LockState.locked
        && ShellTransitionState.chromeEnabled && !ShellTransitionState.active
    readonly property var windows: supported ? normalize(RyokuUi.Wm.windows, RyokuUi.Wm.workspaces) : []
    readonly property string focusedAddress: supported && RyokuUi.Wm.focusedWindow ? String(RyokuUi.Wm.focusedWindow.id) : ""
    property var mruAddresses: []
    property bool active: false
    property string mode: "closed"
    property string screenName: ""
    property var sessionWindows: []
    property int selectedIndex: -1
    readonly property string selectedAddress: sessionWindows[selectedIndex] ? sessionWindows[selectedIndex].address : ""
    property string originAddress: ""
    property int previewGeneration: 0
    property string pendingAddress: ""

    // Upstream's entry shape from Wm rows instead of Hyprland toplevels.
    function normalize(list, workspaces) {
        var seen = Object.create(null)
        return (list || []).filter(function(window) {
            var address = String(window.id)
            if (window.id === undefined || window.id === null || seen[address]) return false
            seen[address] = true
            return true
        }).map(function(window) {
            var key = String(window.workspace || "")
            var workspace = (workspaces || []).find(function(ws) { return String(ws.id) === key || ws.name === key }) || null
            var desktop = DockApps.lookup(window.appId || "")
            var toplevel = window.toplevel || null
            return {key: "wm:" + window.id, address: String(window.id),
                title: window.title || (desktop ? desktop.name : window.appId) || "Window",
                appId: window.appId || "", desktopId: desktop ? desktop.id : "",
                appName: desktop ? desktop.name : window.appId || "Application",
                icon: desktop && desktop.icon ? desktop.icon : "application-x-executable",
                active: toplevel ? toplevel.activated : window.focusOrder === 0, urgent: false,
                minimized: toplevel ? toplevel.minimized : false,
                fullscreen: toplevel ? toplevel.fullscreen : false,
                workspaceId: key, workspaceName: workspace ? String(workspace.name) : key,
                special: workspace ? workspace.special === true : false,
                monitorName: window.output || "",
                waylandToplevel: toplevel, parent: toplevel ? toplevel.parent : null}
        })
    }

    onAvailableChanged: if (!available) cancel()
    onWindowsChanged: refresh()
    onFocusedAddressChanged: {
        mruAddresses = Model.mru(mruAddresses, windows, focusedAddress)
        if (active && mode === "switcher" && focusedAddress && focusedAddress !== originAddress) cancel()
    }

    function refresh() {
        mruAddresses = Model.mru(mruAddresses, windows, focusedAddress)
        if (!active) return
        var ordered = orderedWindows(mode === "overview")
        var updated = Model.reconcile(sessionWindows, ordered, mode === "overview", selectedAddress, selectedIndex)
        sessionWindows = updated.windows
        selectedIndex = updated.index
        if (!sessionWindows.length) cancel()
    }

    function orderedWindows(overview) {
        var focused = RyokuUi.Wm.focusedWorkspace
        return Model.ordered(windows, mruAddresses, overview, focused ? String(focused.id) : "", screenName)
    }

    // Assign one output, preferring the focused monitor over the active window.
    function ownerScreen() {
        var preferred = RyokuUi.Wm.focusedOutput
        var window = windows.find(function(entry) { return entry.address === focusedAddress })
        return Quickshell.screens.find(function(screen) { return screen.name === preferred })
            || Quickshell.screens.find(function(screen) { return window && screen.name === window.monitorName })
            || Quickshell.screens[0]
    }

    function open(requestedMode, delta) {
        if (!available || windows.length < (requestedMode === "switcher" ? 2 : 1)) return
        var screen = ownerScreen()
        if (!screen) return
        pendingAddress = ""
        screenName = screen.name
        originAddress = focusedAddress || mruAddresses[0] || ""
        mruAddresses = Model.mru(mruAddresses, windows, originAddress)
        sessionWindows = orderedWindows(requestedMode === "overview")
        selectedIndex = Math.max(0, sessionWindows.findIndex(function(entry) { return entry.address === originAddress }))
        if (requestedMode === "switcher") selectedIndex = Model.cycle(selectedIndex, delta, sessionWindows.length)
        mode = requestedMode
        previewGeneration++
        UiState.activePanel = "windowNavigator"
        active = true
    }

    function step(delta) {
        if (!active) open("switcher", delta)
        else selectedIndex = Model.cycle(selectedIndex, delta, sessionWindows.length)
    }

    function select(index) {
        if (active && index >= 0 && index < sessionWindows.length) selectedIndex = index
    }

    function commit() {
        if (!active) return
        var address = selectedAddress
        cancel()
        pendingAddress = address
    }

    // Focus once the navigator released its exclusive layer.
    function activatePending() {
        if (!available || active || !pendingAddress) return
        var address = pendingAddress
        pendingAddress = ""
        var entry = windows.find(function(window) { return window.address === address })
        if (!entry) return
        if (entry.waylandToplevel && entry.minimized) entry.waylandToplevel.minimized = false
        RyokuUi.Wm.focusWindow(address)
    }

    function commitSwitcher() { if (active && mode === "switcher") commit() }

    function cancel() {
        active = false
        pendingAddress = ""
        mode = "closed"
        if (UiState.activePanel === "windowNavigator") UiState.activePanel = ""
    }

    function finishClose(outputName) {
        if (active || screenName !== outputName) return
        sessionWindows = []
        selectedIndex = -1
        originAddress = ""
        screenName = ""
    }

    function overviewToggle() {
        if (active && mode === "overview") cancel()
        else open("overview", 0)
    }

    function status() {
        return JSON.stringify({supported: supported, active: active, mode: mode, screenName: screenName,
            windowCount: active ? sessionWindows.length : windows.length,
            selectedIndex: active ? selectedIndex : -1, selectedAddress: active ? selectedAddress : "",
            originAddress: active ? originAddress : ""})
    }

    property Connections panelChanges: Connections {
        target: UiState
        function onActivePanelChanged() {
            if (root.active && UiState.activePanel !== "windowNavigator"
                || root.pendingAddress && UiState.activePanel && UiState.activePanel !== "windowNavigator") root.cancel()
        }
    }
    property Connections outputChanges: Connections {
        target: Quickshell
        function onScreensChanged() {
            if (root.screenName && !Quickshell.screens.some(function(screen) { return screen.name === root.screenName })) {
                root.cancel()
                root.finishClose(root.screenName)
            }
        }
    }
    Component.onCompleted: refresh()
}
