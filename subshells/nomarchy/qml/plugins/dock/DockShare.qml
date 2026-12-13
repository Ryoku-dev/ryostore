pragma Singleton
import QtQuick 6.11
import Quickshell
import nomarchy
import nomarchy.Commons

// Ryoku adapter: Ryoku makes one dock part per output, while Omarchy's dock is
// one service drawing a window on every screen. Each part registers its screen
// here, and a single Dock, with one app grid, one session order and one set of
// launches, serves them all. It reads the dock settings from the item's
// private shell.json, which omarchy-dock writes. Nothing here runs until a part
// registers, and everything is unloaded once the last one goes.
Singleton {
  id: share

  // Screens whose dock part Ryoku shows, and which of them the Stage Editor
  // is framing (screen name -> true).
  property var screens: []
  property var editing: ({})

  readonly property var dock: host.item ? host.item.dock : null
  readonly property string userConfigPath: Runtime.directory + "/shell.json"
  readonly property string defaultsPath: Runtime.itemPath === "" ? "" : Runtime.itemPath + "/data/config/omarchy/shell.json"

  function show(screen) {
    if (!screen || share.screens.indexOf(screen) >= 0) return
    share.screens = share.screens.concat([screen])
  }

  function hide(screen) {
    share.screens = share.screens.filter(function(other) { return other !== screen })
    if (screen && share.editing[screen.name]) share.setEditing(screen, false)
  }

  function setEditing(screen, on) {
    if (!screen) return
    var next = Object.assign({}, share.editing)
    if (on) next[screen.name] = true
    else delete next[screen.name]
    share.editing = next
  }

  // The layer surface the dock draws on a screen, for Ryoku's `surface`.
  function surfaceFor(screen) {
    return share.dock ? share.dock.windowFor(screen) : null
  }

  function parse(text) {
    var raw = String(text || "").trim()
    if (!raw) return null
    try {
      var parsed = JSON.parse(raw)
      return Util.isPlainObject(parsed) && parsed.version === 1 ? parsed : null
    } catch (e) {
      console.warn("nomarchy dock: shell.json parse failed:", e)
      return null
    }
  }

  Loader {
    id: host
    active: share.screens.length > 0 && Runtime.settingsReady && Runtime.itemPath !== "" && !!Runtime.appLibrary

    sourceComponent: Item {
      id: loaded
      readonly property alias dock: dock

      WatchedFile { id: userFile; path: share.userConfigPath }
      WatchedFile { id: defaultsFile; path: share.defaultsPath }

      // As the Host reads them: a valid user shell.json overrides the defaults
      // whole, otherwise the defaults stand.
      readonly property var defaultsConfig: share.parse(defaultsFile.text) || ({ version: 1 })
      readonly property var shellConfig: share.parse(userFile.text) || defaultsConfig

      Dock {
        id: dock
        screens: share.screens
        editing: share.editing
        shell: QtObject {
          readonly property var appLibrary: Runtime.appLibrary
          readonly property var shellConfig: loaded.shellConfig
          readonly property var defaultsConfig: loaded.defaultsConfig
          // The Nomarchy bar, while it is worn; its edge and popouts matter to
          // the dock as they do in Omarchy.
          readonly property var bar: Runtime.host ? Runtime.host.bar : null
        }
      }
    }
  }
}
