pragma Singleton
import QtQuick
import Quickshell
import "../../services"

Singleton {
    id: root

    // Default and Expressive style options shared by most components
    readonly property var defaultStyleOptions: [
        {
            displayName: qsTr("Default"),
            icon: "style",
            value: "default"
        },
        {
            displayName: qsTr("Expressive"),
            icon: "fluid_med",
            value: "expressive"
        }
    ]

    readonly property var allComponents: [
        {
            id: "policies_panel_button",
            icon: "star",
            title: "Policies panel button",
            styleConfigKey: "policies",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Outline"),
                    icon: "circle",
                    value: "outline"
                }
            ],
            pageId: "privacy"
        },
        {
            id: "active_window",
            icon: "label",
            title: "Active window",
            styleConfigKey: "activeWindow",
            styleOptions: defaultStyleOptions,
            configurable: true
        },
        {
            id: "search",
            icon: "search",
            title: "Search",
            styleConfigKey: "search",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Neural"),
                    icon: "neurology",
                    value: "neural"
                },
                {
                    displayName: qsTr("Sculpt"),
                    icon: "shapes",
                    value: "sculpt"
                }
            ],
            configurable: true
        },
        {
            id: "music_player",
            icon: "music_note",
            title: "Music player",
            styleConfigKey: "media",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Neural"),
                    icon: "graphic_eq",
                    value: "neural"
                },
                {
                    displayName: qsTr("Ring"),
                    icon: "motion_photos_on",
                    value: "ring"
                },
                {
                    displayName: qsTr("Tonal"),
                    icon: "gradient",
                    value: "tonal"
                }
            ],
            configurable: true
        },
        {
            id: "audio_visualizer",
            icon: "graphic_eq",
            title: Translation.tr("Audio visualizer"),
            styleConfigKey: "audioVisualizer",
            styleOptions: [
                { displayName: Translation.tr("Default"), icon: "style", value: "default" },
                { displayName: Translation.tr("Neural"), icon: "neurology", value: "neural" }
            ],
            configPage: "AudioVisualizerConfig.qml"
        },
        {
            id: "workspaces",
            icon: "workspaces",
            title: "Workspaces",
            styleConfigKey: "workspaces",
            configurable: true,
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "workspaces",
                    value: "default"
                },
                {
                    displayName: qsTr("Minimal"),
                    icon: "navigation",
                    value: "minimal"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Dock"),
                    icon: "dock_to_left",
                    value: "dock"
                },
                {
                    displayName: qsTr("Index"),
                    icon: "format_list_numbered",
                    value: "index"
                },
                {
                    displayName: qsTr("Pills"),
                    icon: "view_week",
                    value: "pills"
                }
            ]
        },
        {
            id: "system_monitor",
            icon: "monitor_heart",
            title: "System monitor",
            styleConfigKey: "resources",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Sculpt"),
                    icon: "shapes",
                    value: "sculpt"
                }
            ],
            configurable: true
        },
        {
            id: "ai_plan_usage",
            icon: "neurology",
            title: "AI Plan Usage",
            styleConfigKey: "aiPlanUsage",
            styleOptions: defaultStyleOptions,
            configurable: true
        },
        {
            id: "privacy_pill",
            icon: "shield_lock",
            title: "Privacy pill",
            configurable: true
        },
        {
            id: "password_manager",
            icon: "passkey",
            title: "Passwords",
            styleConfigKey: "passwordManager",
            styleOptions: defaultStyleOptions,
            configurable: true
        },
        {
            id: "port_watcher",
            icon: "lan",
            title: "Port Watcher",
            styleConfigKey: "portWatcher",
            styleOptions: defaultStyleOptions,
            configurable: true
        },
        {
            id: "network_speed",
            icon: "speed",
            title: "Network speed",
            styleConfigKey: "networkSpeed",
            styleOptions: defaultStyleOptions,
            configurable: true
        },
        {
            id: "clock",
            icon: "nest_clock_farsight_analog",
            title: "Clock",
            styleConfigKey: "clock",
            configurable: true,
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Material"),
                    icon: "interests",
                    value: "material"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Neural"),
                    icon: "neurology",
                    value: "neural"
                },
                {
                    displayName: qsTr("Relief"),
                    icon: "content_cut",
                    value: "relief"
                }
            ]
        },
        {
            id: "system_tray",
            icon: "system_update_alt",
            title: "System tray",
            styleConfigKey: "systray",
            styleOptions: defaultStyleOptions,
            configurable: true
        },
        {
            id: "dashboard_panel_button",
            icon: "notifications",
            title: "Dashboard panel button",
            styleConfigKey: "dashboard",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Orbs"),
                    icon: "workspaces",
                    value: "orbs"
                },
                {
                    displayName: qsTr("Sculpt"),
                    icon: "shapes",
                    value: "sculpt"
                }
            ],
            configurable: true
        },
        {
            id: "notifications_button",
            icon: "notifications_unread",
            title: "Notifications",
            styleConfigKey: "notification",
            styleOptions: defaultStyleOptions,
            configPage: "NotificationsButtonConfig.qml"
        },
        {
            id: "record_indicator",
            icon: "screen_record",
            title: "Record indicator",
            styleConfigKey: "recordIndicator",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Neural"),
                    icon: "neurology",
                    value: "neural"
                }
            ],
            configurable: true
        },
        {
            id: "dictation_indicator",
            icon: "mic",
            title: "Dictation indicator",
            pageId: "dictation"
        },
        {
            id: "screen_share_indicator",
            icon: "screen_share",
            title: "Screen share indicator",
            configurable: true
        },
        {
            id: "phone_scrcpy_indicator",
            icon: "smart_display",
            title: "Phone scrcpy indicator",
            pageId: "devicesPhone"
        },
        {
            id: "shell_update_indicator",
            icon: "deployed_code_update",
            title: "Shell update indicator",
            pageId: "about"
        },
        {
            id: "mode_indicator",
            icon: "tune",
            title: "Mode indicator",
            configurable: true
        },
        {
            id: "easyeffects_indicator",
            icon: "graphic_eq",
            title: "EasyEffects preset",
            configurable: true
        },
        {
            id: "date",
            icon: "date_range",
            title: "Date",
            styleConfigKey: "date",
            configurable: true,
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Neural"),
                    icon: "neurology",
                    value: "neural"
                }
            ]
        },
        {
            id: "battery",
            icon: "battery_android_6",
            title: "Battery",
            styleConfigKey: "battery",
            configurable: true,
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Material"),
                    icon: "interests",
                    value: "material"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                }
            ]
        },
        {
            id: "timer",
            icon: "timer",
            title: "Timer & Pomodoro",
            styleConfigKey: "timer",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Sculpt"),
                    icon: "shapes",
                    value: "sculpt"
                }
            ],
            configurable: true
        },
        {
            id: "weather",
            icon: "weather_mix",
            title: "Weather",
            styleConfigKey: "weather",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Horizon"),
                    icon: "landscape",
                    value: "horizon"
                },
                {
                    displayName: qsTr("Tessera"),
                    icon: "view_module",
                    value: "tessera"
                },
                {
                    displayName: qsTr("Sculpt"),
                    icon: "shapes",
                    value: "sculpt"
                }
            ],
            configurable: true
        },
        {
            id: "utility_buttons",
            icon: "build",
            title: "Utility buttons",
            styleConfigKey: "utilButtons",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Segments"),
                    icon: "view_week",
                    value: "segments"
                },
                {
                    displayName: qsTr("Sculpt"),
                    icon: "shapes",
                    value: "sculpt"
                }
            ],
            configurable: true
        },
        {
            id: "bluetooth_devices",
            icon: "bluetooth_connected",
            title: "Bluetooth Devices",
            styleConfigKey: "bluetooth",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Sculpt"),
                    icon: "shapes",
                    value: "sculpt"
                }
            ],
            configurable: true
        },
        {
            id: "keyboard_layout",
            icon: "keyboard",
            title: "Keyboard Layout",
            styleConfigKey: "keyboard",
            configurable: true,
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Material"),
                    icon: "interests",
                    value: "material"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Sculpt"),
                    icon: "shapes",
                    value: "sculpt"
                }
            ]
        },
        {
            id: "sports",
            icon: "sports_soccer",
            title: "Sports",
            styleConfigKey: "sports",
            styleOptions: defaultStyleOptions,
            // Lives under Settings → APIs → Sports; relative to widgets/.
            configurable: true
        },
        {
            id: "power",
            icon: "power_settings_new",
            title: "Power button",
            styleConfigKey: "power",
            styleOptions: [
                {
                    displayName: qsTr("Default"),
                    icon: "style",
                    value: "default"
                },
                {
                    displayName: qsTr("Expressive"),
                    icon: "fluid_med",
                    value: "expressive"
                },
                {
                    displayName: qsTr("Solid"),
                    icon: "radio_button_checked",
                    value: "solid"
                },
                {
                    displayName: qsTr("Dot"),
                    icon: "fiber_manual_record",
                    value: "dot"
                }
            ],
            pageId: "power"
        },
        {
            id: "dock_to_panel",
            icon: "apps",
            title: "Dock to Panel",
            configurable: true
        }
    ]

    // The Settings Bar page uses this list for its widget cards. Keep the
    // filter result stable so page construction does not repeat the same
    // registry scan and allocate a new model expression.
    readonly property var configurableComponents: allComponents.filter(c => c.configurable || c.pageId)

    readonly property var componentById: {
        const map = {};
        for (const component of allComponents) {
            map[component.id] = component;
        }
        return map;
    }

    function getComponent(id) {
        return componentById[id] ?? null;
    }

    function getAvailableComponents(usedIds) {
        return allComponents.filter(c => !usedIds.includes(c.id));
    }
}
