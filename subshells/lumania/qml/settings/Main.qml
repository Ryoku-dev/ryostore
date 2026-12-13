import QtQuick
import Quickshell
import shell.services as Ryoku
import ".." as Lumania

Scope {
  id: root
  property bool shown: false
  property string monitor: ""

  function show(mon) {
    monitor = mon ? String(mon) : Ryoku.Wm.focusedOutput
    shown = true
  }
  function hide() { shown = false }
  function toggle(mon) { if (shown) hide(); else show(mon) }
  function stateDump() { return JSON.stringify({ shown: shown, monitor: monitor }) }

  LazyLoader {
    active: root.shown
    Scope {
      Lumania.GlobalState { id: state }
      Lumania.FrameConfig { id: config; settings: state.settings }
      FloatingWindow {
        id: window
        title: "Lumania Settings"
        implicitWidth: 412
        implicitHeight: panel.implicitHeight + 40
        color: Ryoku.Theme.surface
        visible: true
        onVisibleChanged: if (!visible) root.hide()

        SettingsPanel {
          id: panel
          anchors.fill: parent
          anchors.margins: 20
          settings: state
          frameConfig: config
          onCloseRequested: root.hide()
        }
      }
    }
  }
}
