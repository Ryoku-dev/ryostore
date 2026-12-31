// Ryoku: Super+. (`ryoku-shell subshell-settings`) opens Tansu's own Settings,
// item.toml `[shell] settingsWindow`. They are a face of the phone, so this
// drives the one phone the subshell runs. With only a Tansu part on there is no
// phone, and Ryoku's page for Tansu opens instead of a dead key.
import QtQuick
import Quickshell
import "services"

Scope {
    readonly property var panel: PhoneLink.panel
    readonly property bool shown: !!panel && panel.settingsOpen && panel.landscape === "settings"

    function show(mon) {
        if (!panel) {
            Quickshell.execDetached(["ryoku-shell", "hub", "open", "subshell-settings/item:tansu"]);
            return;
        }
        panel.openSettings(Array.from(Quickshell.screens).find(s => s.name === mon) ?? null);
    }
    function hide() {
        if (panel)
            panel.close();
    }
    function toggle(mon) {
        if (shown)
            hide();
        else
            show(mon);
    }
}
