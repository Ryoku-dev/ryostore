pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import shell.services as Ryoku

// Ryoku adapter for Ambxst's AxctlBackend. Upstream asked axctl, through the
// ambxst daemon, for the application index, icon paths and the notification
// server. Here applications come from Quickshell's DesktopEntries, icons from
// the icon theme, launches go through Ryoku AppLaunch, and notifications are
// Ryoku's own server (Notifs) mapped into axctl's records and events. The
// public API and the axctl method names Notifications.qml calls are unchanged.
Singleton {
    id: root

    property list<var> applications: []
    property bool applicationsReady: false
    property var iconPaths: ({})
    property int applicationLoadSerial: 0
    property int requestSerial: 0

    signal eventReceived(string service, var data)

    function imageUrl(path) {
        if (!path) return "";
        const value = String(path);
        return value.startsWith("/") ? "file://" + value : value;
    }

    function themeIcon(name) {
        if (!name)
            return "";
        if (String(name).startsWith("/"))
            return root.imageUrl(name);
        return Quickshell.iconPath(String(name), true) || "";
    }

    function mergeIconPaths(paths) {
        const normalized = {};
        for (const name in paths || {})
            normalized[name] = root.imageUrl(paths[name]);
        root.iconPaths = Object.assign({}, root.iconPaths, normalized);
    }

    // ---- applications ----------------------------------------------------------

    // Launch counts, kept in the item's state so "Top" ranks like axctl's usage index.
    function usage() {
        return StateService.get("appUsage", {});
    }

    function entryRecord(entry) {
        return {
            id: String(entry.id || ""),
            name: entry.name || "",
            genericName: entry.genericName || "",
            comment: entry.comment || "",
            icon: entry.icon || "",
            exec: entry.execString || "",
            command: Array.from(entry.command || []),
            terminal: entry.runInTerminal === true,
            categories: Array.from(entry.categories || []),
            keywords: Array.from(entry.keywords || []),
            startupWMClass: entry.startupClass || "",
            actions: Array.from(entry.actions || []).map(a => ({ id: a.id, name: a.name, icon: a.icon || "" }))
        };
    }

    function desktopRecords() {
        return DesktopEntries.applications.values
            .filter(entry => entry && entry.noDisplay !== true)
            .map(entry => root.entryRecord(entry));
    }

    function topApplications(limit) {
        const counts = root.usage();
        const list = root.desktopRecords().sort((a, b) => {
            const diff = (counts[b.id] || 0) - (counts[a.id] || 0);
            return diff !== 0 ? diff : a.name.localeCompare(b.name);
        });
        return limit > 0 ? list.slice(0, limit) : list;
    }

    function searchApplications_(query, limit) {
        const needle = String(query || "").toLowerCase().trim();
        const counts = root.usage();
        const scored = [];
        const records = root.desktopRecords();
        for (let i = 0; i < records.length; i++) {
            const app = records[i];
            const name = app.name.toLowerCase();
            let score = -1;
            if (needle === "")
                score = 0;
            else if (name.startsWith(needle))
                score = 300;
            else if (name.indexOf(needle) >= 0)
                score = 200;
            else if ((app.genericName + " " + app.keywords.join(" ") + " " + app.comment).toLowerCase().indexOf(needle) >= 0)
                score = 100;
            if (score >= 0)
                scored.push({ app: app, score: score + Math.min(99, counts[app.id] || 0) });
        }
        scored.sort((a, b) => b.score - a.score || a.app.name.localeCompare(b.app.name));
        const list = scored.map(s => s.app);
        return limit > 0 ? list.slice(0, limit) : list;
    }

    function resolveMany(names) {
        const out = {};
        for (let i = 0; i < (names || []).length; i++) {
            const path = root.themeIcon(names[i]);
            if (path)
                out[names[i]] = path;
        }
        return out;
    }

    function loadApplications(callback) {
        const serial = ++root.applicationLoadSerial;
        call("Application.Top", {limit: 0}, (entries, error) => {
            if (serial !== root.applicationLoadSerial) return;
            if (error) {
                console.warn("AxctlBackend: failed to list applications:", error);
                if (callback) callback([], error);
                return;
            }
            const names = [...new Set((entries || []).map(entry => entry.icon).filter(icon => !!icon))];
            call("Icon.ResolveMany", {names: names, size: 48, scale: 1}, (paths, iconError) => {
                if (serial !== root.applicationLoadSerial) return;
                root.mergeIconPaths(paths);
                const mapped = (entries || []).map(entry => root.mapApplication(entry));
                root.applications = mapped;
                root.applicationsReady = true;
                if (callback) callback(mapped, "");
            });
        });
    }

    function searchApplications(query, callback) {
        const serial = ++root.requestSerial;
        call("Application.Search", {query: query, limit: 10}, (entries, error) => {
            if (serial !== root.requestSerial) return;
            if (error) {
                if (callback) callback([], error);
                return;
            }
            const names = [...new Set((entries || []).map(entry => entry.icon).filter(icon => !!icon))];
            call("Icon.ResolveMany", {names: names, size: 48, scale: 1}, (paths, iconError) => {
                if (serial !== root.requestSerial) return;
                root.mergeIconPaths(paths);
                if (callback) callback((entries || []).map(entry => root.mapApplication(entry)), "");
            });
        });
    }

    function mapApplication(entry) {
        const icon = entry.icon || "application-x-executable";
        return Object.assign({}, entry, {
            icon: icon,
            iconPath: root.imageUrl(root.iconPaths[icon] || entry.iconPath) || "image://icon/" + icon,
            comment: entry.comment || "",
            categories: entry.categories || [],
            execString: entry.exec || "",
            runInTerminal: entry.terminal === true,
            execute: function () { root.launchApplication(entry.id); }
        });
    }

    function resolveIcon(name, size, callback) {
        if (!name) {
            if (callback) callback("");
            return;
        }
        if (Object.prototype.hasOwnProperty.call(root.iconPaths, name)) {
            if (callback) callback(root.iconPaths[name] || "");
            return;
        }
        const path = root.themeIcon(name);
        root.iconPaths[name] = path;
        root.iconPaths = Object.assign({}, root.iconPaths);
        if (callback) callback(path);
    }

    function launchApplication(id, actionId, uris, callback) {
        call("Application.Launch", {id: id, actionId: actionId || "", uris: uris || []}, (result, error) => {
            if (error) console.warn("AxctlBackend: application launch failed:", error);
            else root.loadApplications();
            if (callback) callback(result, error);
        });
    }

    Connections {
        target: DesktopEntries
        function onApplicationsChanged() {
            root.eventReceived("applications.changed", {});
            root.loadApplications();
        }
    }

    // ---- notifications ---------------------------------------------------------

    // Notifications 0xta posts for itself (pomodoro, recordings, config errors).
    // Upstream kept them inside Ambxst's own list instead of the system server.
    property var localNotifications: []
    property int nextLocalId: 1000000000

    property bool dnd: Ryoku.Flags.dnd

    function notificationRecord(n) {
        const popup = (Ryoku.Notifs.popups || []).indexOf(n) >= 0;
        const urgency = n.urgency === NotificationUrgency.Critical ? "critical" : n.urgency === NotificationUrgency.Low ? "low" : "normal";
        return {
            id: n.id,
            appName: n.appName || "",
            appIcon: n.appIcon || "",
            summary: n.summary || "",
            body: n.body || "",
            image: n.image || "",
            time: Ryoku.Notifs.arrivalMs[n.id] || Date.now(),
            urgency: urgency,
            actions: Array.from(n.actions || []).map(a => ({ identifier: a.identifier, text: a.text })),
            popup: popup,
            historyPriority: 0,
            replaceKey: "",
            ownerToken: ""
        };
    }

    function trackedById(id) {
        return (Ryoku.Notifs.tracked || []).find(n => n.id === Number(id)) ?? null;
    }

    function localById(id) {
        return root.localNotifications.find(n => n.id === Number(id)) ?? null;
    }

    function setLocal(list) {
        root.localNotifications = list;
    }

    function notificationEvent(type, raw, extra) {
        const event = Object.assign({ type: type, notification: raw }, extra || {});
        const service = type === "received" ? "notifications.received"
            : type === "action-invoked" ? "notifications.action"
            : type === "closed" ? "notifications.closed" : "notifications.deleted";
        Qt.callLater(() => root.eventReceived(service, event));
    }

    // Ryoku's server list, diffed into axctl's received/closed/deleted events.
    property var knownIds: ({})
    property var popupIds: ({})
    property var dismissedIds: ({})
    property bool primed: false

    function syncNotifications() {
        if (!root.primed) {
            // Notifications.qml loads the current list through Notification.History.
            const known = {};
            const popups = {};
            for (const n of Ryoku.Notifs.tracked || [])
                known[n.id] = true;
            for (const n of Ryoku.Notifs.popups || [])
                popups[n.id] = true;
            root.knownIds = known;
            root.popupIds = popups;
            root.primed = true;
            return;
        }
        const tracked = Ryoku.Notifs.tracked || [];
        const seen = {};
        for (let i = 0; i < tracked.length; i++) {
            const n = tracked[i];
            seen[n.id] = true;
            if (!root.knownIds[n.id])
                root.notificationEvent("received", root.notificationRecord(n));
        }
        for (const id in root.knownIds) {
            if (!seen[id])
                root.notificationEvent("deleted", { id: Number(id) });
        }
        root.knownIds = seen;

        const popups = {};
        const list = Ryoku.Notifs.popups || [];
        for (let i = 0; i < list.length; i++)
            popups[list[i].id] = true;
        for (const id in root.popupIds) {
            if (!popups[id] && seen[id]) {
                const reason = root.dismissedIds[id] ? 2 : 1;
                root.notificationEvent("closed", { id: Number(id) }, { reason: reason });
            }
        }
        root.popupIds = popups;
        root.dismissedIds = ({});
    }

    Connections {
        target: Ryoku.Notifs
        function onTrackedChanged() { root.syncNotifications(); }
        function onPopupsChanged() { root.syncNotifications(); }
    }

    function popupTtlMs(n) {
        return Ryoku.Notifs.popupTtl(n);
    }

    readonly property var methods: ({
        "Application.Top": (p, reply) => reply(root.topApplications(Number(p.limit) || 0)),
        "Application.Search": (p, reply) => reply(root.searchApplications_(p.query, Number(p.limit) || 0)),
        "Application.Launch": (p, reply) => {
            const id = String(p.id || "").replace(/\.desktop$/, "");
            const entry = DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id);
            if (!entry) {
                reply(null, "0xta: no desktop entry " + p.id);
                return;
            }
            const action = p.actionId ? Array.from(entry.actions || []).find(a => a.id === p.actionId) : null;
            Ryoku.AppLaunch.run(entry, action || undefined);
            root.methods["Application.RecordUsage"]({ id: entry.id }, () => {});
            reply({ launched: true });
        },
        "Application.RecordUsage": (p, reply) => {
            if (!StateService.initialized) {
                reply(null, "0xta: state not loaded yet");
                return;
            }
            const counts = Object.assign({}, root.usage());
            counts[p.id] = (counts[p.id] || 0) + 1;
            StateService.set("appUsage", counts);
            reply({ ok: true });
        },
        "Icon.Resolve": (p, reply) => reply({ path: root.themeIcon(p.name) }),
        "Icon.ResolveMany": (p, reply) => reply(root.resolveMany(p.names)),

        "Notification.History": (p, reply) => {
            const out = (Ryoku.Notifs.history || []).map(n => root.notificationRecord(n));
            reply(out.concat(root.localNotifications.map(n => Object.assign({}, n))));
        },
        "Notification.Send": (p, reply) => {
            const raw = Object.assign({}, p, { id: root.nextLocalId++, time: Date.now(), popup: p.popup !== false });
            const kept = p.replaceKey ? root.localNotifications.filter(n => n.replaceKey !== p.replaceKey) : root.localNotifications;
            root.setLocal(kept.concat([raw]));
            root.notificationEvent("received", raw);
            reply({ id: raw.id });
        },
        "Notification.Delete": (p, reply) => {
            const local = root.localById(p.id);
            if (local) {
                root.setLocal(root.localNotifications.filter(n => n !== local));
                root.notificationEvent("deleted", { id: local.id });
            } else {
                const n = root.trackedById(p.id);
                if (n) Ryoku.Notifs.dismiss(n);
            }
            reply({ ok: true });
        },
        "Notification.Dismiss": (p, reply) => {
            const local = root.localById(p.id);
            if (local) {
                local.popup = false;
                root.notificationEvent("closed", { id: local.id }, { reason: 2 });
            } else {
                const n = root.trackedById(p.id);
                if (n) {
                    const marks = Object.assign({}, root.dismissedIds);
                    marks[n.id] = true;
                    root.dismissedIds = marks;
                    Ryoku.Notifs.removePopup(n);
                }
            }
            reply({ ok: true });
        },
        "Notification.Pause": (p, reply) => {
            Ryoku.Notifs.cancelPopupTimeout(Number(p.id));
            reply({ ok: true });
        },
        "Notification.Resume": (p, reply) => {
            const n = root.trackedById(p.id);
            if (n && (Ryoku.Notifs.popups || []).indexOf(n) >= 0) {
                const ttl = root.popupTtlMs(n);
                if (ttl >= 0) {
                    const expiries = Object.assign({}, Ryoku.Notifs.popupExpireAt);
                    expiries[n.id] = Date.now() + ttl;
                    Ryoku.Notifs.popupExpireAt = expiries;
                    Ryoku.Notifs.schedulePopupReap();
                }
            }
            reply({ ok: true });
        },
        "Notification.Action": (p, reply) => {
            const local = root.localById(p.id);
            if (local) {
                root.notificationEvent("action-invoked", { id: local.id }, { actionId: p.actionId });
                reply({ ok: true });
                return;
            }
            const n = root.trackedById(p.id);
            const action = n ? Array.from(n.actions || []).find(a => a.identifier === p.actionId) : null;
            if (!action) {
                reply(null, "0xta: notification " + p.id + " has no action " + p.actionId);
                return;
            }
            action.invoke();
            reply({ ok: true });
        },
        "Notification.Clear": (p, reply) => {
            Ryoku.Notifs.clearAll();
            root.setLocal([]);
            Qt.callLater(() => root.eventReceived("notifications.cleared", {}));
            reply({ ok: true });
        },
        "Notification.DND": (p, reply) => reply({ enabled: Ryoku.Flags.dnd === true }),
        "Notification.SetDND": (p, reply) => {
            Ryoku.Flags.dnd = p.enabled === true;
            reply({ enabled: Ryoku.Flags.dnd === true });
        }
    })

    onDndChanged: Qt.callLater(() => root.eventReceived("notifications.dnd", { enabled: root.dnd }))

    function call(method, params, callback) {
        const handler = root.methods[method];
        if (typeof handler !== "function") {
            const error = "0xta: axctl method '" + method + "' has no Ryoku source";
            console.error(error);
            if (callback) Qt.callLater(() => callback(null, error));
            return;
        }
        Qt.callLater(() => handler(params || {}, (result, error) => {
            if (callback) callback(result === undefined ? null : result, error || "");
        }));
    }

    Component.onCompleted: {
        root.syncNotifications();
        Qt.callLater(() => root.loadApplications());
    }
}
