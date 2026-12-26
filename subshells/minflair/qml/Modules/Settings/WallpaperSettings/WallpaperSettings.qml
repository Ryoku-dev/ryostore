import "Components"
import QtQuick
import QtQuick.Layouts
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
            description: "How the image fits the screen"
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

    // Shuffle and transitions are Ryogami's (Ryoku's wallpaper engine), so the
    // upstream group below is hidden and this row hands off.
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

    AppGroup {
        title: "Automation & Transitions"
        icon: "sparkles"
        visible: false

        SettingToggle {
            label: "Auto-shuffle Wallpapers"
            bindTarget: HyprlandService
            bindProperty: "wpAutoShuffle"
        }

        SettingSpinBox {
            enabled: HyprlandService.wpAutoShuffle
            opacity: enabled ? 1 : 0.5
            label: "Shuffle Interval"
            from: 1
            to: 60
            stepSize: 1
            value: HyprlandService.wpShuffleInterval
            suffix: " min"
            decimals: 0
            onMoved: (val) => {
                HyprlandService.wpShuffleInterval = Math.round(val);
            }
        }

        ThemedSelect {
            label: "Transition Type"
            model: ["none"].concat(HyprlandService.wallpaperEffects, "random")
            currentIndex: {
                if (!HyprlandService.wpEnableTransitions)
                    return 0;

                let idx = model.indexOf(HyprlandService.wpTransitionType);
                return idx !== -1 ? idx : model.indexOf("fade");
            }
            onActivated: (index) => {
                let val = model[index];
                if (val === "none") {
                    HyprlandService.wpEnableTransitions = false;
                } else {
                    HyprlandService.wpEnableTransitions = true;
                    HyprlandService.wpTransitionType = val;
                }
            }
        }

        ColumnLayout {
            spacing: Constants.sizeLg
            Layout.fillWidth: true
            enabled: HyprlandService.wpEnableTransitions
            opacity: enabled ? 1 : 0.5

            ThemedSelect {
                label: "Direction"
                visible: HyprlandService.directionalEffects.includes(HyprlandService.wpTransitionType)
                model: HyprlandService.wallpaperDirections.concat("random")
                currentIndex: model.indexOf(HyprlandService.wpTransitionDirection)
                onActivated: (index) => {
                    return HyprlandService.wpTransitionDirection = model[index];
                }
            }

            ThemedSelect {
                label: "Easing"
                model: HyprlandService.wallpaperEasings
                currentIndex: model.indexOf(HyprlandService.wpTransitionEasing)
                onActivated: (index) => {
                    return HyprlandService.wpTransitionEasing = model[index];
                }
            }

            SettingSegmented {
                label: "Transition Speed"
                model: [{
                    "text": "Slow",
                    "value": 60
                }, {
                    "text": "Normal",
                    "value": 120
                }, {
                    "text": "Fast",
                    "value": 180
                }, {
                    "text": "Ultra",
                    "value": 240
                }]
                currentValue: HyprlandService.wpTransitionStep
                onActivated: (val) => {
                    HyprlandService.wpTransitionStep = val;
                }
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: Constants.animFast
                }

            }

        }

    }

}
