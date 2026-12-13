pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Platform
import Ryoku.Ui.Singletons
import "../../.."
import "../../../wallpaper"
import "../../../shared"

// Lumania's wallpaper filmstrip as the wallpaper picker. While it is selected
// the strip hangs from the bottom centre of every output, as it does on the
// Lumania frame, and opens on hover. Super+W (Ryogami's `ui` verb forwarding
// to `ryoku-shell wallpaper-picker`) calls toggle(mon), which opens it pinned
// on that output. A pick goes to Ryogami (`ryogami wallpaper set`); the strip
// never draws the wallpaper itself.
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
      readonly property bool opened: root.openOutput !== "" && root.openOutput === win.screenName

      FrameScreen { id: facts; screenName: win.screenName }

      screen: win.modelData
      visible: !facts.fullscreen || win.opened
      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }
      color: "transparent"
      surfaceFormat.opaque: false
      WlrLayershell.namespace: "ryoku-lumania-wallpaper"
      WlrLayershell.layer: WlrLayer.Overlay
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.keyboardFocus: (wallpaperStrip.isOpenEffective && (win.opened || facts.isFocusedScreen))
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

      mask: Region {
        Region { item: wallpaperStrip.maskItem }
        Region { item: wallpaperStrip.backdropItem }
        Region { item: wallpaperStrip.wakeItem }
      }

      WallpaperStrip {
        id: wallpaperStrip
        anchors.fill: parent
        frameConfig: cfg
        borderThickness: cfg.borderThickness
        notchColor: cfg.activeBorderColor
        textColor: cfg.activeTextColor
        mutedColor: cfg.mutedColor
        fontFamily: root.fontFamily
        hasOpenApps: facts.hasOpenApps
        isOpen: win.opened
        onOpenRequested: root.openOutput = win.screenName
        onCloseRequested: if (win.opened) root.hide()
      }

      Connections {
        target: facts
        function onFullscreenChanged() {
          if (facts.fullscreen && win.opened) root.hide();
        }
      }
    }
  }
}
