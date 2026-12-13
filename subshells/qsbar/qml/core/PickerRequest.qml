pragma Singleton

import QtQuick
import Quickshell

// The picker mode the bar last asked for ("wallpaper" or "theme"). The bar
// sets it before it calls Ryoku's wallpaper-picker route; qsbar's own picker
// takes it when the route opens it, and every other opening is a wallpaper.
Singleton {
    id: root

    property string mode: "wallpaper"

    function take() {
        const asked = root.mode === "theme" ? "theme" : "wallpaper"
        root.mode = "wallpaper"
        return asked
    }
}
