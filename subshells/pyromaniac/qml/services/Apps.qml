/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Desktop entries, fuzzy search and a small launch-count memory.
Singleton {
    id: apps

    // Ryoku: AppLaunch.run(entry) so terminal apps get a terminal.
    property var hostLaunch: null
    // Ryoku: Icons.path(iconName, fallback) -> file:// URL
    property var hostIconPath: null
    // Ryoku: Icons.appIcon(appId) -> file:// URL
    property var hostAppIcon: null

    readonly property var all: {
        var list = DesktopEntries.applications ? DesktopEntries.applications.values : [];
        return list.filter(function(e) { return e && !e.noDisplay; })
            .slice().sort(function(a, b) { return String(a.name).localeCompare(String(b.name)); });
    }

    readonly property string statePath: {
        var st = Quickshell.env("XDG_STATE_HOME");
        if (!st || st.length === 0) st = Quickshell.env("HOME") + "/.local/state";
        return st + "/pyromaniac/launches.json";
    }

    property var counts: ({})

    function score(entry, q) {
        var name = String(entry.name || "").toLowerCase();
        var hay = name + " " + String(entry.genericName || "").toLowerCase() + " "
            + String((entry.keywords || []).join(" ")).toLowerCase() + " " + String(entry.id || "").toLowerCase();
        var boost = Math.min(30, (apps.counts[entry.id] || 0) * 3);
        if (q.length === 0) return 1 + boost;
        if (name === q) return 1000 + boost;
        if (name.indexOf(q) === 0) return 600 + boost - name.length;
        var w = name.split(/[\s\-_.]+/);
        for (var i = 0; i < w.length; ++i) if (w[i].indexOf(q) === 0) return 450 + boost - name.length;
        if (name.indexOf(q) >= 0) return 300 + boost - name.indexOf(q);
        if (hay.indexOf(q) >= 0) return 150 + boost;
        // subsequence
        var j = 0, gaps = 0, last = -1;
        for (var k = 0; k < hay.length && j < q.length; ++k) {
            if (hay[k] === q[j]) { if (last >= 0) gaps += k - last - 1; last = k; j++; }
        }
        return j === q.length ? Math.max(1, 100 - gaps) : 0;
    }

    function search(query) {
        var q = String(query || "").trim().toLowerCase();
        var scored = [];
        var list = apps.all;
        for (var i = 0; i < list.length; ++i) {
            var s = score(list[i], q);
            if (s > 0) scored.push({ e: list[i], s: s });
        }
        scored.sort(function(a, b) { return b.s - a.s || String(a.e.name).localeCompare(String(b.e.name)); });
        return scored.map(function(x) { return x.e; });
    }

    function icon(entry) {
        if (!entry) return "";
        const name = String(entry.icon || "");
        if (typeof hostIconPath === "function") {
            const p = hostIconPath(name, "application-x-executable");
            if (p && p.length > 0) return p;
        }
        return Quickshell.iconPath(name, "application-x-executable");
    }

    function iconForAppId(appId) {
        const id = String(appId || "").trim();
        if (id.length === 0) return "";
        if (typeof hostAppIcon === "function") {
            const p = hostAppIcon(id);
            if (p && p.length > 0) return p;
        }
        if (DesktopEntries.heuristicLookup) {
            const found = DesktopEntries.heuristicLookup(id);
            if (found) return icon(found);
        }
        return Quickshell.iconPath(id.toLowerCase(), "application-x-executable");
    }

    function launch(entry) {
        if (!entry) return;
        var c = Object.assign({}, apps.counts);
        c[entry.id] = (c[entry.id] || 0) + 1;
        apps.counts = c;
        store.setText(JSON.stringify(c));
        if (typeof hostLaunch === "function") hostLaunch(entry);
        else entry.execute();
    }

    FileView {
        id: store
        path: apps.statePath
        printErrors: false
        atomicWrites: true
        onLoaded: { try { apps.counts = JSON.parse(text()) || {}; } catch (e) { apps.counts = {}; } }
        onLoadFailed: Quickshell.execDetached(["mkdir", "-p", apps.statePath.replace(/\/[^/]*$/, "")])
    }
}
