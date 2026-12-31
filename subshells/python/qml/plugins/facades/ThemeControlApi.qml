import QtQuick
import Quickshell
import "../../"

QtObject {
    function setPreset(name) {
        Quickshell.execDetached(["ryoku-shell", "shells", "apply", "python", String(name)]);
    }

    // Ryoku: wallpaper colours follow Ryoku's theme settings, not a plugin.
    function setMatugen(enabled) {}

    function setIcons(theme) {
        IconTheme.use(theme);
    }
}
