pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: svc

    property var pluginApi
    property var items: []
    property string downloadDir: ""
    property string error: ""
    property bool refreshing: false
    property bool truncated: false
    property int total: 0
    property int scanCap: 4000

    // Settings are untrusted data: keep them to a known allowlist and range.
    readonly property string sortBy: {
        const value = pluginApi?.pluginSettings?.sortBy ?? "newest";
        return ["newest", "oldest", "name", "largest", "smallest"].includes(value)
            ? value : "newest";
    }
    readonly property int limit: {
        const value = Number(pluginApi?.pluginSettings?.limit ?? 10);
        return Number.isFinite(value) ? Math.max(5, Math.min(30, Math.trunc(value))) : 10;
    }
    readonly property bool showCount: pluginApi?.pluginSettings?.showCount ?? true
    readonly property int count: svc.total

    function refresh() {
        if (svc.refreshing || !svc.pluginApi || !svc.pluginApi.pluginDir)
            return;
        svc.error = "";
        svc.refreshing = true;
        listing.running = true;
    }

    function apply(line) {
        try {
            const data = JSON.parse(String(line));
            svc.downloadDir = typeof data.dir === "string" ? data.dir : "";
            svc.items = Array.isArray(data.items) ? data.items : [];
            const total = Number(data.total);
            svc.total = Number.isFinite(total) && total >= 0
                ? Math.trunc(total) : svc.items.length;
            const cap = Number(data.scanCap);
            svc.scanCap = Number.isFinite(cap) && cap > 0 ? Math.trunc(cap) : 4000;
            svc.truncated = data.truncated === true;
            svc.error = data.error ? String(data.error) : "";
        } catch (e) {
            svc.items = [];
            svc.total = 0;
            svc.truncated = false;
            svc.error = "Could not read the Downloads folder.";
        }
    }

    // Defence in depth: only hand xdg-open paths the scanner reported inside
    // the Downloads directory, and only as a separate argv element.
    function allowedPath(path) {
        if (typeof path !== "string" || !path || !path.startsWith("/"))
            return false;
        const dir = svc.downloadDir.replace(/\/+$/, "");
        return dir === "" || path === dir || path.startsWith(dir + "/");
    }

    function openFile(path) {
        if (svc.allowedPath(path))
            Quickshell.execDetached(["xdg-open", path]);
    }

    function openFolder() {
        if (svc.allowedPath(svc.downloadDir))
            Quickshell.execDetached(["xdg-open", svc.downloadDir]);
    }

    Process {
        id: listing
        command: svc.pluginApi && svc.pluginApi.pluginDir
            ? [svc.pluginApi.pluginDir + "/bin/recent-downloads"] : []
        running: false
        stdout: SplitParser {
            onRead: line => svc.apply(line)
        }
        stderr: SplitParser {
            onRead: line => console.warn("Recent Downloads:", line)
        }
        onExited: (code, status) => {
            svc.refreshing = false;
            if (code !== 0 && svc.error === "")
                svc.error = "Could not read the Downloads folder.";
        }
    }
}
