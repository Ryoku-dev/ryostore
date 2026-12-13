import QtQuick
import "../Singletons"

AppPage {
    pageId: "wallpaper"
    function reset() { Flags.wallpaperDir = ""; Flags.randomScope = "all"; }
    AppGroup {
        title: "Wallpaper strip"
        AppRow { label: "Wallpaper folder"; sub: "Empty follows Ryogami's wallpaper folder"; key: "wallpaper.folder"
            AppField { text: Flags.wallpaperDir; placeholder: "Ryogami folder"; onAccepted: v => Flags.wallpaperDir = v }
        }
        AppRow { label: "Random wallpaper"; sub: "Which monitors a random pick repaints"; key: "wallpaper.random"
            AppSeg { options: [{label:"Every monitor",value:"all"},{label:"Under pointer",value:"cursor"}]; value: Flags.randomScope; onPicked: v => Flags.randomScope = v }
        }
    }
}
