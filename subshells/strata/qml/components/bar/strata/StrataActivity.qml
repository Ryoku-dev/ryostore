import QtQuick

// Event-driven interactive Daybar session tracker: zero Timers, zero disk writes, <100 KB RAM.
// Captures windowId & workspaceId so clicking any past block jumps straight back to that app.
QtObject {
    id: tracker
    property var blocks: []
    property var topApps: []
    property string currentApp: ""
    property string currentTitle: ""
    property var currentWinId: null
    property var currentWsId: null
    property real currentStartMs: Date.now()
    property int totalMinutes: 1

    function isIgnoredApp(rawName) {
        const s = String(rawName || "").toLowerCase();
        return s.indexOf("quickshell") >= 0
            || s.indexOf("ryoku-shell") >= 0
            || s.indexOf("polkit") >= 0
            || s.indexOf("xdg-desktop-portal") >= 0;
    }

    function shortApp(win) {
        if (!win) return "desktop";
        const raw = String(win.appId || win.title || "app").trim();
        if (!raw) return "desktop";
        const clean = raw.split(".").pop().toLowerCase().replace(/^org-|^com-/, "");
        return clean.slice(0, 14) || "app";
    }

    function recordFocus(win, wsId) {
        if (win && isIgnoredApp(win.appId || win.title)) return;

        const now = Date.now();
        const app = shortApp(win);
        const title = String(win?.title || "Desktop");
        const winId = (win && win.id !== undefined && win.id !== null) ? win.id : null;
        const resolvedWs = (wsId !== undefined && wsId !== null && String(wsId) !== "")
            ? wsId
            : ((win && win.workspaceId !== undefined) ? win.workspaceId : null);

        if (currentApp === "") {
            currentApp = app;
            currentTitle = title;
            currentWinId = winId;
            currentWsId = resolvedWs;
            currentStartMs = now;
            rebuild(now);
            return;
        }
        if (app === currentApp) {
            currentTitle = title;
            if (winId !== null) currentWinId = winId;
            if (resolvedWs !== null) currentWsId = resolvedWs;
            rebuild(now);
            return;
        }

        const elapsed = Math.max(5, Math.round((now - currentStartMs) / 1000));
        const next = blocks.filter(b => !b.live);
        if (next.length > 0 && next[next.length - 1].app === currentApp) {
            next[next.length - 1] = {
                app: currentApp,
                title: currentTitle,
                winId: currentWinId,
                wsId: currentWsId,
                sec: next[next.length - 1].sec + elapsed,
                live: false
            };
        } else {
            next.push({
                app: currentApp,
                title: currentTitle,
                winId: currentWinId,
                wsId: currentWsId,
                sec: elapsed,
                live: false
            });
        }
        while (next.length > 6) next.shift();
        blocks = next;
        currentApp = app;
        currentTitle = title;
        currentWinId = winId;
        currentWsId = resolvedWs;
        currentStartMs = now;
        rebuild(now);
    }

    function tick() {
        rebuild(Date.now());
    }

    function rebuild(nowMs) {
        const liveSec = Math.max(10, Math.round((nowMs - currentStartMs) / 1000));
        const out = blocks.filter(b => !b.live);
        out.push({
            app: currentApp || "desktop",
            title: currentTitle || "Desktop",
            winId: currentWinId,
            wsId: currentWsId,
            sec: liveSec,
            live: true
        });
        let sum = 0;
        const agg = {};
        for (let i = 0; i < out.length; i++) {
            const b = out[i];
            sum += b.sec;
            if (!agg[b.app]) agg[b.app] = { app: b.app, sec: 0, live: false, winId: b.winId, wsId: b.wsId };
            agg[b.app].sec += b.sec;
            if (b.winId !== null) agg[b.app].winId = b.winId;
            if (b.wsId !== null) agg[b.app].wsId = b.wsId;
            if (b.live) agg[b.app].live = true;
        }
        const ranked = Object.keys(agg).map(k => agg[k]);
        ranked.sort((a, b) => (b.live ? 1 : 0) - (a.live ? 1 : 0) || (b.sec - a.sec));
        blocks = out;
        topApps = ranked.slice(0, 3);
        totalMinutes = Math.max(1, Math.round(sum / 60));
    }

    function fmtDuration(sec) {
        const s = Math.max(1, Math.round(sec));
        if (s < 60) return s + "s";
        const m = Math.floor(s / 60);
        if (m < 60) return m + "m";
        const h = Math.floor(m / 60);
        const rm = m % 60;
        return h + "h" + (rm > 0 ? rm + "m" : "");
    }
}
