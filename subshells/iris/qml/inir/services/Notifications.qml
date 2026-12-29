pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import shell.services as Ryoku

// Notifications bridge. Ryoku's shell owns the freedesktop server and its
// model (shell.services Notifs); the frame reads the reference's wrapper shape
// (Notif objects with notificationId/actions/popup flags and the group API)
// on top of it, so no second notification server ever registers.
Singleton {
    id: root

    property var list: []
    property var popupList: []
    // As upstream: what arrived since the list was last read, or (the option) the banners still up.
    property int _arrived: 0
    readonly property int unread: (Config.options?.notifications?.useLegacyCounter ?? true)
        ? Math.min(root._arrived, root.list.length) : root.popupList.length

    signal notify(notification: var)
    signal discard(id: int)
    signal discardAll()
    signal timeout(id: var)
    signal initDone()

    // id -> wrapper; rebuilt whenever the shell model churns.
    property var _byId: ({})
    // Arrivals a quiet rule held back (no popup) and ids already announced through notify.
    property var _quiet: ({})
    property var _seen: ({})
    property var _previews: ({})
    property bool _started: false

    // niri announces every window picture the previews take; upstream's own server drops those, so do we on Ryoku's.
    function _isPreviewNotice(n): bool {
        const dir = FileUtils.trimFileProtocol(Directories.genericCache) + "/inir/window-previews/"
        const icon = String(n.appIcon ?? ""), image = String(n.image ?? "")
        if (FileUtils.trimFileProtocol(icon).startsWith(dir) || FileUtils.trimFileProtocol(image).startsWith(dir))
            return true
        if (!GlobalStates.windowPreviewCaptureActive || /^(file:|\/)/.test(icon) || /^(file:|\/)/.test(image))
            return false
        return String(n.summary ?? "").toLowerCase().includes("screenshot captured")
            && String(n.body ?? "").toLowerCase().includes("paste the image from the clipboard")
    }

    function _wrap(n, popup) {
        return {
            notificationId: n.id,
            notification: n,
            actions: (n.actions ?? []).map(a => ({ identifier: a.identifier ?? a,
                text: String(a.text ?? "").trim().length === 0 && String(a.identifier ?? a) === "default"
                    ? Translation.tr("Open") : (a.text ?? String(a)) })),
            popup: popup === true,
            isTransient: n.transient === true,
            appIcon: root.appIconOf(n),
            appName: n.appName ?? "",
            desktopEntry: n.desktopEntry ?? "",
            body: n.body ?? "",
            image: n.image ?? "",
            summary: n.summary ?? "",
            // Ryoku's server offers no inline reply today, so no sender asks for one.
            canReply: n.hasInlineReply === true,
            replyHint: n.inlineReplyPlaceholder ?? "",
            time: Number(Ryoku.Notifs.arrivalMs[n.id] ?? Date.now()),
            urgency: Number(n.urgency ?? NotificationUrgency.Normal)
        };
    }

    // iRiS expects oldest-first groups and reads each tail as the newest notification.
    function _rebuild() {
        const popups = Ryoku.Notifs.popups ?? [];
        const popupIds = {};
        for (const p of popups)
            popupIds[p.id] = true;
        const seen = {};
        const out = [];
        const fresh = [];
        for (const n of popups.concat(Ryoku.Notifs.inbox ?? [])) {
            if (seen[n.id] || root._blocked(n))
                continue;
            seen[n.id] = true;
            if (root._previews[n.id])
                continue;
            if (!root._byId[n.id] && root._isPreviewNotice(n)) {
                root._previews[n.id] = true;
                Qt.callLater(() => Ryoku.Notifs.dismiss(n));
                continue;
            }
            const arrived = popupIds[n.id] === true && !root._seen[n.id];
            if (arrived) {
                root._seen[n.id] = true;
                // A progress notice is a job: where the family shows jobs live, it gets no popup as well.
                const job = LiveActivities.follow(n, n.id);
                if (root.popupInhibited || root._listed("silentApps", n) || job && Plugins.flag(Plugins.active, "liveJobs"))
                    root._quiet[n.id] = true;
            }
            const wrapper = root._wrap(n, popupIds[n.id] === true && !root._quiet[n.id]);
            if (arrived)
                fresh.push(wrapper);
            out.push(wrapper);
        }
        for (const r of root._restored) {
            if (!seen[r.notificationId])
                out.push(r);
        }
        out.sort((a, b) => a.time - b.time);
        const byId = {}
        for (const w of out)
            byId[w.notificationId] = w
        root._byId = byId
        root.list = out;
        root.popupList = out.filter(w => w.popup);
        if (root._started) {
            for (const w of fresh) {
                if (w.popup) root._arrived++;
                root.notify(w);
            }
        }
    }

    // Rebuild on any change of either shell list.
    property var _watchHistory: Ryoku.Notifs.inbox
    property var _watchPopups: Ryoku.Notifs.popups
    on_WatchHistoryChanged: _rebuild()
    on_WatchPopupsChanged: _rebuild()
    Component.onCompleted: {
        // Ryoku's do not disturb is the one silent switch; what it already says wins over the frame's stored copy.
        root.silent = Ryoku.Flags.dnd === true
        _rebuild()
        root._started = true
        Qt.callLater(root.initDone)
    }

    // ---- quiet rules (upstream's, applied to what Ryoku's server hands over) ----
    function _parseHourMinute(value): int {
        const parts = String(value ?? "").match(/^(\d{1,2}):(\d{2})$/)
        if (!parts) return -1
        const hours = parseInt(parts[1], 10)
        const minutes = parseInt(parts[2], 10)
        if (hours > 23 || minutes > 59) return -1
        return hours * 60 + minutes
    }
    readonly property bool quietHoursActive: {
        if (!(Config.options?.notifications?.quietHours?.enable ?? false)) return false
        const start = root._parseHourMinute(Config.options?.notifications?.quietHours?.start ?? "22:00")
        const end = root._parseHourMinute(Config.options?.notifications?.quietHours?.end ?? "08:00")
        if (start < 0 || end < 0 || start === end) return false
        const now = DateTime.clock.date
        const minutes = now.getHours() * 60 + now.getMinutes()
        // A window whose end is before its start wraps past midnight.
        return start < end
            ? (minutes >= start && minutes < end)
            : (minutes >= start || minutes < end)
    }
    readonly property bool gameModeSuppressionActive:
        (GameMode?.active ?? false) && (GameMode?.suppressNotifications ?? false)
    readonly property bool notificationSurfaceOpen:
        (GlobalStates?.sidebarRightOpen ?? false)
        || (GlobalStates?.familyNotificationsOpen ?? false)
    readonly property bool notificationPolicyActive:
        manualDndActive || quietHoursActive || gameModeSuppressionActive
    readonly property string notificationPolicyReason: manualDndActive ? "dnd"
        : quietHoursActive ? "quietHours"
        : gameModeSuppressionActive ? "gameMode"
        : ""
    readonly property bool popupInhibited:
        notificationSurfaceOpen || notificationPolicyActive
    onNotificationPolicyActiveChanged: if (root.notificationPolicyActive) root.timeoutAll()

    // ---- apps ----
    function _normalizeAppKey(name): string {
        return String(name ?? "").toLowerCase().replace(/[^a-z0-9]/g, "")
    }
    function appKey(source): string {
        const hinted = String(source?.desktopEntry ?? "").replace(/\.desktop$/, "")
        if (hinted.length > 0)
            return root._normalizeAppKey(DesktopEntries.byId(hinted)?.id ?? hinted)
        const name = String(source?.appName ?? "")
        const found = name.length > 0 ? DesktopEntries.heuristicLookup(name) : null
        return root._normalizeAppKey(found?.id ?? (name.length > 0 ? name : source?.appIcon))
    }
    function appIconOf(source): string {
        const own = String(source?.appIcon ?? "")
        if (own.length > 0 || String(source?.image ?? "").startsWith("image://icon/"))
            return own
        const hinted = String(source?.desktopEntry ?? "").replace(/\.desktop$/, "")
        const name = String(source?.appName ?? "")
        const entry = (hinted.length > 0 ? DesktopEntries.byId(hinted) : null)
            ?? (name.length > 0 ? AppSearch.lookupDesktopEntry(name) : null)
        return String(entry?.icon ?? "")
    }
    function _listed(option: string, n): bool {
        const apps = Config.options?.notifications?.[option] ?? []
        return apps.length > 0 && apps.includes(root.appKey(n))
    }
    function _blocked(n): bool {
        const blocked = Config.options?.notifications?.blockedApps ?? []
        if (blocked.length === 0) return false
        if (blocked.includes(root.appKey(n))) return true
        const name = root._normalizeAppKey(n?.appName) || root._normalizeAppKey(n?.appIcon)
        return name.length > 0 && blocked.some(value => {
            const token = root._normalizeAppKey(value)
            return token.length > 0 && name.includes(token)
        })
    }
    readonly property var _blockedApps: Config.options?.notifications?.blockedApps ?? []
    on_BlockedAppsChanged: if (root._started) root._rebuild()

    // ---- group model ----
    function _groups(list) {
        const groups = {};
        for (const w of list) {
            const name = w.appName;
            if (!groups[name])
                groups[name] = { appName: name, appIcon: w.appIcon, notifications: [], time: 0, hasCritical: false };
            groups[name].notifications.push(w);
            groups[name].time = Math.max(groups[name].time, w.time);
            if (w.urgency === NotificationUrgency.Critical)
                groups[name].hasCritical = true;
        }
        return groups;
    }
    function _namesOf(groups) {
        return Object.keys(groups).sort((a, b) => groups[b].time - groups[a].time)
    }
    readonly property var groupsByAppName: root._groups(root.list)
    readonly property var popupGroupsByAppName: root._groups(root.popupList)
    readonly property var appNameList: root._namesOf(root.groupsByAppName)
    readonly property var popupAppNameList: root._namesOf(root.popupGroupsByAppName)

    function appNamesMatching(query): var {
        const needle = String(query ?? "").trim().toLowerCase()
        if (needle.length === 0) return root.appNameList
        const groups = root.groupsByAppName
        return root.appNameList.filter(appName => {
            if (appName.toLowerCase().includes(needle)) return true
            return (groups[appName]?.notifications ?? []).some(w =>
                (w.summary ?? "").toLowerCase().includes(needle) || (w.body ?? "").toLowerCase().includes(needle))
        })
    }
    function countForApp(identifiers): int {
        const keys = (identifiers ?? []).map(root._normalizeAppKey).filter(k => k.length > 0)
        for (const appName in root.popupGroupsByAppName) {
            if (keys.indexOf(root._normalizeAppKey(appName)) !== -1)
                return root.popupGroupsByAppName[appName].notifications.length
        }
        return 0
    }
    function markReadForApp(identifiers) {
        const keys = (identifiers ?? []).map(root._normalizeAppKey).filter(k => k.length > 0)
        for (const w of root.popupList.slice()) {
            if (keys.indexOf(root._normalizeAppKey(w.appName)) !== -1)
                root._endPopup(w)
        }
    }

    // ---- mutations ----
    // The popup leaves; the notification stays in the history.
    function _endPopup(w) {
        if (w?.notification) Ryoku.Notifs.removePopup(w.notification)
    }
    function dismissWrapper(w) {
        if (w?.restored === true) {
            root._restored = root._restored.filter(r => r.notificationId !== w.notificationId);
            root._rebuild();
            return;
        }
        if (!w?.notification) return;
        root._endPopup(w);
        Ryoku.Notifs.dismiss(w.notification);
    }

    function discardNotification(id) {
        const w = root._byId[id];
        if (!w)
            return;
        root.dismissWrapper(w);
        root.discard(Number(id));
    }

    function discardNotificationsForApp(appName) {
        for (const w of root.list.filter(entry => entry.appName === appName))
            root.discardNotification(w.notificationId);
    }

    // What the last "clear all" took, so it can be undone. Ryoku's server owns the notifications and cannot post
    // them again, so a restored one comes back into this list as upstream restores it: its text and icon, without
    // actions (as after a restart), dismissed here.
    property var lastCleared: []
    property var _restored: []
    function restoreCleared(): void {
        if (root.lastCleared.length === 0) return;
        root._restored = root._restored.concat(root.lastCleared.map(w => Object.assign({}, w,
            { notification: null, actions: [], popup: false, canReply: false, restored: true })));
        root.lastCleared = [];
        root._rebuild();
    }
    // The model is Ryoku's and always live; nothing to load first.
    function ensureInitialized(): void {}

    function discardAllNotifications() {
        root.lastCleared = root.list.map(w => Object.assign({}, w));
        root._restored = [];
        Ryoku.Notifs.clearAll();
        root.discardAll();
        root._rebuild();
    }

    function timeoutNotification(id) {
        root._endPopup(root._byId[id]);
        root.timeout(id);
    }

    function timeoutAll() {
        for (const w of root.popupList.slice())
            root.timeoutNotification(w.notificationId);
    }

    function markAllRead() {
        root._arrived = 0;
        root.timeoutAll();
    }

    function cancelTimeout(id) {
        Ryoku.Notifs.cancelPopupTimeout(id);
    }

    function _focusSender(sender, launch: bool): void {
        if (!sender) return
        const lower = text => String(text ?? "").toLowerCase()
        const keys = [sender.desktopEntry, sender.appIcon, sender.appName].map(lower)
            .filter(key => key.length > 0 && !key.includes("/"))
        const name = lower(sender.appName)
        const windows = CompositorService.isNiri
            ? (NiriService.windows ?? []).map(w => ({ appId: w.app_id, title: w.title, raise: () => NiriService.focusWindow(w.id) }))
            : (ToplevelManager.toplevels?.values ?? []).map(tl => ({ appId: tl.appId, title: tl.title, raise: () => tl.activate() }))
        const window = windows.find(w => keys.some(key => lower(w.appId).includes(key)))
            ?? (name.length > 0 ? windows.find(w => lower(w.title).includes(name)) : undefined)
        if (window) {
            window.raise()
            return
        }
        if (!launch) return
        const entry = keys.map(key => AppSearch.lookupDesktopEntry(key)).find(found => !!found)
        if (entry) AppSearch.launchEntry(entry)
    }
    function _isViewLikeAction(text): bool {
        return /view|open|show|abrir|ver|mostrar|^(go|ir)$/i.test(String(text ?? ""))
    }

    function open(id): void {
        const w = root._byId[id]
        if ((w?.actions ?? []).some(action => action.identifier === "default")) {
            root.attemptInvokeAction(id, "default")
            return
        }
        root._focusSender(w, true)
        root.timeoutNotification(id)
    }

    function replyTo(id, text) {
        const reply = String(text ?? "").trim()
        const n = root._byId[id]?.notification
        if (reply.length === 0 || !n?.hasInlineReply) return false
        n.sendInlineReply(reply)
        return true
    }

    function attemptInvokeAction(notificationId, actionId) {
        const w = root._byId[notificationId];
        const action = (w?.notification?.actions ?? []).find(a => String(a.identifier ?? a) === String(actionId));
        if (action && typeof action.invoke === "function") {
            action.invoke();
            const viewing = root._isViewLikeAction(action.text);
            if (viewing || String(actionId) === "default")
                root._focusSender(w, viewing);
        }
        root.discardNotification(notificationId);
    }

    function send(summary: string, body: string, urgency: string, timeoutMs: int): void {
        Quickshell.execDetached(["notify-send", "-a", "Shima", "-u", urgency.length > 0 ? urgency : "normal",
            "-t", String(timeoutMs > 0 ? timeoutMs : 10000), "--", summary, body])
    }
    function sendTestNotifications() {
        for (const n of [1, 2, 3])
            Quickshell.execDetached(["notify-send", "-h", "int:transient:1", "-a", "Shima",
                Translation.tr("Notification test"), Translation.tr("Test notification %1 of 3").arg(n)])
    }

    // ---- silent is Ryoku's do not disturb ----
    property bool silent: false
    readonly property bool manualDndActive: root.silent
    readonly property bool _dnd: Ryoku.Flags.dnd === true
    on_DndChanged: root.silent = root._dnd
    readonly property bool configuredSilent: Config.options?.notifications?.silent === true
    onConfiguredSilentChanged: if (root._started) root.silent = root.configuredSilent

    function toggleSilent() {
        root.silent = !root.silent;
    }

    onSilentChanged: {
        if (Ryoku.Flags.dnd !== root.silent)
            Ryoku.Flags.dnd = root.silent;
        if (Config.ready && root.silent !== root.configuredSilent)
            Config.setNestedValue("notifications.silent", root.silent);
    }

    /// Notification management.
    IpcHandler {
        target: "notifications"

        /// Send test notifications
        function test(): void {
            root.sendTestNotifications()
        }

        /// Dismiss all notifications
        function clearAll(): void {
            root.discardAllNotifications()
        }

        /// Toggle Do Not Disturb mode
        function toggleSilent(): void {
            root.toggleSilent()
        }

        /// Press a button on the newest notification that has it, as a click would
        function invokeAction(identifier: string): string {
            const w = root.list.slice().reverse().find(n => (n.actions ?? []).some(a => a.identifier === identifier))
            if (!w) return "No notification offers " + identifier
            root.attemptInvokeAction(w.notificationId, identifier)
            return w.summary
        }
    }
}
