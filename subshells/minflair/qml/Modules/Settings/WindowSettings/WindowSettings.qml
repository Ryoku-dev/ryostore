import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Ryoku.Ui.Singletons as RyokuUi
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import "../Components"

AppContainer {
    id: windowRoot

    // Displays and window geometry belong to Ryoku Settings; monitors are listed
    // from Quickshell's screens and the groups below are a read-only view.
    readonly property var monitors: Quickshell.screens.map((s) => ({
        "name": s.name,
        "description": s.model || "",
        "modes": [Math.round(s.width * s.devicePixelRatio) + " × " + Math.round(s.height * s.devicePixelRatio)],
        "currentIndex": 0
    }))

    AppGroup {
        title: "Ryoku Settings"
        icon: "tune"

        SettingRowTemplate {
            label: "Displays"
            description: RyokuUi.Wm.caps.monitorConfig ? "Resolution, refresh rate and scale" : "This window manager has no display settings in Ryoku"

            ThemedButton {
                text: "Open"
                disabled: !RyokuUi.Wm.caps.monitorConfig
                onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "displays"])
            }

        }

        SettingRowTemplate {
            label: "Window Style & Layout"
            description: "Rounding, borders and gaps"

            ThemedButton {
                text: "Open"
                onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "window-style"])
            }

        }

    }

    AppGroup {
        title: "Monitors"
        icon: "monitor"
        enabled: false

        ThemedText {
            visible: windowRoot.monitors.length === 0
            text: "No active monitors detected."
            customSize: Constants.sizeXs + 3
            color: Theme.muted
        }

        Repeater {
            model: windowRoot.monitors

            delegate: ThemedSelect {
                label: modelData.name
                description: modelData.description !== "" ? modelData.description : "Resolution and refresh rate"
                comboWidth: 260
                model: modelData.modes
                currentIndex: modelData.currentIndex
            }

        }

    }

    AppGroup {
        title: "Display Scaling"
        icon: "monitor"
        enabled: false

        SettingSegmented {
            label: "Monitor Scale"
            description: "Global Wayland display scaling"
            model: [{
                "text": "100%",
                "value": 1
            }, {
                "text": "125%",
                "value": 1.25
            }, {
                "text": "150%",
                "value": 1.5
            }, {
                "text": "200%",
                "value": 2
            }]
            currentValue: SettingsService.hyprScale
        }

    }

    AppGroup {
        title: "Window Geometry & Tiling"
        icon: "window"
        enabled: false

        SettingSpinBox {
            label: "Window Rounding"
            from: 0
            to: 40
            stepSize: 1
            value: HyprlandService.hyprRounding
            defaultValue: 32
            suffix: "px"
            onMoved: (val) => {
                HyprlandService.hyprRounding = Math.round(val);
            }
        }

        SettingSpinBox {
            label: "Gaps In"
            description: "Modifying this may break the Convex Style layout"
            from: 0
            to: 20
            stepSize: 1
            value: HyprlandService.hyprGapsIn
            defaultValue: 4
            suffix: "px"
            onMoved: (val) => {
                HyprlandService.hyprGapsIn = Math.round(val);
            }
        }

        SettingSpinBox {
            label: "Gaps Out"
            description: "Modifying this may break the Convex Style layout"
            from: 0
            to: 40
            stepSize: 1
            value: HyprlandService.hyprGapsOut
            defaultValue: Constants.sizeXs
            suffix: "px"
            onMoved: (val) => {
                HyprlandService.hyprGapsOut = Math.round(val);
            }
        }

        SettingSpinBox {
            label: "Border Size"
            from: 0
            to: 10
            stepSize: 1
            value: HyprlandService.hyprBorderSize
            defaultValue: 2
            suffix: "px"
            onMoved: (val) => {
                HyprlandService.hyprBorderSize = Math.round(val);
            }
        }

    }
}
