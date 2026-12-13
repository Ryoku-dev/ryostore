pragma Singleton
import QtQuick
import Quickshell

Singleton {
  id: root
  property bool active: false
  property bool paused: false
  property int remainingSecs: 0
  property int totalSecs: 0
  property string label: ""
  property double deadline: 0
  readonly property real progress: totalSecs > 0 ? Math.max(0, Math.min(1, (totalSecs - remainingSecs) / totalSecs)) : 0
  readonly property string formattedTime: {
    var s = Math.max(0, remainingSecs), h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, sec = s % 60
    return (h > 0 ? h + ":" + (m < 10 ? "0" : "") : "") + m + ":" + (sec < 10 ? "0" : "") + sec
  }
  function parseDuration(value) {
    var s = String(value || "").trim().toLowerCase()
    if (/^\d+$/.test(s)) return Number(s) * 60
    if (!/^(?:\s*\d+\s*[hms]\s*)+$/.test(s)) return 0
    var total = 0, re = /(\d+)\s*([hms])/g, m
    while ((m = re.exec(s)) !== null) total += Number(m[1]) * (m[2] === "h" ? 3600 : m[2] === "m" ? 60 : 1)
    return total
  }
  function startTimer(duration, title) { start(parseDuration(duration), title) }
  function start(seconds, title) {
    var s = Math.floor(Number(seconds))
    if (!isFinite(s) || s <= 0 || s > 2147483) return
    totalSecs = s; remainingSecs = s; label = String(title || "").trim()
    deadline = Date.now() + s * 1000; paused = false; active = true
  }
  function update() {
    if (!active || paused) return
    remainingSecs = Math.max(0, Math.ceil((deadline - Date.now()) / 1000))
    if (remainingSecs === 0) {
      var body = label ? label + " time is up" : "Time's up"
      cancel()
      Quickshell.execDetached(["notify-send", "-u", "normal", "-i", "preferences-system-time", "Timer Finished", body])
    }
  }
  function togglePause() {
    if (!active) return
    if (!paused) { update(); if (active) paused = true }
    else { deadline = Date.now() + remainingSecs * 1000; paused = false }
  }
  function addSeconds(seconds) {
    if (!active) return
    if (!paused) update()
    if (!active) return
    var s = Math.floor(Number(seconds))
    if (!isFinite(s)) return
    remainingSecs = Math.max(0, Math.min(2147483, remainingSecs + s))
    totalSecs = Math.max(totalSecs, remainingSecs)
    deadline = Date.now() + remainingSecs * 1000
    if (!paused) update()
  }
  function cancel() { active = false; paused = false; remainingSecs = 0; totalSecs = 0; label = ""; deadline = 0 }
  Timer { interval: 250; repeat: true; running: root.active && !root.paused; onTriggered: root.update() }
}
