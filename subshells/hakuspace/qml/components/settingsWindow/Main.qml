import QtQuick
import Quickshell
import "../../hakuspace/services"

// Ryoku entry, not upstream code: Super+. (`ryoku-shell subshell-settings`) opens
// HakuSpace's own settings window: item.toml `[shell] settingsWindow`. The bar
// mounts that window, so its own buttons open the same one.
Scope {
    readonly property bool shown: UiState.settingsOpen

    function show(mon) {
        UiState.openSettings(mon || Quickshell.screens[0].name);
    }
    function hide() {
        UiState.closeSettings();
    }
    function toggle(mon) {
        if (shown)
            hide();
        else
            show(mon);
    }
}
