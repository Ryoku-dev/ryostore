pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../../"

// Ryoku: upstream's app theming writes Matugen templates into other apps' configs
// (scripts/theming/apptheme.py over assets/matugen). That is system modification
// outside the user's Ryoku space, so neither runs here. The app list is upstream's
// (assets/matugen/apps), and each app's switch drives what Ryoku already does for it:
//  - "matugen": Ryoku's own Matugen roster (`ryogami settings set matugen.templates`,
//    group by group; GUI apps also need Ryoku's "Theme apps", theme.themeApps);
//  - "bridge": Ryoku's palette bridge integration (`ryoku-hub palette-bridge
//    integration install|remove zen`);
//  - "none": Ryoku does not theme the app; it is listed with that state and its
//    entry explains where to add a template of your own (Ryogami › Colours).
// The state is read once when the App theming tab opens (`ryogami settings get`,
// `ryoku-hub palette-bridge status`) and again after each change; nothing polls.
Item {
    id: root

    readonly property var catalogue: [
        { id: "aerc", name: "aerc", icon: "󰇮", route: "none", target: "" },
        { id: "alacritty", name: "Alacritty", icon: "", route: "matugen", target: "alacritty" },
        { id: "atuin", name: "Atuin", icon: "󰋚", route: "none", target: "" },
        { id: "bat", name: "Bat", icon: "󰭟", route: "none", target: "" },
        { id: "btop", name: "Btop", icon: "󰄪", route: "matugen", target: "btop" },
        { id: "cava", name: "Cava", icon: "󰎈", route: "matugen", target: "cava" },
        { id: "claude-code", name: "Claude Code", icon: "󰚩", route: "none", target: "" },
        { id: "emacs", name: "Emacs", icon: "", route: "none", target: "" },
        { id: "fastfetch", name: "Fastfetch", icon: "󰍹", route: "matugen", target: "fastfetch" },
        { id: "firefox", name: "Firefox (userChrome)", icon: "󰈹", route: "none", target: "" },
        { id: "fish", name: "Fish", icon: "󰈺", route: "matugen", target: "fish" },
        { id: "foot", name: "Foot", icon: "", route: "none", target: "" },
        { id: "fuzzel", name: "Fuzzel", icon: "󰍉", route: "none", target: "" },
        { id: "fzf", name: "fzf", icon: "", route: "none", target: "" },
        { id: "ghostty", name: "Ghostty", icon: "󰊠", route: "matugen", target: "ghostty" },
        { id: "glow", name: "Glow", icon: "", route: "none", target: "" },
        { id: "gtk", name: "GTK", icon: "󰣇", route: "matugen", target: "gtk" },
        { id: "halloy", name: "Halloy", icon: "󰭹", route: "none", target: "" },
        { id: "helix", name: "Helix", icon: "󰘧", route: "none", target: "" },
        { id: "k9s", name: "k9s", icon: "󱃾", route: "none", target: "" },
        { id: "kakoune", name: "Kakoune", icon: "󰘧", route: "none", target: "" },
        { id: "kde", name: "KDE apps", icon: "󰣇", route: "matugen", target: "qt" },
        { id: "kitty", name: "Kitty", icon: "󰄛", route: "matugen", target: "kitty" },
        { id: "konsole", name: "Konsole", icon: "", route: "none", target: "" },
        { id: "lazygit", name: "Lazygit", icon: "󰊢", route: "none", target: "" },
        { id: "lsd", name: "lsd", icon: "", route: "none", target: "" },
        { id: "micro", name: "Micro", icon: "", route: "matugen", target: "micro" },
        { id: "neovim", name: "Neovim", icon: "", route: "none", target: "" },
        { id: "obsidian", name: "Obsidian", icon: "󱓧", route: "matugen", target: "obsidian" },
        { id: "qt", name: "Qt", icon: "󰫾", route: "matugen", target: "qt" },
        { id: "rio", name: "Rio", icon: "", route: "none", target: "" },
        { id: "rofi", name: "Rofi", icon: "󰍉", route: "none", target: "" },
        { id: "spotify-player", name: "spotify-player", icon: "", route: "none", target: "" },
        { id: "starship", name: "Starship", icon: "󰓎", route: "matugen", target: "starship" },
        { id: "sublime", name: "Sublime Text", icon: "", route: "none", target: "" },
        { id: "superfile", name: "Superfile", icon: "󰉋", route: "none", target: "" },
        { id: "tmux", name: "tmux", icon: "", route: "matugen", target: "tmux" },
        { id: "vicinae", name: "Vicinae", icon: "󰍉", route: "none", target: "" },
        { id: "vim", name: "Vim", icon: "", route: "none", target: "" },
        { id: "vscode", name: "VS Code", icon: "󰨞", route: "none", target: "" },
        { id: "wezterm", name: "WezTerm", icon: "", route: "none", target: "" },
        { id: "wofi", name: "Wofi", icon: "󰍉", route: "none", target: "" },
        { id: "yazi", name: "Yazi", icon: "󰇥", route: "matugen", target: "yazi" },
        { id: "zathura", name: "Zathura", icon: "", route: "matugen", target: "zathura" },
        { id: "zellij", name: "Zellij", icon: "", route: "none", target: "" },
        { id: "zen-browser", name: "Zen Browser", icon: "󰈹", route: "bridge", target: "zen" }
    ]

    // Ryoku's core Matugen templates (shell/matugen/config.toml) render whatever
    // "Theme apps" says; the rest (apps.toml) only with it on.
    readonly property var coreGroups: ["kitty", "fish", "btop", "fastfetch", "qt"]

    property var apps: []
    property string userDir: ""
    property bool loaded: false
    readonly property bool busy: actionProcess.running
    readonly property bool listing: listProcess.running

    property var roster: ({})
    property bool themeApps: true
    property var bridge: null
    property bool _listPending: false

    signal applied(var result)
    // Ryoku: an app Ryoku can't theme (or whose bridge isn't running) was switched on.
    signal unavailable(var app)

    function routeLabel(entry) {
        if (entry.route === "matugen") return I18n.t("guide.theme.apps.route.matugen", "Follows Ryoku's colours");
        if (entry.route === "bridge") return I18n.t("guide.theme.apps.route.bridge", "Through Ryoku's palette bridge");
        return I18n.t("guide.theme.apps.route.none", "Ryoku doesn't theme this app");
    }

    function bridgeIntegration(id) {
        let list = root.bridge && Array.isArray(root.bridge.integrations) ? root.bridge.integrations : [];
        return list.find(i => i && i.id === id) || null;
    }

    readonly property bool bridgeReady: !!(root.bridge && root.bridge.installed && root.bridge.sourceReady !== false)
    readonly property bool bridgeRunning: !!(root.bridge && root.bridge.active)

    function enabledFor(entry) {
        if (entry.route === "matugen") {
            if (root.roster[entry.target] === false) return false;
            return root.themeApps || root.coreGroups.indexOf(entry.target) !== -1;
        }
        if (entry.route === "bridge") {
            let integration = root.bridgeIntegration(entry.target);
            return !!(integration && integration.installed);
        }
        return false;
    }

    function issuesFor(entry, enabled) {
        if (entry.route === "none") return [{ code: "not_covered", display: entry.name, file: "", line: "" }];
        if (entry.route === "bridge" && (!root.bridgeReady || (enabled && !root.bridgeRunning))) {
            return [{ code: "bridge_inactive", display: entry.name, file: "", line: "" }];
        }
        return [];
    }

    function rebuild() {
        let out = [];
        for (let i = 0; i < root.catalogue.length; i++) {
            let entry = root.catalogue[i];
            let enabled = root.enabledFor(entry);
            out.push({
                id: entry.id,
                name: entry.name,
                icon: entry.icon,
                route: entry.route,
                target: entry.target,
                installed: true,
                enabled: enabled,
                error: "",
                issues: enabled || entry.route !== "bridge" ? root.issuesFor(entry, enabled) : [],
                hint: "",
                outputs: [root.routeLabel(entry)],
                custom: false,
                builtin: true,
                dir: ""
            });
        }
        root.apps = out;
    }

    function refresh() {
        if (listProcess.running) {
            _listPending = true;
            return;
        }
        listProcess.running = true;
    }

    function apply(force) {
        root.refresh();
    }

    function setEnabled(appId, on) {
        let app = root.apps.find(a => a.id === appId);
        if (!app) return;
        if (app.route === "none" || (app.route === "bridge" && on && !root.bridgeReady)) {
            if (on) root.unavailable(Object.assign({}, app, { issues: root.issuesFor(app, false) }));
            return;
        }
        let next = root.apps.map(a => a.id === appId ? Object.assign({}, a, { enabled: on }) : a);
        root.apps = next;
        if (app.route === "matugen") {
            let roster = Object.assign({}, root.roster);
            roster[app.target] = on;
            root.roster = roster;
            let cmd = "ryogami settings set matugen.templates \"$1\"";
            if (on && !root.themeApps && root.coreGroups.indexOf(app.target) === -1) {
                cmd += " && ryogami settings set theme.themeApps true";
            }
            root._run(["bash", "-c", cmd, "_", JSON.stringify(roster)]);
        } else if (app.route === "bridge") {
            root._run(["ryoku-hub", "palette-bridge", "integration", on ? "install" : "remove", app.target, ""]);
        }
    }

    // Ryoku: upstream opens its user template folder; Ryoku's own templates and the
    // palette bridge are set in Ryogami's Colours settings.
    function openFolder(path) {
        Quickshell.execDetached(["ryogami", "wallpaper", "settings", "colours"]);
    }

    function customize(appId) {
        root.openFolder("");
    }

    function reset(appId) {
        root.openFolder("");
    }

    function _run(command) {
        if (actionProcess.running) return false;
        actionProcess.command = command;
        actionProcess.running = true;
        return true;
    }

    Process {
        id: listProcess
        command: ["bash", "-c",
            "t=$(ryogami settings get matugen.templates 2>/dev/null); a=$(ryogami settings get theme.themeApps 2>/dev/null); b=$(ryoku-hub palette-bridge status 2>/dev/null)\n"
            + "printf '{\"templates\":%s,\"themeApps\":%s,\"bridge\":%s}' \"${t:-null}\" \"${a:-null}\" \"${b:-null}\""]
        stdout: StdioCollector {
            id: listOut
            onStreamFinished: {
                let data = null;
                try { data = JSON.parse(listOut.text); } catch (e) {}
                if (data) {
                    root.roster = (data.templates && typeof data.templates === "object") ? data.templates : {};
                    root.themeApps = data.themeApps !== false;
                    root.bridge = (data.bridge && typeof data.bridge === "object") ? data.bridge : null;
                }
                root.rebuild();
                root.loaded = true;
            }
        }
        onExited: {
            if (root._listPending) {
                root._listPending = false;
                listProcess.running = true;
            }
        }
    }

    Process {
        id: actionProcess
        onExited: function(exitCode) {
            root.applied({ ok: exitCode === 0 });
            root.refresh();
        }
    }
}
