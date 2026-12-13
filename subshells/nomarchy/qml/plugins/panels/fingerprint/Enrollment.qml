import QtQuick 6.11
import Quickshell
import Quickshell.Io
import "EnrollmentModel.js" as Model

// The state of one fingerprint registration, driven by
// omarchy-setup-security-fingerprint-enroll. The view only reads this: which
// step, how many touches are in, and how it ended.
// Ryoku: the helper runs as the user and asks for each privileged step
// through Ryoku's host seams (see the helper), stepping aside with an `auth`
// event while a prompt is up.
Item {
  id: root
  visible: false

  // Drives the same events from a timer, touching neither root nor the reader.
  property bool demo: false
  // With demo: fail at the package install, to look at how a failure opens.
  property bool demoFails: false

  // Ryoku: upstream labels its own polkit prompt with a reason and runs a
  // packaged root helper under an installed policy; Ryoku's polkit agent
  // labels the host seams' prompts itself, so neither is needed here.
  readonly property string helper: "omarchy-setup-security-fingerprint-enroll"
  // Everything the last run's commands said, for a failure that takes more
  // than a line to explain.
  readonly property string logPath: Quickshell.env("HOME") + "/.local/state/omarchy/fingerprint.log"

  // What the reader has, read each time a registration begins.
  property string scanType: ""
  property var enrolled: []
  property var pendingEnrolled: []
  readonly property bool allEnrolled: enrolled.length >= Model.FINGERS.length

  // idle | auth | setup | enroll | verify | secure | done | failed | full
  // (full: the reader already holds all ten fingers)
  property string phase: "idle"
  property string finger: ""
  property int stage: 0
  property int stages: 0
  property string hint: ""
  property string failure: ""
  // Set when the authorization prompt was dismissed, until the next run.
  property bool dismissed: false
  property bool cancelling: false
  property bool pendingStart: false
  // A registration asked for while the last run's helper was still stopping.
  property bool pendingBegin: false

  readonly property bool busy: ["auth", "setup", "enroll", "verify", "secure"].indexOf(phase) !== -1
  readonly property real progress: Model.progress(phase, stage, stages)
  // "line", "terminal" or "log" once a run has failed: see the model.
  readonly property string failureKind: phase === "failed" ? Model.failureKind(failure) : ""

  // Registers the next free finger: reads what the reader holds, then starts.
  function begin() {
    if (busy) return
    // A cancelled helper that pkexec made root ends in its own time, and a
    // status read being stopped has lines still in the pipe: begin once
    // either has gone.
    if (run.running || statusProc.running) {
      pendingBegin = true
      return
    }
    pendingBegin = false
    phase = "idle"
    stage = 0
    stages = 0
    hint = ""
    failure = ""
    dismissed = false
    pendingStart = true
    pendingEnrolled = []
    statusProc.running = true
  }

  function ready() {
    if (!pendingStart) return
    pendingStart = false
    enrolled = pendingEnrolled
    start()
  }

  function start() {
    if (run.running) return
    finger = Model.suggestFinger(enrolled)
    if (finger === "") {
      phase = "full"
      return
    }
    cancelling = false
    phase = demo ? "setup" : "auth"
    // The helper's stderr is the log of this run.
    // Ryoku: the real run is the user's too; it asks for authorization step by
    // step through Ryoku's host seams instead of being pkexec'd as a whole.
    run.command = ["bash", "-c", 'mkdir -p "${0%/*}"; exec "$@" 2>"$0"',
      logPath, helper, demo ? (demoFails ? "demo-fail" : "demo") : "enroll", finger]
    run.running = true
  }

  function cancel() {
    if (run.running) {
      cancelling = true
      // The line reaches a helper pkexec has made root; the signal reaches
      // pkexec itself while it still waits for authorization.
      run.write("cancel\n")
      run.running = false
    }
    stopped.stop()
    pendingStart = false
    pendingBegin = false
    statusProc.running = false
    phase = "idle"
    hint = ""
  }

  function fail(code) {
    // The first reason is the one that counts.
    if (phase === "done" || phase === "failed") return
    failure = code
    phase = "failed"
  }

  function handle(line) {
    if (cancelling) return
    var event = Model.parseEvent(line)
    if (!event) return
    switch (event.kind) {
    case "step":
      phase = event.value === "packages" || event.value === "sensor" ? "setup" : event.value
      hint = ""
      break
    // Ryoku: an authorization prompt is up; the window steps aside for it.
    case "auth":
      phase = "auth"
      hint = ""
      break
    case "scan":
      scanType = event.value
      break
    case "stages":
      stages = event.value
      break
    case "stage":
      stage = event.value
      hint = ""
      break
    case "retry":
      hint = event.value
      break
    case "enrolled":
    case "matched":
      hint = ""
      break
    case "done":
      phase = "done"
      break
    case "fail":
      stopped.stop()
      fail(event.value)
      break
    }
  }

  Process {
    id: run
    stdinEnabled: true
    stdout: SplitParser { onRead: function(line) { root.handle(line) } }
    onExited: function(exitCode) {
      if (root.cancelling) {
        root.cancelling = false
        if (root.pendingBegin) root.begin()
        return
      }
      if (exitCode === 0 || root.phase === "done" || root.phase === "failed") return
      // pkexec: 126 is a dismissed prompt, 127 a refused one.
      if (exitCode === 126 && root.phase === "auth") {
        root.phase = "idle"
        root.dismissed = true
      } else if (exitCode === 127 && root.phase === "auth") {
        root.fail("denied")
      } else {
        stopped.restart()
      }
    }
  }

  // The exit can beat the helper's last line through the pipe. Give the
  // reason it printed a moment to land before calling the stop unexplained,
  // since that opens the log and closes the panel.
  Timer {
    id: stopped
    interval: 400
    onTriggered: root.fail("stopped")
  }

  Process {
    id: statusProc
    command: [root.helper, "status"]
    stdout: SplitParser {
      onRead: function(line) {
        var event = Model.parseEvent(line)
        if (!event || !root.pendingStart) return
        if (event.kind === "scan") root.scanType = event.value
        else if (event.kind === "finger") root.pendingEnrolled = root.pendingEnrolled.concat([event.value])
        else if (event.kind === "ready") root.ready()
      }
    }
    // A status that never said ready (the helper is missing, say) still goes
    // on to the run, whose own failure is the one worth reporting.
    onExited: {
      if (root.pendingBegin) root.begin()
      else root.ready()
    }
  }
}
