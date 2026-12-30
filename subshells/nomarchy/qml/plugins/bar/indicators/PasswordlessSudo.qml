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
  activeText: "󰟵"
  activeTooltipText: I18n.t("bar.disablePasswordlessSudo")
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

  // Ryoku: Ryoku has no timed sudo grant (omarchy-sudo-passwordless), so the
  // warning reads the policy itself: sudo running a command non-interactively,
  // with any cached credentials ignored, means root needs no password.
  Process {
    id: statusProc
    command: ["sudo", "-kn", "true"]
    onExited: function(exitCode, exitStatus) {
      root.granted = exitCode === 0 && exitStatus === 0
      if (root.refreshPending) Qt.callLater(root.refresh)
    }
  }

  // Ryoku: a NOPASSWD rule is the system's, not a grant this shell can revoke;
  // an administrator changes it from Ryoku's Users page.
  onPressed: function() {
    if (!root.bar || !root.granted) return
    Util.execArgv(["ryoku-shell", "hub", "open", "users"])
  }
}
