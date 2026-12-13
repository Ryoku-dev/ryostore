import QtQuick 6.11
import Quickshell.Io
import nomarchy.Commons
import nomarchy.Commons as Commons
import nomarchy.Ui

BarIndicator {
  id: root

  property bool granted: false
  property bool refreshPending: false

  active: granted
  activeText: ""
  activeTooltipText: I18n.t("bar.disablePasswordlessLogin")
  useActiveColor: true
  activeColor: Commons.Color.urgent
  revealWhenInactive: false

  function refresh() {
    if (!root.bar) return
    if (statusProc.running) {
      root.refreshPending = true
      return
    }
    root.refreshPending = false
    statusProc.running = true
  }

  onBarChanged: refresh()
  Component.onCompleted: refresh()

  // No polling: the indicators widget refreshes on demand.
  Connections {
    target: root.indicatorHost
    ignoreUnknownSignals: true
    function onRefreshRequested() { root.refresh() }
  }

  // Ryoku: passwordless login on Ryoku is the login screen's automatic sign-in,
  // which Ryoku's keyring status reports (upstream reads its own LUKS
  // auto-unlock state, a setup Ryoku does not ship).
  Process {
    id: statusProc
    command: ["sh", "-c", "ryoku keyring status --json 2>/dev/null | grep -Eq '\"autologin\"[[:space:]]*:[[:space:]]*true'"]
    onExited: function(exitCode, exitStatus) {
      root.granted = exitCode === 0 && exitStatus === 0
      if (root.refreshPending) Qt.callLater(root.refresh)
    }
  }

  // Ryoku: automatic sign-in is turned off in Ryoku's Sign-in & security page.
  onPressed: function() {
    if (!root.bar || !root.granted) return
    Util.execArgv(["ryoku-shell", "hub", "open", "sign-in"])
  }
}
