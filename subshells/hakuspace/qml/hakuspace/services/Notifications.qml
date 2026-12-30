pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/Notifications.qml (singleton
// NotificationStore). Upstream runs its own NotificationServer; Ryoku keeps the
// one server and the popup column, so this store reads Ryoku's history
// (Notifs.history) in upstream's record shape for the notification centre and
// the bar's bell. Popups are Ryoku's: when hakuspace-notification is selected,
// Ryoku's column draws each banner with this item's card.
QtObject {
    id: root

    readonly property int historyLimit: Ryoku.Notifs.historyLimit
    readonly property var records: Ryoku.Notifs.history.map(function(n) { return root.snapshot(n) })
    readonly property int count: records.filter(function(record) {
        return !record.transient && !record.dismissed
    }).length
    readonly property bool _started: true
    readonly property bool dnd: Ryoku.Toggles.dnd
    property var _bellItems: ({})

    // Upstream's immutable record snapshot of one notification.
    function snapshot(n) {
        var actions = []
        var list = n.actions || []
        for (var i = 0; i < list.length; ++i)
            actions.push({ identifier: list[i].identifier, text: list[i].text })
        return {
            kind: "",
            imagePath: "",
            key: n.id,
            id: n.id,
            appName: n.appName,
            desktopEntry: n.desktopEntry,
            appIcon: n.appIcon,
            summary: n.summary,
            body: n.body,
            image: n.image,
            urgency: n.urgency,
            timestamp: Number(Ryoku.Notifs.arrivalMs[n.id] || Date.now()),
            expireTimeout: n.expireTimeout,
            resident: n.resident,
            transient: n.transient,
            actions: actions,
            live: true,
            popupEligible: false,
            popupScreenName: "",
            read: false,
            dismissed: false,
            expired: false,
            closeReason: ""
        }
    }

    // Track live notification bell controls per screen and status edge.
    function setBellItem(screenName, edge, item) {
        if (!screenName || !edge) return
        var key = screenName + ":" + edge
        if ((_bellItems[key] || null) === (item || null)) return
        var next = Object.assign({}, _bellItems)
        if (item) next[key] = item
        else delete next[key]
        _bellItems = next
    }

    function bellItemForScreen(screenName, edge) {
        return _bellItems[(screenName || "") + ":" + (edge || ChromeLayout.statusEdge)] || null
    }

    function anchorRectForScreen(screen) {
        if (!screen) return {x: 0, y: 0, width: 0, height: 0}
        var item = bellItemForScreen(screen.name, ChromeLayout.statusEdge)
        if (item && item.visible && item.width > 0 && item.height > 0) {
            var rect = ScreenGeometry.itemRect(item)
            if (isFinite(rect.x) && isFinite(rect.y)) return rect
        }
        return ScreenGeometry.barAnchor(screen.height, screen.width - Theme.pad - Theme.fontSize * 2, Theme.fontSize * 2)
    }

    // Do Not Disturb is Ryoku's.
    function toggleDnd() { Ryoku.Toggles.toggleDnd() }

    // Hide one popup or all of them from Ryoku's column, keeping the history.
    function hidePopups(key) {
        var popups = Ryoku.Notifs.popups.slice()
        for (var i = 0; i < popups.length; ++i)
            if (key === undefined || popups[i].id === key) Ryoku.Notifs.removePopup(popups[i])
        if (key === undefined) Ryoku.Notifs.markSeen()
    }

    function find(key) {
        var list = Ryoku.Notifs.history
        for (var i = 0; i < list.length; ++i)
            if (list[i].id === key) return list[i]
        return null
    }

    function dismiss(key) {
        var n = find(key)
        if (!n) return
        SoundEffects.play("notify.dismiss")
        Ryoku.Notifs.dismiss(n)
    }

    function expire(key) {
        var n = find(key)
        if (n && typeof n.expire === "function") n.expire()
    }

    function clearAll() {
        if (count > 0) SoundEffects.play("notify.dismiss")
        Ryoku.Notifs.clearAll()
    }
}
