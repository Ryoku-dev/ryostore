import QtQuick
import shell.services
import Ryoku.Ui.Singletons

Item {
  id: root

  readonly property var notif: (Notifs.popups && Notifs.popups.length > 0) ? Notifs.popups[0] : null

  readonly property bool hasNotification: !!notif
  readonly property string currentSummary: notif ? (cleanText(notif.summary) || resolveAppName(notif.appName, notif.summary)) : ""
  readonly property string currentBody: notif ? cleanText(notif.body) : ""
  readonly property string currentAppName: notif ? String(notif.appName || "") : ""
  readonly property string currentAppIcon: notif ? String(notif.appIcon || "") : ""
  readonly property string currentImage: notif ? String(notif.image || "") : ""
  readonly property string currentGlyph: ""
  readonly property int currentUrgency: notif ? Number(notif.urgency || 1) : 1
  readonly property bool dnd: Flags.dnd

  property bool isHovered: false
  function cleanText(value) {
    return String(value || "")
      .replace(/<[^>]*>/g, "")
      .replace(/&amp;/g, "&").replace(/&quot;/g, '"').replace(/&#39;/g, "'")
      .replace(/&lt;/g, "<").replace(/&gt;/g, ">")
      .replace(/https?:\/\/\S+/gi, "")
      .replace(/^\s*(?:[a-zA-Z0-9\-]+\.)+[a-zA-Z]{2,}(?::\d+)?(?:\/\S*)?\s*[-—:\s]*/i, "")
      .replace(/\b(?:[a-zA-Z0-9\-]+\.)*(?:whatsapp|telegram|discord|slack|youtube|github|google|twitter|x)\.(?:com|org|net|app|io|me)\b(?:\/\S*)?/gi, "")
      .replace(/\s+/g, " ").trim()
  }

  function resolveAppName(appName, summary) {
    var raw = (String(appName || "") + " " + String(summary || "")).toLowerCase()
    var names = [["whatsapp", "WhatsApp"], ["telegram", "Telegram"], ["discord", "Discord"],
      ["slack", "Slack"], ["spotify", "Spotify"], ["youtube", "YouTube"],
      ["steam", "Steam"], ["zed", "Zed"], ["code", "VS Code"]]
    for (var i = 0; i < names.length; i++)
      if (raw.indexOf(names[i][0]) !== -1) return names[i][1]
    return String(appName || "").trim().replace(/^(?:https?:\/\/)?(?:web\.)?/i, "")
      .replace(/\.(?:com|org|net|app|io|me|ai)$/i, "") || "App"
  }

  function focusSender(app, summary) {
    var patterns = []
    var ignored = ["web", "app", "www", "com", "org", "net", "io"]
    var queries = [String(app || ""), String(summary || "")]
    for (var i = 0; i < queries.length; i++) {
      var query = queries[i].trim().toLowerCase()
      if (query.length >= 3) patterns.push(query)
      var parts = query.split(/[.\-_\s]+/)
      for (var j = 0; j < parts.length; j++)
        if (parts[j].length >= 3 && ignored.indexOf(parts[j]) === -1) patterns.push(parts[j])
    }
    var windows = (Wm.windows || []).slice()
    windows.sort(function(a, b) {
      var x = a.focusOrder >= 0 ? a.focusOrder : 999999
      var y = b.focusOrder >= 0 ? b.focusOrder : 999999
      return x - y
    })
    for (var p = 0; p < patterns.length; p++) {
      for (var w = 0; w < windows.length; w++) {
        var win = windows[w]
        if (String(win.appId || "").toLowerCase().indexOf(patterns[p]) !== -1
            || String(win.title || "").toLowerCase().indexOf(patterns[p]) !== -1) {
          Wm.focusWindow(win.id)
          return
        }
      }
    }
  }


  function dismissCurrent() {
    if (root.notif) Notifs.dismiss(root.notif)
  }

  function invokeAction() {
    var notification = root.notif
    if (!notification) return
    var acts = notification.actions || []
    for (var i = 0; i < acts.length; i++) {
      if (acts[i] && acts[i].identifier === "default" && typeof acts[i].invoke === "function") {
        acts[i].invoke()
        break
      }
    }
    root.focusSender(notification.appName, notification.summary)
    Notifs.dismiss(notification)
  }
}
