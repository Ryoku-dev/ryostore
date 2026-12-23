/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

QtObject {
    id: notifs

    property var hostNotifs: null
    readonly property bool usingHost: !!hostNotifs

    property bool _localDnd: false
    property var _localPopups: []
    property var _localHistory: []

    signal notificationArrived(string appName, string summary, string body)

    readonly property bool dnd: usingHost ? !!hostNotifs.dnd : _localDnd

    readonly property var popups: {
        if (usingHost) {
            var p = hostNotifs.popups || hostNotifs.activePopups || [];
            return p;
        }
        return _localPopups;
    }

    readonly property var history: {
        if (usingHost) {
            var h = hostNotifs.history || hostNotifs.list || hostNotifs.notifications || [];
            return h;
        }
        return _localHistory;
    }

    readonly property int unreadCount: history ? history.length : 0

    function setDnd(next) {
        if (usingHost) {
            hostNotifs.dnd = !!next;
        } else {
            _localDnd = !!next;
        }
    }

    function toggleDnd() {
        setDnd(!dnd);
    }

    function removePopup(n) {
        if (!n) return;
        if (usingHost && typeof hostNotifs.removePopup === "function") {
            hostNotifs.removePopup(n);
            return;
        }
        var out = [];
        for (var i = 0; i < _localPopups.length; ++i) {
            if (_localPopups[i] !== n) out.push(_localPopups[i]);
        }
        _localPopups = out;
    }

    function dismiss(n) {
        if (!n) return;
        if (usingHost) {
            if (typeof hostNotifs.dismiss === "function") hostNotifs.dismiss(n);
            else if (typeof n.dismiss === "function") n.dismiss();
            return;
        }
        removePopup(n);
        var out = [];
        for (var i = 0; i < _localHistory.length; ++i) {
            if (_localHistory[i] !== n) out.push(_localHistory[i]);
        }
        _localHistory = out;
        if (typeof n.dismiss === "function") n.dismiss();
    }

    function clearAll() {
        if (usingHost) {
            if (typeof hostNotifs.clearAll === "function") hostNotifs.clearAll();
            else if (typeof hostNotifs.dismissAll === "function") hostNotifs.dismissAll();
            return;
        }
        _localPopups = [];
        _localHistory = [];
    }

    function activateRaw(n) {
        if (!n) return;
        if (n.actions && n.actions.length > 0 && typeof n.actions[0].invoke === "function") {
            n.actions[0].invoke();
        }
    }

    function invokeRawAction(n, act) {
        if (act && act.raw && typeof act.raw.invoke === "function") {
            act.raw.invoke();
        } else if (act && typeof act.invoke === "function") {
            act.invoke();
        }
    }

    // Standalone notification server (only active outside Ryoku!)
    readonly property Loader _serverLoader: Loader {
        active: !Runtime.isRyoku && !notifs.usingHost
        sourceComponent: NotificationServer {
            bodySupported: true
            actionsSupported: true
            imageSupported: true
            onNotification: function(n) {
                if (!n) return;
                n.tracked = true;
                var hist = notifs._localHistory.slice(0);
                hist.unshift(n);
                if (hist.length > 40) hist.pop();
                notifs._localHistory = hist;
                if (!notifs._localDnd) {
                    var pops = notifs._localPopups.slice(0);
                    pops.unshift(n);
                    if (pops.length > 4) pops.pop();
                    notifs._localPopups = pops;
                }
                notifs.notificationArrived(
                    String(n.appName || "System"),
                    String(n.summary || ""),
                    String(n.body || "")
                );
            }
        }
    }
}
