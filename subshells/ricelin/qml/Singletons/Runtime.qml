pragma Singleton
import QtQuick
import Quickshell
import shell.services as Platform

Singleton {
    id: root

    property int barUsers: 0
    property int launcherUsers: 0
    readonly property bool inUse: barUsers > 0 || launcherUsers > 0

    // The running bar's surface router (bar/Main.qml registers its primary
    // scene: openSurface, openSurfaceOn(mon, surface), close()); null while
    // Ricelin's bar is not the one running.
    property var router: null

    // Pill surfaces that are also desktop parts, by surface name: the kind the
    // user picks them under and the Ryoku route that opens the chosen one.
    readonly property var parts: ({
        clipboard: { kind: "clipboard", route: "clipboard" },
        wallpaper: { kind: "wallpaperPicker", route: "wallpaper-picker" },
        power: { kind: "powerMenu", route: "power" },
        keybinds: { kind: "cheatsheet", route: "cheatsheet" }
    })

    // True while the user's choice for `kind` is one of Ricelin's own parts.
    function owns(kind) {
        const chosen = Platform.Shells.selected(kind);
        return chosen !== null && chosen.item === "ricelin";
    }

    // The pill's volume/brightness flash and its notification toasts are the
    // ricelin-osd and ricelin-toast parts; anything else chosen draws them.
    readonly property bool ownsOsd: root.owns("osd")
    readonly property bool ownsToasts: root.owns("notification")

    // Sends a part's surface to Ryoku's route when another design is chosen for
    // its kind; false when the pill keeps it (Ricelin's own part, or no part).
    function routeAway(surface, mon) {
        const part = root.parts[surface];
        if (!part || root.owns(part.kind))
            return false;
        Platform.ShellState.requestSurfaceActive(part.route, mon || "");
        return true;
    }
}
