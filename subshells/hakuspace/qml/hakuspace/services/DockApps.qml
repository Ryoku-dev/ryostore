pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Ryoku
import "."
import "DockAppModel.js" as Model

// Ryoku adapter for upstream services/DockApps.qml. The app model, grouping and
// window activation are upstream's; launching goes through Ryoku's AppLaunch,
// icons through Ryoku's icon index, and closing an app asks its windows to close.
QtObject {
    id: root
    // Binding evaluation observes membership, app identity and per-window focus changes.
    readonly property var runningGroups: Model.group(ToplevelManager.toplevels.values, lookup)
    readonly property var renderedApps: Model.merge(TaskbarPins.pins, runningGroups, lookup)
    readonly property var entries: DesktopEntries.applications.values
    // Layer-shell clicks can clear activation before the click handler executes.
    property var focusedWindows: ({})
    onRunningGroupsChanged: {
        var focused = {}
        for (var app of runningGroups)
            focused[app.key] = app.windows.find(function(window) { return window.activated })
                || (app.windows.indexOf(focusedWindows[app.key]) >= 0 ? focusedWindows[app.key] : null)
        focusedWindows = focused
    }

    // Keep resolver policy separate from compositor workspace backends.
    function lookup(id) {
        if (!id) return null
        return Model.resolve(id, entries,
            function(candidate) { return DesktopEntries.byId(candidate) },
            function(candidate) { return DesktopEntries.heuristicLookup(candidate) })
    }
    // A user click supplies the seat context required by Toplevel.activate().
    function activate(app) {
        var window = Model.nextWindow(app.windows, focusedWindows[app.key])
        if (window) {
            focusedWindows[app.key] = window
            window.minimized = false
            window.activate()
        }
        else if (app.entry) RyokuBridge.launch(app.entry)
    }
    // Ryoku adapter: icons resolve through Ryoku's icon index (Icons.path), which
    // reloads with the theme, in place of upstream's dock_icon_watch.py stream.
    readonly property var iconSources: {
        var names = renderedApps.map(function(app) { return app.icon })
            .concat(["drive-removable-media", "user-trash", "application-x-executable"])
        var map = {}
        for (var name of names) if (name && map[name] === undefined) map[name] = Ryoku.Icons.path(name, "application-x-executable")
        return map
    }
    readonly property bool iconSourcesReady: true
    // Ryoku adapter: upstream's dock_app_ctl.py reports each app's RAM and ends its
    // process tree. Ryoku publishes no per-process list, so a close request goes to
    // the app's windows, after the same second-click confirmation.
    readonly property bool terminationBusy: false
    signal terminationFinished(string key, var result)

    function terminate(app, confirmedRoots) {
        if (!app.runningCount) return false
        var windows = app.windows.slice()
        if (windows.length !== confirmedRoots.length || windows.some(function(window, index) { return window !== confirmedRoots[index] })) {
            terminationFinished(app.key, {status: "confirmation", roots: windows,
                message: "Middle-click again to ask these windows to close.\nEsc to cancel."})
        } else {
            for (var window of windows) window.close()
            terminationFinished(app.key, {status: "terminated"})
        }
        return true
    }
}
