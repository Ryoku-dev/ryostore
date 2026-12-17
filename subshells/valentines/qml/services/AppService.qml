/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: appSvc

    readonly property var allApps: {
        var raw = DesktopEntries.applications.values || [];
        var list = [];
        for (var i = 0; i < raw.length; ++i) {
            var a = raw[i];
            if (!a || a.noDisplay) continue;
            list.push(a);
        }
        list.sort(function(x, y) {
            return String(x.name || "").localeCompare(String(y.name || ""));
        });
        return list;
    }

    function findById(appId) {
        if (!appId) return null;
        var needle = String(appId).toLowerCase();
        var list = allApps;
        for (var i = 0; i < list.length; ++i) {
            var id = String(list[i].id || "").toLowerCase();
            var name = String(list[i].name || "").toLowerCase();
            if (id === needle || id === needle + ".desktop" || name === needle) return list[i];
        }
        for (var j = 0; j < list.length; ++j) {
            var id2 = String(list[j].id || "").toLowerCase();
            if (id2.indexOf(needle) >= 0) return list[j];
        }
        return null;
    }

    function launch(entry) {
        if (!entry) return;
        if (entry.id || entry.name) {
            Settings.recordLauncherRecent(entry.id || entry.name);
        }
        if (typeof entry.execute === "function") {
            entry.execute();
        }
    }

    function launchId(appId) {
        var entry = findById(appId);
        if (entry) {
            launch(entry);
        } else if (appId && appId.length > 0) {
            Quickshell.execDetached(["sh", "-c", String(appId)]);
        }
    }

    function evalMath(expr) {
        var clean = String(expr || "").trim();
        if (clean.indexOf("=") === 0) clean = clean.slice(1).trim();
        if (clean.length === 0) return "";
        if (!/^[0-9+\-*/().%\s^]+$/.test(clean)) return "";
        var s = clean.replace(/\s+/g, "");
        var pos = 0;
        function parseExpr() {
            var left = parseTerm();
            while (pos < s.length && (s[pos] === "+" || s[pos] === "-")) {
                var op = s[pos++];
                var right = parseTerm();
                left = op === "+" ? left + right : left - right;
            }
            return left;
        }
        function parseTerm() {
            var left = parsePow();
            while (pos < s.length && (s[pos] === "*" || s[pos] === "/" || s[pos] === "%")) {
                var op = s[pos++];
                var right = parsePow();
                left = op === "*" ? left * right : (op === "/" ? left / right : left % right);
            }
            return left;
        }
        function parsePow() {
            var base = parseUnary();
            if (pos < s.length && s[pos] === "^") {
                pos++;
                return Math.pow(base, parsePow());
            }
            return base;
        }
        function parseUnary() {
            if (pos < s.length && s[pos] === "+") { pos++; return parseUnary(); }
            if (pos < s.length && s[pos] === "-") { pos++; return -parseUnary(); }
            return parsePrimary();
        }
        function parsePrimary() {
            if (pos < s.length && s[pos] === "(") {
                pos++;
                var v = parseExpr();
                if (pos >= s.length || s[pos] !== ")") return NaN;
                pos++;
                return v;
            }
            var start = pos;
            while (pos < s.length && ((s[pos] >= "0" && s[pos] <= "9") || s[pos] === ".")) pos++;
            if (pos === start) return NaN;
            return parseFloat(s.slice(start, pos));
        }
        try {
            var val = parseExpr();
            if (pos === s.length && typeof val === "number" && isFinite(val)) {
                return Number(val.toFixed(6)).toString();
            }
        } catch (e) {}
        return "";
    }

    function searchApps(query, limit) {
        var q = String(query || "").trim().toLowerCase();
        var cap = limit || 32;
        var list = allApps;
        if (q.length === 0) return list.slice(0, cap);

        var scored = [];
        for (var i = 0; i < list.length; ++i) {
            var a = list[i];
            var name = String(a.name || "").toLowerCase();
            var comment = String(a.comment || a.genericName || "").toLowerCase();
            var id = String(a.id || "").toLowerCase();
            var score = 0;
            if (name === q) score = 1000;
            else if (name.indexOf(q) === 0) score = 600;
            else if (name.indexOf(q) > 0) score = 320;
            else if (id.indexOf(q) >= 0) score = 200;
            else if (comment.indexOf(q) >= 0) score = 120;
            else {

                var qi = 0;
                for (var c = 0; c < name.length && qi < q.length; ++c) {
                    if (name[c] === q[qi]) qi++;
                }
                if (qi === q.length) score = 80;
            }
            if (score > 0) scored.push({ entry: a, score: score });
        }
        scored.sort(function(x, y) { return y.score - x.score; });
        return scored.slice(0, cap).map(function(s) { return s.entry; });
    }
}
