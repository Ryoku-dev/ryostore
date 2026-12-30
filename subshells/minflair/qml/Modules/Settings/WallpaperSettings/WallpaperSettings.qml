import "Components"
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import "../Components"

AppContainer {
    AppGroup {
        title: "Screen Framing & Cropping"
        icon: "picture-spark"
        showDividers: false

        NativeWallpaperPreview {
        }

        SettingSegmented {
            label: "Scaling Mode"
            description: "How the image fits the lock screen"
            model: [{
                "text": "Crop (Fill)",
                "value": "crop"
            }, {
                "text": "Fit",
                "value": "fit"
            }, {
                "text": "Stretch",
                "value": "stretch"
            }]
            currentValue: HyprlandService.wpResizeMode
            onActivated: (val) => {
                HyprlandService.wpResizeMode = val;
            }
        }

    }

    AppGroup {
        title: "Ryoku Wallpaper"
        icon: "tune"

        SettingRowTemplate {
            label: "Shuffle & Transitions"
            description: "Set in Ryogami's wallpaper settings"

            ThemedButton {
                text: "Open"
                onClicked: Quickshell.execDetached(["ryogami", "wallpaper", "settings"])
            }

        }

    }

}
