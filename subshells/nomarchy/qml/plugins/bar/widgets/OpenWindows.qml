import QtQuick 6.11
import Ryoku.Ui.Singletons

// Ryoku: the maker's window list over the Wm facade, for niri, Hyprland and
// Umbriel: the windows on the workspace the bar's screen shows. Those
// compositors minimize nothing, so none is ever listed as minimized.
QtObject {
  id: root

  property bool bringsBack: false
  // The bar's own window.
  property var window: null
  readonly property var output: Wm.outputByName(window && window.screen ? window.screen.name : Wm.focusedOutput)

  readonly property var windows: (output ? Wm.windowsOnWorkspace(output.activeWorkspace) : [])
    .filter(w => w.toplevel && !w.toplevel.parent)
    .map(w => ({ address: String(w.id), appId: w.appId, minimized: false, toplevel: w.toplevel }))

  function title(window) { return String(window.toplevel.title || window.appId) }
  function bringForward(window) { Wm.focusWindow(window.address) }
}
