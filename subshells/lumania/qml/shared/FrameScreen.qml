import QtQuick
import Ryoku.Ui.Singletons

// What the frame and its notches read about one output, from the Wm facade:
// whether a fullscreen window covers it, whether any window is open on it
// (notches tuck under the frame then), and whether it holds the focus.
QtObject {
  id: root

  property string screenName: ""

  readonly property bool fullscreen: root.screenName !== "" && Wm.outputHasFullscreen(root.screenName)

  readonly property bool hasOpenApps: {
    if (root.screenName === "") return false
    const all = Wm.workspaces || []
    for (let i = 0; i < all.length; i++) {
      const w = all[i]
      if (w.special) continue
      if (w.output && String(w.output) !== root.screenName) continue
      if (Number(w.windows || 0) > 0) return true
    }
    return false
  }

  readonly property bool isFocusedScreen: root.screenName === "" || Wm.focusedOutput === ""
    || String(Wm.focusedOutput) === root.screenName
}
