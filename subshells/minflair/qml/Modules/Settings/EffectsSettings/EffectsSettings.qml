import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import "../Components"

AppContainer {
    id: root

    AppGroup {
        title: "Animations"
        icon: "sparkles"

        SettingSpinBox {
            label: "Global Animation Speed"
            description: "Control UI transition and fade speed"
            from: 0
            to: 2
            stepSize: 0.1
            value: HyprlandService.enableAnimations ? HyprlandService.animationSpeedFactor : 0
            suffix: "x"
            decimals: 1
            allowOff: true
            offText: "Off"
            onMoved: (val) => {
                if (val <= 0.001) {
                    HyprlandService.enableAnimations = false;
                } else {
                    if (!HyprlandService.enableAnimations)
                        HyprlandService.enableAnimations = true;

                    HyprlandService.animationSpeedFactor = Number(val.toFixed(1));
                }
            }
        }

    }

    AppGroup {
        title: "Compositor Effects"
        icon: "window"

        // Opacity and blur belong to Ryoku Settings (window style); their rows
        // below are read-only. Shadows stay this item's own look setting.
        SettingRowTemplate {
            label: "Opacity & Blur"
            description: "Set in Ryoku Settings, window style"

            ThemedButton {
                text: "Open"
                onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "window-style"])
            }

        }

        SettingSpinBox {
            label: "Global Opacity"
            enabled: false
            description: "Transparency of windows and shell"
            from: 50
            to: 100
            stepSize: 5
            value: HyprlandService.hyprActiveOpacity
            defaultValue: 100
            suffix: "%"
        }

        SettingToggle {
            enabled: false
            label: "Enable Window & Panel Blur"
            description: "Off by default: blurring the shell surfaces costs frame time on integrated GPUs"
            bindTarget: HyprlandService
            bindProperty: "hyprBlur"
        }

        SettingSegmented {
            label: "Blur Quality"
            enabled: HyprlandService.hyprPrefsLoaded && !HyprlandService.effectsSuspended
            model: HyprlandService.blurProfiles
            currentValue: HyprlandService.blurProfile
            onActivated: (value) => {
                return HyprlandService.selectBlurProfile(value);
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Constants.sizeMd
            enabled: false
            opacity: enabled ? 1 : 0.5

            SettingSpinBox {
                label: "Blur Size"
                from: 1
                to: 15
                stepSize: 1
                value: HyprlandService.hyprBlurSize
                defaultValue: 4
                onMoved: (val) => {
                    HyprlandService.customBlur = true;
                    HyprlandService.hyprBlurSize = Math.round(val);
                }
            }

            SettingSpinBox {
                label: "Blur Passes"
                from: 1
                to: 10
                stepSize: 1
                value: HyprlandService.hyprBlurPasses
                defaultValue: 2
                onMoved: (val) => {
                    HyprlandService.customBlur = true;
                    HyprlandService.hyprBlurPasses = Math.round(val);
                }
            }

        }

        SettingToggle {
            label: "Enable Window & Shell Shadows"
            bindTarget: HyprlandService
            bindProperty: "hyprShadow"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Constants.sizeMd
            enabled: HyprlandService.hyprShadow
            opacity: enabled ? 1 : 0.5

            SettingSpinBox {
                label: "Shadow Range"
                from: 1
                to: 60
                stepSize: 1
                value: HyprlandService.hyprShadowRange
                defaultValue: 20
                suffix: "px"
                onMoved: (val) => {
                    HyprlandService.hyprShadowRange = Math.round(val);
                }
            }

            SettingSpinBox {
                label: "Shadow Render Power"
                from: 1
                to: 4
                stepSize: 1
                value: HyprlandService.hyprShadowRenderPower
                defaultValue: 2
                onMoved: (val) => {
                    HyprlandService.hyprShadowRenderPower = Math.round(val);
                }
            }

        }

    }

}
