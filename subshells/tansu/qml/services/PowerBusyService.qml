pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter for upstream's PowerBusyService ("is something still working?"
// for the Power menu's warning). Upstream looked for package managers and
// downloads with pgrep while the menu was open; a store item does not look at
// the system's processes, and Ryoku publishes no "busy" state, so nothing is
// reported busy and the Power menu shows no warning.
Singleton {
    id: root

    // The Power menu sets this while it is open.
    property bool watching: false

    // Names of what is running: none known.
    readonly property var running: []
    readonly property bool busy: false
    readonly property var packageTools: ["pacman", "paru", "yay", "apt", "apt-get", "dpkg",
        "dnf", "zypper", "flatpak", "nix", "snap"]
    readonly property string note: ""
}
