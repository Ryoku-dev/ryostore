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
        visible: !CompositorService.isNiri
        icon: "window"

        SettingRowTemplate {
            label: "Opacity & Blur"
            description: "Set in Ryoku Settings, window style"

            ThemedButton {
                text: "Open"
                onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "window-style"])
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
