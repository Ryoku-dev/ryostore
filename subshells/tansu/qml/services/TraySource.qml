import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import QtQuick
import shell.services as Ryoku
import "../modules/common"

// Ryoku adapter for upstream's TraySource. Ryoku's daemon is the system tray
// host (StatusNotifierItem) and streams the items (Ryoku.Tray), so this file
// does not start a second host: it wraps each item the daemon publishes in an
// object shaped like the one the bar's tray reads, and hands clicks, the wheel
// and menu entries back to the daemon.
//
//   items          every tray icon that's currently published
//   pinnedItems    the ones you've pinned, in tray order (shown in the bar)
//   unpinnedItems  the rest (shown in the dropdown)
//   isPinned(i) / togglePinned(i)
//
// Each item: { service, id, title, tooltipTitle, tooltipDescription, icon,
// status (Quickshell's Status values), hasMenu, onlyMenu, menu (the daemon's
// dbusmenu tree: { id, label, type, enabled, visible, toggleType, toggleState,
// iconName, children }), activate(), secondaryActivate(), scroll(delta,
// horizontal), aboutToShow(), menuEvent(entryId) }. The same object is kept for an
// item while it lives, so a reference to it stays good.
//
// Pins are remembered by the app's own tray id and saved to tray.json in Tansu's
// state folder, so they survive restarts. A pinned app that isn't running just
// doesn't show; it's still pinned and comes back when the app does.
Scope {
    id: root

    // service -> wrapped item. Changed in place (never reassigned), so the
    // `items` binding that fills it does not depend on itself.
    readonly property var cache: ({})

    function iconOf(it) {
        if (it.iconPath)
            return "file://" + it.iconPath
        if (it.iconName)
            return Quickshell.iconPath(it.iconName, true)
        return ""
    }

    function statusOf(s) {
        if (s === "NeedsAttention")
            return Status.NeedsAttention
        if (s === "Passive")
            return Status.Passive
        return Status.Active
    }

    function wrap(it) {
        const service = it.service || it.id || ""
        let item = root.cache[service]
        if (!item) {
            item = {
                service: service,
                id: it.id || service,
                activate: function() { Ryoku.Tray.activate(service, 0, 0) },
                secondaryActivate: function() { Ryoku.Tray.contextMenu(service, 0, 0) },
                scroll: function(delta, horizontal) {
                    Ryoku.Tray.scroll(service, delta, horizontal ? "horizontal" : "vertical")
                },
                aboutToShow: function() { Ryoku.Tray.aboutToShow(service) },
                menuEvent: function(entryId) { Ryoku.Tray.menuEvent(service, entryId) }
            }
        }
        item.id = it.id || service
        item.title = it.title || ""
        item.tooltipTitle = it.tooltip ? (it.tooltip.title || "") : ""
        item.tooltipDescription = it.tooltip ? (it.tooltip.description || "") : ""
        item.icon = root.iconOf(it)
        item.status = root.statusOf(it.status)
        item.menu = it.menu || null
        item.hasMenu = !!it.menu
        item.onlyMenu = it.itemIsMenu === true
        return item
    }

    readonly property var items: {
        const list = Ryoku.Tray.items || []
        const live = {}
        const out = []
        for (let i = 0; i < list.length; i++) {
            const item = root.wrap(list[i])
            root.cache[item.service] = item
            live[item.service] = true
            out.push(item)
        }
        for (const k of Object.keys(root.cache)) {
            if (!live[k])
                delete root.cache[k]
        }
        return out
    }

    property var pinnedIds: []
    readonly property var pinnedItems: items.filter(i => pinnedIds.indexOf(i.id) !== -1)
    // Everything else — what the dropdown shows. An app is in exactly
    // one of the two places, never both.
    readonly property var unpinnedItems: items.filter(i => pinnedIds.indexOf(i.id) === -1)

    readonly property string stateDir: Directories.state

    // Which apps are asking for attention (their tray status is "needs
    // attention"). The pinned ones show it on their own icon in the bar; the tray
    // button shows it for the dropdown's.
    readonly property bool unpinnedAttention: unpinnedItems.some(i => i.status === Status.NeedsAttention)

    function isPinned(item) {
        return item ? pinnedIds.indexOf(item.id) !== -1 : false
    }

    function togglePinned(item) {
        if (!item)
            return
        // Always assign a fresh array — mutating in place wouldn't
        // notify the bindings above.
        pinnedIds = isPinned(item)
            ? pinnedIds.filter(id => id !== item.id)
            : pinnedIds.concat([item.id])
        store.setText(JSON.stringify(pinnedIds))
    }

    // The daemon's menu tree of an item, or null.
    function menuTreeFor(item) {
        return item ? (item.menu || null) : null
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", stateDir])

    FileView {
        id: store
        path: root.stateDir + "/tray.json"
        printErrors: false // no file yet on first run is normal

        onLoaded: {
            try {
                const saved = JSON.parse(text())
                if (Array.isArray(saved))
                    root.pinnedIds = saved
            } catch (e) {
                console.warn("TraySource: couldn't read " + path + ": " + e)
            }
        }
    }
}
