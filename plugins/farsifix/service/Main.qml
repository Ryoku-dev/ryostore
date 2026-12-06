pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import Ryoku.PluginKit.Singletons

Item {
    id: svc

    property var pluginApi
    readonly property var settings: pluginApi ? pluginApi.pluginSettings : null
    readonly property int pollInterval: Math.max(400, Number(settings ? (settings.pollMs ?? 1000) : 1000))
    readonly property string scriptPath: pluginApi ? (pluginApi.pluginDir + "/bin/farsifix") : ""
    readonly property string daemonPath: pluginApi ? (pluginApi.pluginDir + "/bin/farsifix-daemon") : ""

    property string layout: "EN"
    property string keymap: "English (US)"
    property bool layoutAlert: true
    property string defaultLayout: "en"
    property var rules: []
    property var openApps: []
    readonly property int cornerRadius: {
        var r = Config.islandRestCorner > 0 ? Config.islandRestCorner : Config.frameRadius;
        return Math.max(4, Math.min(12, Math.round(Number(r || 6))));
    }
    property string clipSource: ""
    property string clipConverted: ""
    property string direction: ""

    function runAction(args) {
        if (!svc.scriptPath)
            return;
        actionProc.running = false;
        actionProc.command = ["python3", svc.scriptPath].concat(args);
        actionProc.running = true;
    }

    function refresh() {
        if (!svc.scriptPath || statusProc.running)
            return;
        statusProc.command = ["python3", svc.scriptPath, "status"];
        statusProc.running = true;
    }

    function refreshPanel() {
        if (!svc.scriptPath || clipProc.running)
            return;
        clipProc.command = ["python3", svc.scriptPath, "panel-status"];
        clipProc.running = true;
    }

    function setLanguage(target) {
        svc.layout = (target === "fa") ? "FA" : "EN";
        svc.runAction(["toggle", target]);
    }

    function toggleAlert() {
        var next = !svc.layoutAlert;
        svc.layoutAlert = next;
        svc.runAction(["set-alert", next ? "on" : "off"]);
    }

    function setDefaultLayout(target) {
        svc.defaultLayout = (target === "fa") ? "fa" : "en";
        svc.runAction(["set-default", svc.defaultLayout]);
    }

    function setRule(cls, lay, mode) {
        if (!cls || cls.trim().length === 0)
            return;
        svc.runAction(["set-rule", cls.trim().toLowerCase(), lay, mode]);
    }

    function deleteRule(cls) {
        if (!cls)
            return;
        svc.runAction(["del-rule", cls]);
    }

    function fixClipboard() {
        svc.runAction(["fix"]);
    }

    function applyStatusJson(text, includePanel) {
        try {
            var d = JSON.parse(text);
            if (d.layout !== undefined)
                svc.layout = d.layout || "EN";
            if (d.keymap !== undefined)
                svc.keymap = d.keymap || "English (US)";
            if (d.alert !== undefined)
                svc.layoutAlert = d.alert !== false;
            if (d.defaultLayout !== undefined)
                svc.defaultLayout = (d.defaultLayout === "fa") ? "fa" : "en";
            if (d.rules !== undefined)
                svc.rules = d.rules || [];
            if (d.openApps !== undefined)
                svc.openApps = d.openApps || [];
            if (d.source !== undefined) {
                svc.clipSource = d.source || "";
                svc.clipConverted = d.converted || "";
                svc.direction = d.direction || "";
            }
        } catch (e) {
        }
    }

    Component.onCompleted: {
        svc.refresh();
        svc.ensureDaemon();
    }
    onScriptPathChanged: svc.refresh()
    onDaemonPathChanged: svc.ensureDaemon()

    Timer {
        interval: svc.pollInterval
        running: svc.scriptPath.length > 0
        repeat: true
        onTriggered: svc.refresh()
    }

    function ensureDaemon() {
        if (!svc.daemonPath || daemonProc.running)
            return;
        daemonProc.command = ["python3", svc.daemonPath];
        daemonProc.running = true;
    }

    Process {
        id: daemonProc
    }

    Process {
        id: statusProc
        stdout: StdioCollector {
            onStreamFinished: svc.applyStatusJson(this.text, false)
        }
    }

    Process {
        id: clipProc
        stdout: StdioCollector {
            onStreamFinished: svc.applyStatusJson(this.text, true)
        }
    }

    Process {
        id: actionProc
        stdout: StdioCollector {
            onStreamFinished: {
                if (this.text.trim().length > 0)
                    svc.applyStatusJson(this.text, true);
                else
                    svc.refreshPanel();
            }
        }
    }
}
