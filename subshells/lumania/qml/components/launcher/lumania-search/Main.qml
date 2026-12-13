import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Platform
import "../../.." as Lumania
import "../../../search" as Search
import "../../../island" as Island

Scope {
  id: root
  property bool shown: false
  property string output: ""
  function show(mon) { output = mon || Platform.Wm.focusedOutput; shown = true }
  function hide() { shown = false }
  function toggle(mon) { if (shown) hide(); else show(mon) }
  function stateDump() { return JSON.stringify({ shown: shown, output: output }) }

  Lumania.GlobalState { id: state }
  Lumania.FrameConfig { id: config; settings: state.settings }

  PanelWindow {
    screen: Quickshell.screens.find(s => s.name === root.output) || Quickshell.screens[0]
    visible: root.shown
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    surfaceFormat.opaque: false
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ryoku-lumania-launcher"
    WlrLayershell.keyboardFocus: root.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    Search.BottomSearchNotch {
      anchors.fill: parent
      frameConfig: config
      isOpen: root.shown
      onCloseRequested: root.hide()
      onTimerRequested: (duration, label) => Island.TimerEngine.startTimer(duration, label)
    }
  }
}
