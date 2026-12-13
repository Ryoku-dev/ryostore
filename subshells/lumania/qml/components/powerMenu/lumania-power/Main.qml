pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Platform
import Ryoku.Ui.Singletons
import "../../.."
import "../../../power"
import "../../../shared"

// Lumania's power notch as the power menu. While it is selected the notch
// hangs from the top-left of every output, as it does on the Lumania frame:
// it tucks under the edge while windows are open and lifts on hover. Ryoku's
// power route (`ryoku-shell power`) calls show(mon), which raises the notch on
// that output and takes the keyboard until an action runs or Escape closes it.
// The actions go through SessionActions.
Scope {
  id: root

  property string openOutput: ""
  readonly property bool shown: root.openOutput !== ""

  function show(mon) {
    const name = String(mon || Wm.focusedOutput || "");
    root.openOutput = name !== "" ? name
      : (Quickshell.screens.length > 0 ? String(Quickshell.screens[0].name) : "");
  }
  function hide() { root.openOutput = ""; }
  function toggle(mon) {
    if (root.shown) root.hide();
    else root.show(mon);
  }
  function stateDump() {
    return ({ shown: root.shown, output: root.openOutput });
  }

  readonly property string fontFamily: Platform.Theme.designFont("Adwaita Sans, Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif")

  GlobalState { id: global }
  FrameConfig { id: cfg; settings: global.settings }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: win

      required property var modelData
      readonly property string screenName: win.modelData ? String(win.modelData.name) : ""
      readonly property bool forced: root.openOutput !== "" && root.openOutput === win.screenName

      FrameScreen { id: facts; screenName: win.screenName }

      screen: win.modelData
      visible: !facts.fullscreen || win.forced
      anchors {
        top: true
        left: true
        right: true
      }
      implicitHeight: Math.ceil(powerNotch.baseHeight + 8)
      color: "transparent"
      surfaceFormat.opaque: false
      WlrLayershell.namespace: "ryoku-lumania-power"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: win.forced ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Ignore

      mask: Region {
        Region { item: powerNotch.maskItem }
        Region { item: powerNotch.wakeItem }
      }

      PowerNotch {
        id: powerNotch
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.leftMargin: cfg.borderThickness + cfg.topLeftRadius
          + cfg.powerNotchLeftMargin
        frameConfig: cfg
        borderThickness: cfg.borderThickness
        notchColor: cfg.activeBorderColor
        textColor: cfg.activeTextColor
        mutedColor: cfg.mutedColor
        fontFamily: root.fontFamily
        hasOpenApps: facts.hasOpenApps
        forced: win.forced
        focus: win.forced
        Keys.onEscapePressed: root.hide()
        onActionRun: root.hide()
      }
    }
  }
}
