import QtQuick
import QtQuick.Layouts
import "../../../common"
import "../../../common/widgets"
import "../../../../services"

ContentSection {
    title: Translation.tr("Wallpaper Theming & Matugen Integration")
    icon: "wallpaper"

    ContentSubsectionLabel {
        text: Translation.tr("Application theming")
    }

    ConfigSwitch {
        buttonIcon: "desktop_windows"
        text: Translation.tr("Shell & utilities")
        checked: Config.options.appearance.wallpaperTheming.enableAppsAndShell
        onCheckedChanged: Config.options.appearance.wallpaperTheming.enableAppsAndShell = checked
    }

    ConfigSwitch {
        buttonIcon: "widgets"
        text: Translation.tr("Qt apps")
        checked: Config.options.appearance.wallpaperTheming.enableQtApps
        onCheckedChanged: Config.options.appearance.wallpaperTheming.enableQtApps = checked
        StyledToolTip {
            text: Translation.tr("Shell & utilities theming must also be enabled")
        }
    }

    ConfigSwitch {
        buttonIcon: "terminal"
        text: Translation.tr("Terminal")
        checked: Config.options.appearance.wallpaperTheming.enableTerminal
        onCheckedChanged: Config.options.appearance.wallpaperTheming.enableTerminal = checked
        StyledToolTip {
            text: Translation.tr("Shell & utilities theming must also be enabled")
        }
    }
}
