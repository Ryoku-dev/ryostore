pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Which 0xta parts the user has selected, so the faithful unified panel can
// host a part inline (the island's morph, the dock inside the panel) only
// when that part is 0xta's own, and hand everything else to Ryoku's routes.
Singleton {
    id: root

    readonly property string itemId: "oxta"

    // The whole 0xta desktop is selected (Desktop > Subshells, or its preset).
    readonly property bool full: Ryoku.Shells.subshell === root.itemId
    // The 0xta bar is the active bar, alone or as part of the whole desktop.
    readonly property bool barActive: Ryoku.Shells.active === root.itemId

    // Ambxst module names (Visibilities.moduleNames) -> Ryoku component kind.
    readonly property var moduleKinds: ({
        "launcher": "launcher",
        "dashboard": "sidebar",
        "overview": "overview",
        "powermenu": "powerMenu"
    })
    // Ambxst module names -> the Ryoku route that opens whatever the user selected.
    readonly property var moduleRoutes: ({
        "launcher": "launcher",
        "dashboard": "sidebar-left",
        "overview": "overview",
        "powermenu": "power",
        "tools": "screenshot"
    })

    // The launcher is selected in launcher.json, which Shells.selected() does not read.
    property string launcherVariant: ""
    FileView {
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/ryoku/launcher.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const parsed = JSON.parse(text() || "{}");
                root.launcherVariant = typeof parsed.variant === "string" ? parsed.variant : "";
            } catch (e) {
                root.launcherVariant = "";
            }
        }
        onLoadFailed: root.launcherVariant = ""
    }

    // True when the selected contribution of `kind` belongs to this item.
    function mine(kind) {
        if (kind === "bar")
            return root.barActive;
        if (kind === "launcher")
            return root.launcherVariant.length > 0 && Ryoku.Shells.contributions("launcher")
                .some(c => c.id === root.launcherVariant && c.itemId === root.itemId);
        const selected = Ryoku.Shells.selected(kind);
        return selected !== null && selected.item === root.itemId;
    }

    // The unified panel shows the part inline: the whole desktop is selected
    // and the part the user picked for that kind is 0xta's own.
    function hosted(kind) {
        return root.full && root.barActive && root.mine(kind);
    }

    function kindFor(moduleName) {
        return root.moduleKinds[moduleName] ?? "";
    }

    function routeFor(moduleName) {
        return root.moduleRoutes[moduleName] ?? "";
    }
}
