import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Ryoku
import "../../../shared"

Item {
    id: root
    property bool open: false
    readonly property bool shown: open
    property string monitor: ""
    property string query: ""

    function fuzzyMatch(haystack, needle) {
        if (!needle) return true;
        if (haystack.indexOf(needle) >= 0) return true;
        let ni = 0;
        for (let hi = 0; hi < haystack.length && ni < needle.length; hi++) {
            if (haystack[hi] === needle[ni]) ni++;
        }
        return ni === needle.length;
    }

    readonly property var entries: {
        const all = DesktopEntries.applications.values || [];
        const q = root.query.trim().toLowerCase();
        const out = [];
        for (let i = 0; i < all.length; i++) {
            const app = all[i];
            if (!app || app.noDisplay) continue;
            if (!q || q.startsWith("=") || q.startsWith(">")) {
                out.push({ app: app, score: 1 });
                continue;
            }
            const name = String(app.name || "").toLowerCase();
            const generic = String(app.genericName || "").toLowerCase();
            const comment = String(app.comment || "").toLowerCase();
            const idStr = String(app.id || "").toLowerCase();
            if (name.startsWith(q)) out.push({ app: app, score: 100 });
            else if (name.indexOf(q) >= 0) out.push({ app: app, score: 75 });
            else if (idStr.indexOf(q) >= 0 || generic.indexOf(q) >= 0) out.push({ app: app, score: 50 });
            else if (comment.indexOf(q) >= 0) out.push({ app: app, score: 30 });
            else if (fuzzyMatch(name, q)) out.push({ app: app, score: 15 });
        }
        if (q && !q.startsWith("=") && !q.startsWith(">")) {
            out.sort((a, b) => b.score - a.score);
        }
        return out.map(x => x.app);
    }

    function show(mon) { monitor = mon || Quickshell.screens[0]?.name || ""; query = ""; open = true; }
    function hide() { open = false; }
    function toggle(mon) { if (shown) hide(); else show(mon); }
    function stateDump() { return JSON.stringify({ shown: shown, monitor: monitor, query: query }); }
    Component.onDestruction: hide()

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: launchWin
            required property var modelData
            screen: modelData
            readonly property bool isTarget: root.shown && root.monitor === modelData.name
            visible: isTarget || body.opacity > 0.01
            color: "transparent"
            implicitWidth: 740
            implicitHeight: 504
            exclusiveZone: 0
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "strata-launcher"
            WlrLayershell.keyboardFocus: isTarget ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            onIsTargetChanged: if (isTarget) Qt.callLater(body.focusSearch)

            StrataLauncherBody {
                id: body
                width: parent.width
                height: parent.height
                y: launchWin.isTarget ? 0 : -16
                scale: launchWin.isTarget ? 1.0 : 0.94
                opacity: launchWin.isTarget ? 1.0 : 0.0
                transformOrigin: Item.Top
                Behavior on y { enabled: !Boolean((Ryoku.Theme && Ryoku.Theme["reduceMotion"]) || false); NumberAnimation { duration: launchWin.isTarget ? 250 : 160; easing.type: launchWin.isTarget ? Easing.OutExpo : Easing.InCubic } }
                Behavior on scale { enabled: !Boolean((Ryoku.Theme && Ryoku.Theme["reduceMotion"]) || false); NumberAnimation { duration: launchWin.isTarget ? 250 : 160; easing.type: launchWin.isTarget ? Easing.OutExpo : Easing.InCubic } }
                Behavior on opacity { enabled: !Boolean((Ryoku.Theme && Ryoku.Theme["reduceMotion"]) || false); NumberAnimation { duration: launchWin.isTarget ? 200 : 140; easing.type: Easing.OutCubic } }

                query: root.query
                entries: root.entries
                onQueryEdited: value => root.query = value
                onLaunchRequested: entry => { Ryoku.AppLaunch.run(entry); root.hide(); }
                onCloseRequested: root.hide()
                Keys.onEscapePressed: root.hide()
            }
        }
    }
}
