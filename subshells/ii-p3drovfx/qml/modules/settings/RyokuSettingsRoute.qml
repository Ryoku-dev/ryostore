pragma Singleton

import QtQuick
import Quickshell
import "../common"
import "../../services"
import "../../ryoku"
import "../.."

// Ryoku: where ii's Settings pages send what Ryoku runs for the whole desktop.
// Upstream's rows called `qs -c ii ipc`, switchwall, hyprctl, hyprmon, systemctl
// or edited ~/.config/hypr; on Ryoku those rows stay on the page and go through
// Ryoku's owners here: Ryoku Settings pages (`ryoku-shell hub open <page>`),
// Ryogami's settings, Ryoku's shell reload, and ii's own open requests, which
// PanelHost hands to whichever part the user selected.
Singleton {
    id: root

    // Ryoku Settings pages, by the id `ryoku-shell hub open` takes.
    readonly property var hubPages: ({
        "style": "Appearance > Style",
        "window-style": "Appearance > Window style",
        "fonts-icons": "Appearance > Fonts & icons",
        "animations": "Appearance > Animations",
        "lock-screen": "Appearance > Lock screen",
        "notifications": "Desktop > Notifications & pop-ups",
        "sounds": "Desktop > Sounds",
        "window-behaviour": "Windows > Window behaviour",
        "shortcuts": "Windows > Keyboard shortcuts",
        "app-rules": "Windows > App rules",
        "window-manager": "Windows > Window manager",
        "displays": "Devices > Displays",
        "keyboard": "Devices > Keyboard",
        "mouse-touchpad": "Devices > Mouse & touchpad",
        "wifi": "Connections > Wi-Fi & internet",
        "ethernet": "Connections > Ethernet",
        "vpn": "Connections > VPN",
        "bluetooth": "Connections > Bluetooth",
        "phone": "Connections > Phone",
        "default-apps": "Apps > Defaults",
        "startup-apps": "Apps > At sign-in",
        "power": "System > Power & battery",
        "performance": "System > Performance",
        "time-language": "System > Time & language",
        "backup-import": "System > Backup & import",
        "updates": "Updates"
    })

    function hubTitle(page) {
        return Translation.tr("Ryoku Settings > %1").arg(root.hubPages[page] ?? page);
    }

    function openHub(page) {
        RyokuHost.route(["hub", "open", page]);
    }

    // Light or dark for the whole desktop: Ryoku's palette mode, which ii's
    // Appearance follows through MaterialThemeLoader.
    function setDarkMode(dark) {
        Quickshell.execDetached(["ryogami", "settings", "set", "theme.mode", dark ? "dark" : "light"]);
    }

    // ii's wallpaper selector for a target ("desktop", "lockscreen", "lightmode"):
    // ii's own when its part is selected, Ryogami's picker otherwise (PanelHost).
    function openWallpaperSelector(target) {
        if (Config.options.wallpaperSelector.useSystemFileDialog) {
            Wallpapers.openFallbackPicker(Appearance.m3colors.darkmode, target === "lockscreen");
            return;
        }
        if (!GlobalStates.wallpaperSelectorOpen)
            GlobalStates.wallpaperSelectorTarget = target || "desktop";
        GlobalStates.wallpaperSelectorOpen = !GlobalStates.wallpaperSelectorOpen;
    }

    // The desktop reloads ii with the rest of Ryoku's shell.
    function restartShell() {
        RyokuHost.route(["reload"]);
    }
}
