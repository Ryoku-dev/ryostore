import QtQuick
import Quickshell
import "../../"

// Ryoku: upstream resolved the engine's current_<screen> file with a Python
// lookup and watched its snapshot; the wallpaper on the first screen is
// Ryogami's, read from the Wallpaper seam (Ryoku.Session and outputs.json).
Item {
    id: root

    property string screenName: (Quickshell.screens && Quickshell.screens.length > 0 && Quickshell.screens[0].name) ? Quickshell.screens[0].name : ""
    property string wallpaperDir: Wallpaper.wallpaperDir
    readonly property string path: Wallpaper.getWallpaperPath(root.screenName)
    readonly property int revision: Wallpaper.revision
    readonly property bool isVideo: {
        let lp = path.toLowerCase();
        return lp.endsWith(".mp4") || lp.endsWith(".mkv") || lp.endsWith(".mov") || lp.endsWith(".webm") || lp.indexOf("000_") !== -1;
    }

    // Ryoku: the seam follows every change, so there is nothing to re-read.
    function refresh() {}
}
