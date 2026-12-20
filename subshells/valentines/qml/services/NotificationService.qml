/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: notifs

    property var hostNotifs: null
    property bool _standaloneDnd: false

    readonly property bool dnd: hostNotifs ? Boolean(hostNotifs.dnd) : _standaloneDnd

    function setDnd(value) {
        var next = Boolean(value);
        if (hostNotifs) {
            hostNotifs.dnd = next;
        } else {
            _standaloneDnd = next;
        }
    }

    function toggleDnd() {
        setDnd(!dnd);
    }

    property var _standalonePopups: []
    property var _standaloneHistory: []

    readonly property var popups: {
        if (hostNotifs) {
            var src = hostNotifs.popups || hostNotifs.activePopups || [];
            return _normalizeList(src);
        }
        return _standalonePopups;
    }

    readonly property var history: {
        if (hostNotifs) {
            var src = hostNotifs.history || hostNotifs.list || hostNotifs.notifications || [];
            return _normalizeList(src);
        }
        return _standaloneHistory;
    }

    readonly property int unreadCount: history.length

    function pushStandaloneNotification(n) {
        if (!n) return;
        n.tracked = true;
        var stamp = _nowStamp();
        var item = {
            id: String(n.id),
            appName: String(n.appName || "Notification"),
            desktopEntry: String(n.desktopEntry || ""),
            appIcon: String(n.appIcon || ""),
            summary: String(n.summary || ""),
            body: String(n.body || ""),
            icon: String(n.image || n.appIcon || ""),
            urgency: Number(n.urgency),
            timeStr: stamp,
            time: stamp,
            actions: _extractActions(n),
            raw: n
        };
        _standaloneHistory = [item].concat(_standaloneHistory).slice(0, 40);
        if (!dnd) {
            _standalonePopups = [item].concat(_standalonePopups).slice(0, 4);
            var nid = item.id;
            var t = Qt.createQmlObject('import QtQuick; Timer { repeat: false }', notifs);
            t.interval = n.urgency === NotificationUrgency.Critical ? 8000 : 4200;
            t.triggered.connect(function() {
                notifs.closePopup(nid);
                t.destroy();
            });
            t.start();
        }
    }

    function _extractActions(n) {
        var out = [];
        if (!n || !n.actions) return out;
        var acts = n.actions;
        var len = acts.length !== undefined ? acts.length : 0;
        for (var i = 0; i < len; ++i) {
            var a = acts[i];
            if (!a) continue;
            var label = String(a.text || a.label || a.identifier || "");
            if (label.length === 0) continue;
            out.push({
                identifier: String(a.identifier || i),
                text: label,
                raw: a
            });
        }
        return out;
    }

    function _formatTime(n) {
        if (hostNotifs && typeof hostNotifs.timeLabel === "function") {
            try {
                var lbl = String(hostNotifs.timeLabel(n) || "");
                if (lbl.length > 0) return lbl;
            } catch (e) {}
        }
        return String(n.timeStr || n.time || "");
    }

    function _resolveIcon(n) {
        if (!n) return "";
        var img = String(n.image || "");
        var appIco = String(n.appIcon || "");
        if (appIco.indexOf("material:") === 0) return appIco;
        if (hostNotifs && typeof hostNotifs.imageUrl === "function") {
            try {
                if (img.length > 0) {
                    var u1 = String(hostNotifs.imageUrl(img, false) || "");
                    if (u1.length > 0) return u1;
                }
                if (appIco.length > 0) {
                    var u2 = String(hostNotifs.imageUrl(appIco, true) || "");
                    if (u2.length > 0) return u2;
                }
            } catch (e) {}
        }
        var raw = img.length > 0 ? img : appIco;
        if (raw.length === 0) return "";
        if (raw.charAt(0) === "/") return "file://" + raw;
        if (raw.indexOf(":") > 0) return raw;
        return Quickshell.iconPath(raw, true);
    }

    function _normalizeList(rawList) {
        var out = [];
        if (!rawList) return out;
        var len = rawList.length !== undefined ? rawList.length : (rawList.count || 0);
        for (var i = 0; i < len; ++i) {
            var n = rawList[i];
            if (!n) continue;
            var ts = _formatTime(n);
            out.push({
                id: String(n.id !== undefined ? n.id : i),
                appName: String(n.appName || "System"),
                desktopEntry: String(n.desktopEntry || ""),
                appIcon: String(n.appIcon || ""),
                summary: String(n.summary || n.title || ""),
                body: String(n.body || ""),
                icon: _resolveIcon(n),
                urgency: Number(n.urgency !== undefined ? n.urgency : 1),
                timeStr: ts,
                time: ts,
                actions: _extractActions(n),
                raw: n
            });
        }
        return out;
    }

    function _nowStamp() {
        var d = new Date();
        var hh = d.getHours();
        var mm = d.getMinutes();
        return (hh < 10 ? "0" + hh : hh) + ":" + (mm < 10 ? "0" + mm : mm);
    }

    function dismiss(id) {
        var sid = String(id);
        if (hostNotifs) {
            var target = _findRaw(sid);
            if (target) {
                if (typeof hostNotifs.dismiss === "function") hostNotifs.dismiss(target);
                else if (typeof target.dismiss === "function") target.dismiss();
            }
            return;
        }
        var targetLocal = _findStandalone(sid);
        if (targetLocal && targetLocal.raw && typeof targetLocal.raw.dismiss === "function") {
            targetLocal.raw.dismiss();
        }
        _standalonePopups = _standalonePopups.filter(function(x) { return x.id !== sid; });
        _standaloneHistory = _standaloneHistory.filter(function(x) { return x.id !== sid; });
    }

    function dismissHistory(id) {
        dismiss(id);
    }

    function closePopup(id) {
        var sid = String(id);
        if (hostNotifs) {
            var target = _findRaw(sid);
            if (target && typeof hostNotifs.removePopup === "function") hostNotifs.removePopup(target);
            return;
        }
        _standalonePopups = _standalonePopups.filter(function(x) { return x.id !== sid; });
    }

    function clearHistory() {
        if (hostNotifs) {
            if (typeof hostNotifs.clearAll === "function") hostNotifs.clearAll();
            else if (typeof hostNotifs.dismissAll === "function") hostNotifs.dismissAll();
            return;
        }
        var h = _standaloneHistory.slice();
        for (var i = 0; i < h.length; ++i) {
            if (h[i].raw && typeof h[i].raw.dismiss === "function") h[i].raw.dismiss();
        }
        _standalonePopups = [];
        _standaloneHistory = [];
    }

    function clearAll() {
        clearHistory();
    }

    function _shouldFocusForAction(actionObj) {
        if (!actionObj) return true;
        var ident = String(actionObj.identifier || "").trim().toLowerCase();
        var label = String(actionObj.text || actionObj.label || "").trim().toLowerCase();
        if (ident === "default" || ident === "show" || ident === "open" || ident === "view") return true;
        return /^(show|open|view|focus|reveal|go to|switch to|jump to)\b/.test(label);
    }

    function _focusCandidates(meta) {
        var seen = {};
        var list = [];
        function add(val) {
            var s = String(val || "").trim();
            if (s.length === 0) return;
            var low = s.toLowerCase();
            if (seen[low]) return;
            seen[low] = true;
            list.push(s);
        }
        var de = meta && meta.desktopEntry ? String(meta.desktopEntry) : "";
        var an = meta && meta.appName ? String(meta.appName) : "";
        var ai = meta && meta.appIcon ? String(meta.appIcon) : "";
        if (de.length > 0) add(de);
        if (an.length > 0) add(an);
        if (ai.length > 0 && ai.charAt(0) !== "/" && ai.indexOf(":") < 0) add(ai);
        if (de.length > 0) {
            var e1 = AppService.findById(de);
            if (e1) {
                add(e1.id);
                if (e1.startupClass) add(e1.startupClass);
                if (e1.startupWMClass) add(e1.startupWMClass);
            }
        }
        if (an.length > 0) {
            var e2 = AppService.findById(an);
            if (e2) {
                add(e2.id);
                if (e2.startupClass) add(e2.startupClass);
                if (e2.startupWMClass) add(e2.startupWMClass);
            }
        }
        return list;
    }

    function focusAppFor(meta) {
        if (!meta) return false;
        var cands = _focusCandidates(meta);
        var wins = WmBridge.windows || [];
        var summaryLow = String(meta.summary || "").toLowerCase();
        var appLow = String(meta.appName || "").toLowerCase();

        var best = null;
        var bestScore = -1;
        for (var i = 0; i < wins.length; ++i) {
            var w = wins[i];
            if (!w || !w.appId) continue;
            var wid = String(w.appId);
            var widLow = wid.toLowerCase();
            var wTitleLow = String(w.title || "").toLowerCase();
            var score = 0;

            for (var c = 0; c < cands.length; ++c) {
                var cand = cands[c];
                var candLow = cand.toLowerCase().replace(/\.desktop$/, "");
                if (candLow.length === 0) continue;
                if (DockService.sameId(cand, wid)) {
                    score = Math.max(score, 100 - c);
                } else if (candLow.length >= 3 && widLow.length >= 3
                        && (widLow.indexOf(candLow) >= 0 || candLow.indexOf(widLow) >= 0)) {
                    score = Math.max(score, 60 - c);
                }
            }
            if (score <= 0) continue;
            if (summaryLow.length >= 3 && wTitleLow.indexOf(summaryLow) >= 0) score += 25;
            else if (appLow.length >= 3 && wTitleLow.indexOf(appLow) >= 0) score += 15;
            if (w.focused) score += 5;

            if (score > bestScore) {
                bestScore = score;
                best = w;
            }
        }
        if (best) {
            WmBridge.focusWindow(best.id);
            return true;
        }
        return false;
    }

    property var _pendingFocusMeta: null
    readonly property Timer _focusRetryTimer: Timer {
        id: focusRetryTimer
        interval: 180
        repeat: false
        onTriggered: {
            var meta = notifs._pendingFocusMeta;
            notifs._pendingFocusMeta = null;
            if (meta) notifs.focusAppFor(meta);
        }
    }

    function _metaFromRaw(raw) {
        if (!raw) return null;
        return {
            desktopEntry: String(raw.desktopEntry || ""),
            appName: String(raw.appName || ""),
            appIcon: String(raw.appIcon || ""),
            summary: String(raw.summary || raw.title || "")
        };
    }

    function _metaFromId(id) {
        var sid = String(id);
        for (var i = 0; i < popups.length; ++i) {
            if (popups[i].id === sid) return popups[i];
        }
        for (var j = 0; j < history.length; ++j) {
            if (history[j].id === sid) return history[j];
        }
        return _metaFromRaw(_findRaw(sid));
    }

    function activateRaw(raw) {
        if (!raw) return false;
        var meta = _metaFromRaw(raw);
        var invoked = false;
        var acts = raw.actions || [];
        var chosen = null;
        for (var i = 0; i < acts.length; ++i) {
            var a = acts[i];
            if (!a) continue;
            var ident = String(a.identifier || "").trim().toLowerCase();
            if (ident === "default") { chosen = a; break; }
            if (!chosen && _shouldFocusForAction(a)) chosen = a;
        }
        if (chosen && typeof chosen.invoke === "function") {
            try {
                chosen.invoke();
                invoked = true;
            } catch (e) {}
        }
        var focused = focusAppFor(meta);
        if (!focused && invoked) {
            _pendingFocusMeta = meta;
            focusRetryTimer.restart();
        } else if (!focused && !invoked && meta && meta.desktopEntry) {
            var entry = AppService.findById(meta.desktopEntry);
            if (entry) AppService.launch(entry);
        }
        return focused;
    }

    function invokeRawAction(raw, actionObj) {
        var wantFocus = _shouldFocusForAction(actionObj);
        var invoked = false;
        if (actionObj && actionObj.raw && typeof actionObj.raw.invoke === "function") {
            try { actionObj.raw.invoke(); invoked = true; } catch (e) {}
        } else if (actionObj && typeof actionObj.invoke === "function") {
            try { actionObj.invoke(); invoked = true; } catch (e) {}
        }
        if (!wantFocus) return false;
        var meta = _metaFromRaw(raw);
        var focused = focusAppFor(meta);
        if (!focused && invoked && meta) {
            _pendingFocusMeta = meta;
            focusRetryTimer.restart();
        }
        return focused;
    }

    function activate(id) {
        var meta = _metaFromId(id);
        var raw = (meta && meta.raw) ? meta.raw : _findRaw(String(id));
        if (raw) return activateRaw(raw);
        if (meta) return focusAppFor(meta);
        return false;
    }

    function invokeAction(id, actionObj) {
        var raw = _findRaw(String(id));
        if (!raw) {
            var loc = _findStandalone(String(id));
            raw = loc ? loc.raw : null;
        }
        if (!actionObj && raw && raw.actions && raw.actions.length > 0) {
            actionObj = raw.actions[0];
        }
        return invokeRawAction(raw, actionObj);
    }

    function _findRaw(id) {
        var sid = String(id);
        for (var i = 0; i < history.length; ++i) {
            if (history[i].id === sid) return history[i].raw;
        }
        for (var j = 0; j < popups.length; ++j) {
            if (popups[j].id === sid) return popups[j].raw;
        }
        return null;
    }

    function _findStandalone(id) {
        var sid = String(id);
        for (var i = 0; i < _standaloneHistory.length; ++i) {
            if (_standaloneHistory[i].id === sid) return _standaloneHistory[i];
        }
        return null;
    }
}
