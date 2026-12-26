import QtQuick 6.11
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import nomarchy.Commons
import "DockModel.js" as DockModel

// An app dock: pinned apps, running apps, and a grid of every app. A floating
// workspace has no tiles to hand the apps out, so the dock is a place to find
// them there. Tiled workspaces get it too, unless turned off. It stays out
// on an empty workspace and hides once there is a window, and it is where
// minimized windows wait.
Item {
  id: root

  property var shell: null
  property var manifest: null
  // Ryoku: the screens to draw on, which are the screens of Ryoku's dock parts
  // (every screen when loaded as a plain service), and the ones the Stage
  // Editor frames, where the dock stays out and drawn.
  property var screens: Quickshell.screens
  property var editing: ({})

  function stageEditing(screen) {
    return !!screen && root.editing[screen.name] === true
  }

  // Ryoku: the bar's edge, which the dock keeps off. The Nomarchy bar says so
  // itself while it is worn (a hidden one holds none); otherwise Ryoku's bar.
  readonly property string barEdge: shell && shell.bar
    ? (!shell.bar.barHidden ? String(shell.bar.position || "top") : "")
    : String(Ryoku.Shells.activeBarEdge || "")

  readonly property var appLibrary: shell ? shell.appLibrary : null
  readonly property var dockConfig: shell && shell.shellConfig && shell.shellConfig.dock ? shell.shellConfig.dock : ({})
  readonly property var defaultDockConfig: shell && shell.defaultsConfig && shell.defaultsConfig.dock ? shell.defaultsConfig.dock : ({})
  readonly property string position: DockModel.normalizePosition(dockConfig.position)
  readonly property bool vertical: DockModel.isVertical(position)
  readonly property string visibility: DockModel.normalizeVisibility(dockConfig.visibility, dockConfig.autohide)
  // Auto unless set to glassy or none, or turned on or off as the
  // backdrop it used to be.
  readonly property string background: dockConfig.background || (dockConfig.backdrop === false ? "none" : dockConfig.backdrop === true ? "glassy" : "auto")
  // Hyprland blurs behind the dock only while its toggle follows a dock that is
  // turned on and may show its shelf, so whatever wrote shell.json, the shell
  // brings it along, from its first start onwards.
  readonly property bool blurred: background !== "none" && visibility !== "off"
  onBlurredChanged: Util.execDetached("omarchy-dock sync-glass")

  // A dock being dragged by its apps button: the screen it is on, the edge it
  // would land on, and its size, for the outline that previews the move.
  property var moveScreen: null
  property string moveEdge: ""
  property real moveLength: 0
  property real moveThickness: 0

  // The dock's order for the session, as desktop ids, set when the user moves
  // an app: a drag moves it, and keeping it in the dock puts it at the end. An
  // app the order does not know yet goes at the end. Pins are saved in this
  // order.
  property var order: []

  // The app list is read here so pins resolve again once the entries load.
  function savedPins() {
    var appsRevision = DesktopEntries.applications.values.length
    return DockModel.pinnedIds(dockConfig, defaultDockConfig, function(id) { return !!DesktopEntries.byId(id) })
  }

  // A reorder shows at once rather than when the saved config comes back.
  // Pins saved from outside the dock in another order, such as a reset to the
  // defaults, take over from the session's order.
  property var pendingPins: null
  onDockConfigChanged: {
    if (!pendingPins && !DockModel.orderKeepsPins(order, savedPins())) order = []
    pendingPins = null
  }

  // Entries that can claim a terminal app's window: those run in a terminal,
  // and those that hand the terminal an app id of their own.
  readonly property var terminalEntries: {
    var values = DesktopEntries.applications.values
    var out = []
    for (var i = 0; i < values.length; i++) {
      var entry = values[i]
      if (entry.runInTerminal || String(entry.execString || "").indexOf("--app-id=") >= 0)
        out.push({ id: entry.id, execString: entry.execString, command: entry.command, runInTerminal: entry.runInTerminal })
    }
    return out
  }

  // Entries that name a web app's window, which can claim that app's other
  // windows.
  readonly property var webAppEntries: {
    var values = DesktopEntries.applications.values
    var out = []
    for (var i = 0; i < values.length; i++) {
      var entry = values[i]
      if (String(entry.startupClass || "").indexOf("chrome-") === 0)
        out.push({ id: entry.id, startupClass: entry.startupClass })
    }
    return out
  }

  function entryForAppId(appId) {
    var entry = DesktopEntries.heuristicLookup(appId)
    if (entry) return entry
    var id = DockModel.claimingEntryId(appId, root.terminalEntries) || DockModel.webAppEntryId(appId, root.webAppEntries)
    return id ? DesktopEntries.byId(id) : null
  }

  // A pinned app that is not installed has nothing to launch, so it is left
  // out until it is. Windows are matched to the desktop entry that claims them.
  readonly property var items: {
    var appsRevision = DesktopEntries.applications.values.length
    var pinned = (root.pendingPins || root.savedPins()).filter(function(id) {
      return !!DesktopEntries.byId(id)
    })

    // Ryoku: windows come from the Wm facade, each carrying the window
    // manager's id, its workspace's key and its foreign-toplevel handle.
    var windows = []
    var list = Wm.windows || []
    for (var i = 0; i < list.length; i++) {
      var window = list[i]
      var toplevel = window.toplevel
      var appId = String(window.appId || (toplevel ? toplevel.appId : "") || "")
      if (!appId) continue
      var workspaceKey = String(window.workspace || "")
      var workspace = workspaceKey ? (Wm.workspaceById(workspaceKey) || Wm.workspaceByName(workspaceKey)) : null
      // A special workspace may be named with or without its "special:" mark.
      var workspaceName = workspace ? String(workspace.name || "") : ""
      if (workspace && workspace.special === true && workspaceName.indexOf("special:") !== 0) workspaceName = "special:" + workspaceName
      var minimized = !!workspace && DockModel.isMinimizedWorkspace(workspaceName)
      // A dialog belongs to its parent's window and has no place of its own,
      // unless it is minimized: the dock is then the only way back to it.
      if (toplevel && toplevel.parent && !minimized) continue
      var entry = root.entryForAppId(appId)
      windows.push({
        key: entry ? DockModel.standInKey(entry.id, entry.categories, pinned) : appId,
        hasEntry: !!entry && !entry.noDisplay,
        workspaceId: workspace ? String(workspace.id) : workspaceKey,
        // A window manager without workspaces has only regular ones.
        regularWorkspace: workspace ? workspace.special !== true : Wm.caps.workspaces !== true,
        minimized: minimized,
        id: String(window.id || ""),
        toplevel: toplevel
      })
    }

    return DockModel.orderItems(DockModel.buildItems(pinned, windows), root.order)
  }

  readonly property var itemsByKey: {
    var byKey = {}
    for (var i = 0; i < root.items.length; i++) byKey[root.items[i].key] = root.items[i]
    return byKey
  }

  function itemFor(key) {
    return root.itemsByKey[key] || null
  }

  // The dock's slots follow this model rather than the items list itself, so
  // a slot survives a window opening or closing instead of being rebuilt
  // under the pointer, and a reorder moves slots rather than replacing them.
  property alias itemModel: itemModel

  ListModel { id: itemModel }

  onItemsChanged: syncItemModel()

  function shownKeys() {
    return root.items.map(function(item) { return item.key })
  }

  function syncItemModel() {
    var keys = root.items.map(function(item) { return item.key })
    for (var i = 0; i < keys.length; i++) {
      if (i < itemModel.count && itemModel.get(i).key === keys[i]) continue
      var found = -1
      for (var j = i + 1; j < itemModel.count; j++) {
        if (itemModel.get(j).key === keys[i]) { found = j; break }
      }
      if (found >= 0) itemModel.move(found, i, 1)
      else itemModel.insert(i, { key: keys[i] })
    }
    if (itemModel.count > keys.length) itemModel.remove(keys.length, itemModel.count - keys.length)
    root.settleLaunches()
  }

  // An app launched from the dock pulses its dot until a new window of it
  // shows up, a bar panel opens, or ten seconds pass.
  property var launches: ({})
  readonly property int launchTimeout: 10000

  function isLaunching(key) {
    return root.launches[key] !== undefined
  }

  function settleLaunches() {
    var next = {}
    var changed = false
    var now = Date.now()
    for (var key in root.launches) {
      var launch = root.launches[key]
      var item = root.itemsByKey[key]
      var windows = item ? item.windows.length : 0
      if (windows > launch.windows || now - launch.at > root.launchTimeout) changed = true
      else next[key] = launch
    }
    if (changed) root.launches = next
  }

  Timer {
    interval: 1000
    repeat: true
    running: Object.keys(root.launches).length > 0
    onTriggered: root.settleLaunches()
  }

  Connections {
    target: root.shell ? root.shell.bar : null
    ignoreUnknownSignals: true
    function onActivePopoutChanged() {
      if (root.shell.bar.activePopout && Object.keys(root.launches).length > 0) root.launches = ({})
    }
  }

  function entryFor(item) {
    return item ? DesktopEntries.byId(item.key) : null
  }

  function iconFor(item) {
    var entry = entryFor(item)
    var candidates = DockModel.iconCandidates(entry ? entry.icon : "", item ? item.key : "")
    if (root.appLibrary) return root.appLibrary.iconSource(candidates)
    for (var i = 0; i < candidates.length; i++) {
      var themed = Quickshell.iconPath(candidates[i], true)
      if (themed.length > 0) return themed
    }
    return Quickshell.iconPath("application-x-executable", true)
  }

  function launch(item) {
    var entry = entryFor(item)
    if (!entry) return
    var next = Object.assign({}, root.launches)
    next[item.key] = { at: Date.now(), windows: item.windows.length }
    root.launches = next
    root.launchEntry(entry)
  }

  function launchEntry(entry) {
    if (entry && root.appLibrary) root.appLibrary.launch(entry.id, entry.name)
  }

  // Ryoku: the workspace in front of the user, by the window manager's key.
  function focusedWorkspaceId() {
    return Wm.focusedWorkspace ? String(Wm.focusedWorkspace.id) : ""
  }

  function activate(item) {
    if (!item) return
    var workspaceId = root.focusedWorkspaceId()
    var mode = root.appLibrary ? root.appLibrary.dockClickMode(item.key) : ""
    var index = DockModel.pickClickWindow(mode, item.windows.map(function(window) {
      return { workspaceId: window.workspaceId, minimized: window.minimized, activated: !!window.toplevel && window.toplevel.activated }
    }), workspaceId)
    if (index < 0) {
      root.launch(item)
      return
    }
    root.bringForward(item.windows[index])
  }

  // A window the dock brings forward lands on top of the others, focused; a
  // minimized one first comes back to the workspace in front of the user.
  // Ryoku: through the window manager's own actions. Focusing raises the
  // window; the restored one animates in as the compositor animates any move,
  // since Ryoku has no per-window animation switch.
  function bringForward(window) {
    if (!window.id) {
      if (window.toplevel) window.toplevel.activate()
      return
    }
    if (window.minimized) {
      var workspace = root.focusedWorkspaceId()
      if (!workspace || Wm.caps.workspaces !== true) return
      Wm.moveWindowToWorkspace(window.id, workspace)
    }
    Wm.focusWindow(window.id)
  }

  function quit(item) {
    if (!item) return
    var windows = item.windows.slice()
    for (var i = 0; i < windows.length; i++) {
      if (windows[i].toplevel) windows[i].toplevel.close()
      else if (windows[i].id) Wm.closeWindow(windows[i].id)
    }
  }

  function openApps(search) {
    if (root.shell) root.shell.hide("omarchy.menu")
    appGrid.open(search)
  }

  function closeApps() {
    if (appGrid.opened) appGrid.close()
  }

  function closeApps() {
    if (appGrid.opened) appGrid.close()
  }

  readonly property var pinnedKeys: root.pendingPins || root.savedPins()

  function isPinned(key) {
    return root.pinnedKeys.indexOf(key) >= 0
  }

  // Moves an app to a slot in the dock's order, pinning it there; the pins are
  // saved in the new order. The index counts the slots once the app has left
  // its own.
  function placeAt(key, index) {
    if (!key) return
    root.order = DockModel.orderWithKeyAt(root.shownKeys(), key, index)
    var pinned = {}
    root.pinnedKeys.forEach(function(other) { pinned[other] = true })
    pinned[key] = true
    root.savePins(DockModel.pinsInOrder(root.order, pinned, root.pinnedKeys))
  }

  // A reorder shows at once; the saved config catches up after.
  function savePins(pins) {
    root.pendingPins = pins
    Util.execDetached("omarchy-dock pinned " + pins.map(function(id) { return Util.shellQuote(id) }).join(" "))
  }

  function moveItem(fromIndex, toIndex) {
    if (fromIndex !== toIndex) root.placeAt(root.shownKeys()[fromIndex], toIndex)
  }

  // An app dropped before the slot at index, counted as the slots stand.
  function pinAt(key, index) {
    var from = root.shownKeys().indexOf(key)
    root.placeAt(key, from >= 0 && from < index ? index - 1 : index)
  }

  // Keeping an app in the dock puts it at the end; taking one out leaves it in
  // its slot while it still runs.
  function setPinned(key, pinned) {
    if (!key) return
    if (pinned) {
      root.placeAt(key, root.shownKeys().length)
    } else {
      root.pendingPins = root.pinnedKeys.filter(function(other) { return other !== key })
      Util.execDetached("omarchy-dock unpin " + Util.shellQuote(key))
    }
  }

  // Ryoku: each workspace's layout comes with the window manager's workspace
  // list, so there is nothing to read in or refresh. Floating is Omarchy's own
  // workspace mode, which no Ryoku window manager reports.
  function layoutOf(workspaceId) {
    var workspace = workspaceId !== "" ? (Wm.workspaceById(workspaceId) || Wm.workspaceByName(workspaceId)) : null
    return workspace ? String(workspace.layout || "") : ""
  }

  function isFloating(workspaceId) {
    return root.layoutOf(workspaceId) === "floating"
  }

  function refresh() {
    root.syncItemModel()
  }

  Component.onCompleted: {
    refresh()
  }

  ShellIpc {
    target: "omarchy.dock"

    // The layout commands call this after changing a workspace's mode.
    function refresh(): void { root.refresh() }
    function apps(): void { appGrid.opened ? appGrid.close() : root.openApps() }
  }

  // Ryoku: the dock window on a screen, which Ryoku's dock part exposes as its
  // surface.
  readonly property var windows: docks.instances

  function windowFor(screen) {
    var windows = root.windows
    for (var i = 0; i < windows.length; i++) {
      if (windows[i].screen === screen) return windows[i]
    }
    return null
  }

  // Ryoku: where the space other surfaces leave free lies on a screen, in its
  // coordinates. The window manager does not report the space the bar and
  // other surfaces reserve, so the move preview, laid out in that free space,
  // gives its size, and the bar's edge says on which side the rest lies; any
  // other reserved space is taken as even on both sides. Until the preview is
  // laid out, the whole screen stands in.
  readonly property var probeScreen: appGrid.opened ? appGrid.screen : null

  function workAreaFor(screen) {
    if (!screen) return Qt.rect(0, 0, 0, 0)
    var width = screen.width
    var height = screen.height
    var previews = movePreviews.instances
    for (var i = 0; i < previews.length; i++) {
      var preview = previews[i]
      if (preview.showOn === screen && preview.visible && preview.width > 1 && preview.height > 1) {
        width = Math.min(width, preview.width)
        height = Math.min(height, preview.height)
      }
    }
    var spareX = screen.width - width
    var spareY = screen.height - height
    var x = root.barEdge === "left" ? spareX : root.barEdge === "right" ? 0 : Math.round(spareX / 2)
    var y = root.barEdge === "top" ? spareY : root.barEdge === "bottom" ? 0 : Math.round(spareY / 2)
    return Qt.rect(x, y, width, height)
  }

  // An app dragged out of the app grid: the grid holds the pointer and
  // reports where it is, and the dock on that screen shows where it would land.
  function dockOn(screen) {
    return root.windowFor(screen)
  }

  function moveExternalDrag(screen, x, y) {
    var windows = docks.instances
    for (var i = 0; i < windows.length; i++) {
      if (windows[i].screen === screen) windows[i].moveExternalDrag(x, y)
      else windows[i].endExternalDrag()
    }
  }

  function dropExternalDrag(screen, x, y, key) {
    var target = root.dockOn(screen)
    if (target) target.dropExternalDrag(x, y, key)
    root.endExternalDrag()
  }

  function endExternalDrag() {
    var windows = docks.instances
    for (var i = 0; i < windows.length; i++) windows[i].endExternalDrag()
  }

  Variants {
    id: docks
    model: root.screens

    delegate: Component {
      DockWindow {
        required property var modelData

        screen: modelData
        dock: root
      }
    }
  }

  Variants {
    id: movePreviews
    model: root.screens

    delegate: Component {
      DockMovePreview {
        required property var modelData

        screen: modelData
        showOn: modelData
        dock: root
      }
    }
  }

  AppGrid {
    id: appGrid
    appLibrary: root.appLibrary
    dock: root
  }
}
