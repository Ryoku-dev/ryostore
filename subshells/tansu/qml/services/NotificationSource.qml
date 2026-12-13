import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream's NotificationSource. Ryoku's shell is the
// notification daemon (Ryoku.Notifs owns the one NotificationServer), so this
// file does not start one: it shapes Ryoku's live notifications into the plain
// entries Tansu's UI reads, and dismisses and activates them through Ryoku.
//
//   entries   Ryoku's notification history, newest first, as upstream entries:
//             { key, nid, seq, app, title, body, time (ms since epoch),
//               urgency (0 low, 1 normal, 2 critical), appIcon, image,
//               desktopEntry, icon }. A notification leaves it when it is
//             dismissed here, in the rest of the shell, or by its app.
//   toast     the notification that just arrived, for the Quick Panel's heads-up
//             card ("phone" alert style); `alerted` fires once for it.
//   popups    the stack of cards NotificationPopup.qml draws ("popups" alert
//             style), with upstream's own timing (one 200 ms tick, only while
//             there is a card; a card the pointer is on waits).
//
// Do not disturb (`doNotDisturb`, bound to the Quick Panel's Notifications tile,
// which is Ryoku's own do-not-disturb) and "Quiet while fullscreen" hold the
// announcement back, never the entry; critical notifications break through, as
// upstream. The history is Ryoku's, kept for the session (Ryoku keeps it across a
// shell reload), so it is not saved to a file of Tansu's own.
Scope {
    id: root

    property bool doNotDisturb: false

    // shell.qml binds this to the "notify.quietFullscreen" setting.
    property bool quietWhenFullscreen: false

    // The focused output's active workspace, as the window manager reports it, and
    // whether a window on it is fullscreen right now.
    readonly property var focusedWorkspace: Wm.focusedWorkspace
    readonly property bool fullscreenNow: !!(root.focusedWorkspace && root.focusedWorkspace.fullscreen === true)
    // Holds announcements back right now, apart from critical ones.
    readonly property bool held: root.doNotDisturb || (root.quietWhenFullscreen && root.fullscreenNow)

    property var entries: []
    readonly property int count: entries.length

    property var toast: null
    property bool toastActive: false

    // "phone" | "popups": how a new notification announces itself.
    property string alertStyle: "phone"
    property bool popupsSuppressed: false

    // The popup stack: entries (the same objects as in `entries`), newest first,
    // at most maxPopups. popupMonitor is the output it shows on, decided when the
    // stack goes from empty to not empty (the focused one). popupLeft (key -> ms
    // still to show) and popupHeld (key -> true while the pointer is on it) are
    // plain bookkeeping.
    property var popups: []
    property string popupMonitor: ""
    property int maxPopups: 4
    property var popupLeft: ({})
    property var popupHeld: ({})

    // Fired once for every notification that's allowed to alert (not held
    // back by do-not-disturb) in the "phone" style. Sent after toast /
    // toastActive are already updated.
    signal alerted(var entry)

    // Ryoku keeps at most this many (Ryoku.Notifs.historyLimit).
    readonly property int maxEntries: Ryoku.Notifs.historyLimit

    // Ryoku's history is there from the start.
    readonly property bool loaded: true
    readonly property var pending: []
    property int seqCounter: 0

    // Apps sometimes send a little HTML even though we say we don't take
    // markup; strip the tags and undo the usual escapes.
    function clean(s) {
        return String(s === undefined || s === null ? "" : s)
            .replace(/<[^>]*>/g, "")
            .replace(/&lt;/g, "<")
            .replace(/&gt;/g, ">")
            .replace(/&quot;/g, "\"")
            .replace(/&#39;|&apos;/g, "'")
            .replace(/&amp;/g, "&")
            .replace(/\s+/g, " ")
            .trim()
    }

    // Resolves an icon the way Image/IconImage need it, done once here so the
    // Quick Panel's list and heads-up card can hand `icon` straight to an Image.
    // "material:<name>" is this shell's own "draw this Material Symbols glyph".
    function resolveIconName(s, check) {
        if (s.startsWith("material:"))
            return s
        if (s.startsWith("/") || s.startsWith("data:") || s.includes("://"))
            return s
        return Quickshell.iconPath(s, check)
    }

    // "material:<name>" out of a string that contains it ("" if it doesn't).
    function materialIcon(raw) {
        const t = String(raw || "")
        const i = t.indexOf("material:")
        return i >= 0 ? t.substring(i) : ""
    }

    // Whatever icon/image the notification itself sent (image, a chat app's
    // profile picture, wins over appIcon). A theme name that can't be found comes
    // back "", so the app's .desktop icon below still gets its turn.
    function hintedIcon(image, appIcon) {
        const mat = materialIcon(appIcon) || materialIcon(image)
        if (mat !== "")
            return mat
        for (const raw of [image, appIcon]) {
            if (raw === "")
                continue
            const r = resolveIconName(raw, true)
            if (r !== "")
                return r
        }
        return ""
    }

    // Plenty of apps don't send a usable icon with every notification. Guess it
    // from the app's .desktop file: the desktop-entry hint, then its app name.
    function appIconFallback(appName, desktopEntry) {
        for (const key of [desktopEntry, appName]) {
            if (!key)
                continue
            try {
                const entry = DesktopEntries.heuristicLookup(key)
                if (entry && entry.icon) {
                    const r = resolveIconName(entry.icon, true)
                    if (r !== "")
                        return r
                }
            } catch (e) {}
        }
        return ""
    }

    // One Ryoku notification as an entry. Made once per notification and kept, so
    // its key and seq stay the same while it is in the list.
    function entryFor(n) {
        const app = clean(n.appName)
        const title = clean(n.summary)
        const appIcon = n.appIcon || ""
        const image = n.image || ""
        const desktopEntry = n.desktopEntry || ""
        let urgency = 1
        if (n.urgency === NotificationUrgency.Critical)
            urgency = 2
        else if (n.urgency === NotificationUrgency.Low)
            urgency = 0
        const hinted = hintedIcon(image, appIcon)
        const time = Number(Ryoku.Notifs.arrivalMs[n.id]) || Date.now()
        seqCounter++
        return {
            key: "n" + n.id + "-" + time,
            nid: n.id,
            seq: seqCounter,
            app: app,
            title: title !== "" ? title : app,
            body: clean(n.body),
            time: time,
            urgency: urgency,
            appIcon: appIcon,
            image: image,
            desktopEntry: desktopEntry,
            icon: hinted !== "" ? hinted : appIconFallback(app, desktopEntry)
        }
    }

    function indexOfKey(list, key) {
        for (let i = 0; i < list.length; i++) {
            if (list[i].key === key)
                return i
        }
        return -1
    }

    // The live Ryoku notification with daemon id `nid`, or null.
    function find(nid) {
        const vals = Ryoku.Notifs.tracked || []
        for (let i = 0; i < vals.length; i++) {
            if (vals[i].id === nid)
                return vals[i]
        }
        return null
    }

    // ===== following Ryoku's history =====
    // nid -> entry, for the notifications in the list now.
    property var known: ({})
    // False until the first look: what is already there when Tansu starts is not
    // announced again.
    property bool primed: false

    function sync() {
        const list = Ryoku.Notifs.history || []
        const next = {}
        const out = []
        const fresh = []
        for (let i = 0; i < list.length; i++) {
            const n = list[i]
            let e = root.known[n.id]
            if (!e) {
                e = root.entryFor(n)
                if (root.primed)
                    fresh.push(e)
            }
            next[n.id] = e
            out.push(e)
        }
        root.known = next
        root.entries = out
        root.primed = true

        // Popups and the heads-up card of notifications that went away.
        const gone = root.popups.filter(p => !next[p.nid]).map(p => p.key)
        if (gone.length > 0)
            root.closePopups(gone)
        if (root.toastActive && root.toast !== null && !next[root.toast.nid])
            root.hideToast()

        // Oldest first, so the newest ends on top of the stack.
        for (let i = fresh.length - 1; i >= 0; i--)
            root.announce(fresh[i])
    }

    Connections {
        target: Ryoku.Notifs
        function onHistoryChanged() {
            root.sync()
        }
    }

    Component.onCompleted: root.sync()

    // Silent: still in the list, but nothing announces it. A screenshot's own
    // "copied" / "saved" note, and everything while Edit Desktop is open.
    function announce(e) {
        const quiet = EditMode.active || isScreenshotNote(e)
        if (quiet || (root.held && e.urgency !== 2))
            return
        if (alertStyle === "popups") {
            if (!popupsSuppressed)
                pushPopup(e)
        } else {
            showToast(e)
        }
    }

    // The shell's own screenshot confirmations.
    function isScreenshotNote(e) {
        if (String(e.app).toLowerCase() !== "tansu")
            return false
        return e.title === "Copied to the clipboard" && e.body === "Region screenshot"
            || e.title === "Screenshot saved"
    }

    // The "default" action of a live notification: what its app wants a click on
    // the notification itself to do. null when there is none.
    function defaultAction(entry) {
        if (!entry || entry.nid < 0)
            return null
        const n = find(entry.nid)
        if (n === null)
            return null
        const acts = n.actions || []
        for (let i = 0; i < acts.length; i++) {
            if (acts[i].identifier === "default")
                return acts[i]
        }
        return null
    }

    // True when clicking this notification can do something.
    function canActivate(key) {
        const i = indexOfKey(entries, key)
        return i >= 0 && defaultAction(entries[i]) !== null
    }

    // A click on the notification: runs its default action and dismisses it.
    // False (nothing changed) when there was nothing to run.
    function activate(key) {
        const i = indexOfKey(entries, key)
        if (i < 0)
            return false
        const action = defaultAction(entries[i])
        if (action === null)
            return false
        action.invoke()
        dismiss(key)
        return true
    }

    // Closes a notification through Ryoku (it leaves Ryoku's history, and so this
    // list, everywhere in the shell).
    function closeLive(entry) {
        if (!entry || entry.nid < 0)
            return
        const n = find(entry.nid)
        if (n !== null)
            Ryoku.Notifs.dismiss(n)
    }

    function dismiss(key) {
        closePopup(key)
        const i = indexOfKey(entries, key)
        if (i < 0)
            return
        const e = entries[i]
        const list = entries.slice()
        list.splice(i, 1)
        entries = list
        closeLive(e)
        if (toastActive && toast !== null && toast.key === key)
            hideToast()
    }

    // A whole group (everything from one source) at once.
    function dismissMany(keys) {
        closePopups(keys)
        const gone = {}
        for (let i = 0; i < keys.length; i++)
            gone[keys[i]] = true
        const kept = []
        const closing = []
        for (let i = 0; i < entries.length; i++) {
            if (gone[entries[i].key])
                closing.push(entries[i])
            else
                kept.push(entries[i])
        }
        entries = kept
        for (const e of closing)
            closeLive(e)
        if (toastActive && toast !== null && gone[toast.key])
            hideToast()
    }

    function clearAll() {
        entries = []
        Ryoku.Notifs.clearAll()
        hideToast()
        clearPopups()
    }

    // ===== the toast =====
    function showToast(entry) {
        toast = entry
        toastActive = true
        alerted(entry)
        toastTimer.interval = readMs(entry)
        toastTimer.restart()
    }

    // How long an announcement stays (toast or popup): long ones a little
    // longer, critical ones longer still.
    function readMs(entry) {
        const ms = 3500 + (entry.title.length + entry.body.length) * 45 + (entry.urgency === 2 ? 4000 : 0)
        return Math.min(12000, Math.max(4500, ms))
    }

    function hideToast() {
        toastActive = false
        toastTimer.stop()
    }

    Timer {
        id: toastTimer
        onTriggered: root.hideToast()
    }

    // ===== the popups =====
    function pushPopup(entry) {
        if (popups.length === 0)
            popupMonitor = Wm.focusedOutput !== "" ? Wm.focusedOutput
                : (Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "")
        const list = [entry].concat(popups)
        while (list.length > maxPopups) {
            const old = list.pop()
            delete popupLeft[old.key]
            delete popupHeld[old.key]
        }
        popupLeft[entry.key] = readMs(entry)
        popups = list
    }

    // Closes popups only: the notifications stay in the history.
    function closePopups(keys) {
        if (popups.length === 0)
            return
        const gone = {}
        for (let i = 0; i < keys.length; i++) {
            gone[keys[i]] = true
            delete popupLeft[keys[i]]
            delete popupHeld[keys[i]]
        }
        const list = popups.filter(e => !gone[e.key])
        if (list.length !== popups.length)
            popups = list
    }

    function closePopup(key) {
        closePopups([key])
    }

    function clearPopups() {
        popupLeft = ({})
        popupHeld = ({})
        if (popups.length > 0)
            popups = []
    }

    // The pointer is on a popup (stop its clock) or has left it (a moment
    // more, so it doesn't vanish the instant you move away).
    function holdPopup(key, held) {
        if (popupLeft[key] === undefined)
            return
        if (held) {
            popupHeld[key] = true
        } else {
            delete popupHeld[key]
            popupLeft[key] = Math.max(popupLeft[key], 1500)
        }
    }

    function tickPopups() {
        const expired = []
        for (let i = 0; i < popups.length; i++) {
            const key = popups[i].key
            if (popupHeld[key])
                continue
            const left = (popupLeft[key] === undefined ? 0 : popupLeft[key]) - popupTick.interval
            popupLeft[key] = left
            if (left <= 0)
                expired.push(key)
        }
        if (expired.length > 0)
            closePopups(expired)
    }

    // Only ticks while there is something on the stack.
    Timer {
        id: popupTick
        interval: 200
        repeat: true
        running: root.popups.length > 0
        onTriggered: root.tickPopups()
    }

    // Switched from one style to the other in Settings: put the other
    // one's leftovers away.
    onAlertStyleChanged: {
        if (alertStyle === "popups")
            hideToast()
        else
            clearPopups()
    }
}
