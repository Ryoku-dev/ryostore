import QtQuick 6.11
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import shell.services as Ryoku
import "BatteryModel.js" as BatteryModel

Item {
  id: root

  property var shell: null
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property string pendingPowerSource: ""
  readonly property string activePowerProfile: Ryoku.PowerProfiles.profile
  readonly property bool powerSaverOnBattery: UPower.onBattery && activePowerProfile === "power-saver"
  // Ryoku: the power panel's hooks. Ryoku's profile service updates on its own,
  // and there is no charge limit to watch.
  readonly property int chargeLimitSignals: 0
  function refreshPowerProfile() {}

  readonly property string stateDir: {
    var stateHome = Quickshell.env("XDG_STATE_HOME")
    if (!stateHome) stateHome = Quickshell.env("HOME") + "/.local/state"
    return stateHome + "/ryoku/subshells/nomarchy/battery"
  }

  // Hourly screen-on, plugged-in and battery level tallies for the power
  // panel's last 24 hours (BatteryModel.recordUsage). Tallied in memory on the
  // battery check below and saved when the hour, the power source or the
  // screen changes or the clock jumps, so the disk is written a few times an
  // hour at most.
  // Ryoku: the screen state is Ryoku's presence (locked or displays powered
  // off reads as off) instead of omarchy-brightness-display's report.
  property var usage: ({})
  property var usageHeld: null
  property var usageSaved: null
  readonly property bool screenOn: !Ryoku.Presence.dark
  onScreenOnChanged: recordUsage(true)

  FileView {
    id: usageFile
    path: root.stateDir + "/usage.json"
    blockLoading: true
    atomicWrites: true
    printErrors: false
  }

  FileView {
    id: uptimeFile
    path: "/proc/uptime"
    printErrors: false
    preload: false
    blockAllReads: true
  }

  function recordUsage(save) {
    if (BatteryModel.batteryPercentage(UPower.displayDevice) < 0) return
    var level = Math.round(UPower.displayDevice.percentage * 1000) / 10
    if (!usageHeld) usage = BatteryModel.parseUsage(usageFile.text())

    uptimeFile.reload()
    var now = { at: Math.floor(Date.now() / 1000), boot: BatteryModel.parseUptime(uptimeFile.text()), plugged: !UPower.onBattery, screenOn: screenOn, level: level }
    var record = BatteryModel.recordUsage(usage, usageHeld, now, 90, usageSaved, save)
    usage = record.history
    usageHeld = now
    if (record.persist) {
      usageSaved = now
      usageFile.setText(JSON.stringify(usage) + "\n")
    }
  }

  function applyPowerProfile() {
    pendingPowerSource = UPower.onBattery ? "battery" : "ac"
    if (!powerProfileProcess.running) runPendingPowerProfile()
  }

  function runPendingPowerProfile() {
    powerProfileProcess.command = ["omarchy-powerprofiles-set", pendingPowerSource]
    pendingPowerSource = ""
    powerProfileProcess.running = true
  }

  Process {
    id: powerProfileProcess
    onExited: if (root.pendingPowerSource !== "") root.runPendingPowerProfile()
  }

  // Ryoku: the low-battery warning is Ryoku's (BatteryAlerts), so this tick
  // only keeps the usage tallies. It runs while a battery is present, as
  // upstream's 30 s battery check does.
  Timer {
    interval: 30000
    running: UPower.displayDevice && UPower.displayDevice.isPresent
    repeat: true
    triggeredOnStart: true
    onTriggered: root.recordUsage(false)
  }

  Connections {
    target: UPower
    function onOnBatteryChanged() {
      root.recordUsage(true)
      root.applyPowerProfile()
    }
  }

  Connections {
    target: UPower.displayDevice
    function onPercentageChanged() { root.recordUsage(false) }
  }

  // Ryoku: the item's state folder may not exist yet on a fresh install.
  Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.stateDir])
  Component.onDestruction: root.recordUsage(true)
}
