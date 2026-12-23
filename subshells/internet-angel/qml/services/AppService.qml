/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: apps

    readonly property var allEntries: DesktopEntries.applications ? DesktopEntries.applications.values : []

    // Safe arithmetic evaluator (no eval / Function)
    function evaluateMath(raw) {
        var s = String(raw || "").replace(/\s+/g, "");
        if (s.length < 3 || !/^[0-9+\-*/().]+$/.test(s) || !/[+\-*/]/.test(s)) return "";
        var pos = 0;
        function parseExpr() {
            var val = parseTerm();
            while (pos < s.length && (s[pos] === "+" || s[pos] === "-")) {
                var op = s[pos++];
                var rhs = parseTerm();
                val = op === "+" ? (val + rhs) : (val - rhs);
            }
            return val;
        }
        function parseTerm() {
            var val = parseFactor();
            while (pos < s.length && (s[pos] === "*" || s[pos] === "/")) {
                var op = s[pos++];
                var rhs = parseFactor();
                if (op === "/" && rhs === 0) return NaN;
                val = op === "*" ? (val * rhs) : (val / rhs);
            }
            return val;
        }
        function parseFactor() {
            if (pos < s.length && s[pos] === "-") { pos++; return -parseFactor(); }
            if (pos < s.length && s[pos] === "+") { pos++; return parseFactor(); }
            if (pos < s.length && s[pos] === "(") {
                pos++;
                var v = parseExpr();
                if (pos < s.length && s[pos] === ")") pos++;
                return v;
            }
            var start = pos;
            while (pos < s.length && ((s[pos] >= "0" && s[pos] <= "9") || s[pos] === ".")) pos++;
            if (start === pos) return NaN;
            return parseFloat(s.slice(start, pos));
        }
        var res = parseExpr();
        if (pos !== s.length || !isFinite(res)) return "";
        return Number(res.toFixed(6)).toString();
    }

    function search(query) {
        var q = String(query || "").trim().toLowerCase();
        var list = allEntries || [];
        var scored = [];
        for (var i = 0; i < list.length; ++i) {
            var e = list[i];
            if (!e || e.noDisplay) continue;
            var name = String(e.name || "");
            if (name.length === 0) continue;
            var generic = String(e.genericName || "");
            var comment = String(e.comment || "");
            var hay = (name + " " + generic + " " + comment + " " + String(e.id || "")).toLowerCase();
            var score = 0;
            if (q.length === 0) {
                score = 1;
            } else if (name.toLowerCase().indexOf(q) === 0) {
                score = 100;
            } else if (name.toLowerCase().indexOf(q) !== -1) {
                score = 70;
            } else if (hay.indexOf(q) !== -1) {
                score = 40;
            } else {
                continue;
            }
            scored.push({ entry: e, name: name, comment: comment || generic, icon: String(e.icon || ""), score: score });
        }
        scored.sort(function(a, b) {
            if (b.score !== a.score) return b.score - a.score;
            return a.name.localeCompare(b.name);
        });
        return scored.slice(0, 48);
    }

    function launch(entry) {
        if (!entry) return;
        if (typeof entry.execute === "function") {
            entry.execute();
        }
    }

    function findById(idStr) {
        if (!idStr) return null;
        var needle = String(idStr).toLowerCase().replace(/\.desktop$/, "");
        var list = allEntries || [];
        for (var i = 0; i < list.length; ++i) {
            var e = list[i];
            if (!e) continue;
            var eid = String(e.id || "").toLowerCase().replace(/\.desktop$/, "");
            if (eid === needle || String(e.name || "").toLowerCase() === needle) return e;
        }
        return null;
    }
}
