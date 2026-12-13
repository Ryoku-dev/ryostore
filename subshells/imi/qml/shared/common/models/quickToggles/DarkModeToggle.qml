import QtQuick
import Quickshell
import "../../../.."
import "../../../services"
import "../.."
import "../../functions"
import "../../widgets"

QuickToggleModel {
    name: Translation.tr("Dark Mode")
    statusText: Appearance.m3colors.darkmode ? Translation.tr("Dark") : Translation.tr("Light")

    toggled: Appearance.m3colors.darkmode
    icon: "contrast"
    hasMenu: true
    
    mainAction: () => {
        const dark = !Appearance.m3colors.darkmode;
        // The separate wallpaper goes with the mode; the mode is the theme's.
        if (Config.options?.background?.useSeparateLightModeWallpaper) {
            const path = dark ? Config.options.background.wallpaperPath : Config.options.background.lightModeWallpaperPath;
            if (path && path !== "") {
                if (dark)
                    Wallpapers.apply(path, true);
                else
                    Wallpapers.applyLightModeWallpaper(path);
            }
        }
        MaterialThemeLoader.setDarkMode(dark);
    }

    tooltipText: Translation.tr("Dark Mode")
}
