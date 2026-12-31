// Python is based on Serpantinum by ilyamiro, AGPL-3.0-or-later.
import QtQuick
import Quickshell
import ".."

// Super+. (`ryoku-shell subshell-settings`) opens Python's own settings window:
// item.toml `[shell] settingsWindow`. It drives the window Python's own buttons
// open (Runtime holds it), so there is never a second one.
Scope {
    readonly property bool shown: Runtime.settingsHost.open

    function show(mon) {
        Runtime.openSettings("");
    }
    function hide() {
        Runtime.closeSettings();
    }
    function toggle(mon) {
        if (shown)
            hide();
        else
            show(mon);
    }
}
