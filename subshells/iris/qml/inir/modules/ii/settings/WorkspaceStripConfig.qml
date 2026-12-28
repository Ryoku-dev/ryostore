import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit

ContentPage {
    id: root
    settingsPageIndex: 18
    settingsPageName: Translation.tr("Workspace Strip")
    property string activeSection: "behavior"

    SettingsTaskNavigator {
        icon: "view_sidebar"
        title: Translation.tr("Workspace Strip")
        description: Translation.tr("Set the edge interaction first, then decide how much information each workspace card should expose.")
        summary: Translation.tr("Edge behavior · cards")
        currentValue: root.activeSection
        onSelected: value => root.activeSection = value
        searchAliases: ({ "edge behavior": "behavior" })
        options: [
            { displayName: Translation.tr("Behavior"), icon: "swipe", value: "behavior" },
            { displayName: Translation.tr("Cards"), icon: "preview", value: "cards" }
        ]
    }

    function isPanelEnabled(): bool {
        return (Config.options?.enabledPanels ?? []).includes("iiWorkspaceStrip")
    }

    function setPanelEnabled(enabled: bool): void {
        const panels = [...(Config.options?.enabledPanels ?? [])]
        const index = panels.indexOf("iiWorkspaceStrip")
        if (enabled && index === -1)
            panels.push("iiWorkspaceStrip")
        else if (!enabled && index !== -1)
            panels.splice(index, 1)
        Config.setNestedValue("enabledPanels", panels)
    }

    SettingsTaskLoader {
        requested: root.activeSection === "behavior"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "behavior"
        expanded: true
        icon: "view_sidebar"
        title: Translation.tr("Edge behavior")

        SettingsGroup {
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Off on new installs. Push the pointer to the edge, then click a workspace to go there, drag a window onto another, or hold × to close it.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smaller
                wrapMode: Text.WordWrap
            }

            StyledText {
                Layout.fillWidth: true
                text: CompositorService.isNiri
                    ? Translation.tr("Window snapshots refresh when the strip opens.")
                    : Translation.tr("Window snapshots are available on Niri; workspace navigation and app icons remain available here.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smallest
                wrapMode: Text.WordWrap
                opacity: 0.78
            }

            SettingsSwitch {
                buttonIcon: "dock_to_right"
                text: Translation.tr("Enable workspace strip")
                setting: ConfigFactory.member("enabledPanels", ["iiWorkspaceStrip"])
                checked: root.isPanelEnabled()
                onCheckedChanged: root.setPanelEnabled(checked)
                StyledToolTip {
                    text: Translation.tr("Keeps a compact workspace strip visible on the configured edge")
                }
            }

            ContentSubsection {
                title: Translation.tr("Edge")

                ConfigSelectionArray {
                    setting: "workspaceStrip.side"
                    currentValue: Config.options?.workspaceStrip?.side ?? "right"
                    onSelected: value => Config.setNestedValue("workspaceStrip.side", value)
                    options: [
                        { displayName: Translation.tr("Left"), icon: "dock_to_left", value: "left" },
                        { displayName: Translation.tr("Right"), icon: "dock_to_right", value: "right" }
                    ]
                }
            }

            ContentSubsection {
                title: Translation.tr("Look")

                ConfigSelectionArray {
                    setting: "workspaceStrip.style"
                    currentValue: Config.options?.workspaceStrip?.style ?? "auto"
                    onSelected: value => Config.setNestedValue("workspaceStrip.style", value)
                    options: [
                        { displayName: Translation.tr("Follow bar"), icon: "link", value: "auto" },
                        { displayName: Translation.tr("Island"), icon: "landscape", value: "island" },
                        { displayName: Translation.tr("Stock"), icon: "layers", value: "stock" }
                    ]
                }
                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Island applies the Ricelin card look; Follow bar uses it only while the pill bar is active")
                    color: Appearance.colors.colSubtext
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    wrapMode: Text.WordWrap
                }
            }

            ContentSubsection {
                title: Translation.tr("Size")

                // One spinbox per row: stacked three-up they collide because each
                // ConfigSpinBox already carries its own label + control.
                ConfigSpinBox {
                    setting: "workspaceStrip.panelWidth"
                    Layout.fillWidth: true
                    icon: "width"
                    text: Translation.tr("Panel width")
                    unit: "px"
                    value: Config.options?.workspaceStrip?.panelWidth ?? 480
                    from: 360
                    to: 760
                    stepSize: 4
                    onValueModified: Config.setNestedValue("workspaceStrip.panelWidth", value)
                    StyledToolTip {
                        text: Translation.tr("Total width of the strip, including the side flyout")
                    }
                }

                ConfigSpinBox {
                    setting: "workspaceStrip.previewSize"
                    Layout.fillWidth: true
                    icon: "photo_size_select_large"
                    text: Translation.tr("Preview size")
                    unit: "px"
                    value: Config.options?.workspaceStrip?.previewSize ?? 150
                    from: 96
                    to: 260
                    stepSize: 4
                    onValueModified: Config.setNestedValue("workspaceStrip.previewSize", value)
                    StyledToolTip {
                        text: Translation.tr("Width of the workspace thumbnails in pixels")
                    }
                }

                ConfigSpinBox {
                    setting: "workspaceStrip.triggerWidth"
                    Layout.fillWidth: true
                    icon: "swipe"
                    text: Translation.tr("Trigger width")
                    unit: "px"
                    value: Config.options?.workspaceStrip?.triggerWidth ?? 6
                    from: 1
                    to: 16
                    stepSize: 1
                    onValueModified: Config.setNestedValue("workspaceStrip.triggerWidth", value)
                    StyledToolTip {
                        text: Translation.tr("Invisible edge area that opens the strip")
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Hover timing")

                ConfigSpinBox {
                    setting: "workspaceStrip.openDelay"
                    Layout.fillWidth: true
                    icon: "timer"
                    text: Translation.tr("Open delay")
                    unit: "ms"
                    value: Config.options?.workspaceStrip?.openDelay ?? 110
                    from: 1
                    to: 500
                    stepSize: 10
                    onValueModified: Config.setNestedValue("workspaceStrip.openDelay", value)
                    StyledToolTip { text: Translation.tr("Milliseconds before edge hover opens the strip") }
                }

                ConfigSpinBox {
                    setting: "workspaceStrip.closeDelay"
                    Layout.fillWidth: true
                    icon: "timer_off"
                    text: Translation.tr("Close delay")
                    unit: "ms"
                    value: Config.options?.workspaceStrip?.closeDelay ?? 320
                    from: 100
                    to: 1200
                    stepSize: 20
                    onValueModified: Config.setNestedValue("workspaceStrip.closeDelay", value)
                    StyledToolTip { text: Translation.tr("Milliseconds before the strip closes after leaving") }
                }
            }

            ContentSubsection {
                title: Translation.tr("Navigation")

                ConfigSwitch {
                    setting: "workspaceStrip.scrollNavigation"
                    text: Translation.tr("Scroll to navigate")
                    description: Translation.tr("Use the mouse wheel over the strip to move between workspaces instead of scrolling the thumbnail list")
                    checked: Config.options?.workspaceStrip?.scrollNavigation ?? false
                    onCheckedChanged: Config.setNestedValue("workspaceStrip.scrollNavigation", checked)
                }

                ConfigSwitch {
                    setting: "workspaceStrip.scrollNavigationSwitchWorkspace"
                    enabled: Config.options?.workspaceStrip?.scrollNavigation ?? false
                    text: Translation.tr("Switch workspace on scroll")
                    description: Translation.tr("Also focus the workspace in the compositor when scrolling through the strip")
                    checked: Config.options?.workspaceStrip?.scrollNavigationSwitchWorkspace ?? true
                    onCheckedChanged: Config.setNestedValue("workspaceStrip.scrollNavigationSwitchWorkspace", checked)
                }

                ConfigSpinBox {
                    setting: "workspaceStrip.scrollNavigationDebounceMs"
                    Layout.fillWidth: true
                    enabled: Config.options?.workspaceStrip?.scrollNavigation ?? false
                    icon: "speed"
                    text: Translation.tr("Scroll debounce")
                    unit: "ms"
                    value: Config.options?.workspaceStrip?.scrollNavigationDebounceMs ?? 180
                    from: 50
                    to: 800
                    stepSize: 10
                    onValueModified: Config.setNestedValue("workspaceStrip.scrollNavigationDebounceMs", value)
                    StyledToolTip {
                        text: Translation.tr("Minimum milliseconds between scroll-navigation steps — prevents rapid workspace cycling")
                    }
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "cards"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "cards"
        expanded: true
        icon: "preview"
        title: Translation.tr("Workspace cards")

        SettingsGroup {
            ConfigSwitch {
                setting: "workspaceStrip.showPreviews"
                text: Translation.tr("Window previews")
                description: Translation.tr("Live preview for the active workspace and refreshed snapshots for hidden workspaces")
                checked: Config.options?.workspaceStrip?.showPreviews ?? true
                onCheckedChanged: Config.setNestedValue("workspaceStrip.showPreviews", checked)
            }

            ConfigSwitch {
                setting: "workspaceStrip.showMetadata"
                text: Translation.tr("Window metadata")
                description: Translation.tr("Show workspace name, focused window title and window count")
                checked: Config.options?.workspaceStrip?.showMetadata ?? true
                onCheckedChanged: Config.setNestedValue("workspaceStrip.showMetadata", checked)
            }

            ConfigSwitch {
                setting: "workspaceStrip.showAppIcons"
                text: Translation.tr("App icons")
                description: Translation.tr("Show icons for open applications on the selected workspace card")
                checked: Config.options?.workspaceStrip?.showAppIcons ?? true
                onCheckedChanged: Config.setNestedValue("workspaceStrip.showAppIcons", checked)
            }

            ConfigSwitch {
                setting: "workspaceStrip.showMediaPlayer"
                text: Translation.tr("Now-playing player")
                description: Translation.tr("Add a media card at the top of the strip with playback controls when music is playing")
                checked: Config.options?.workspaceStrip?.showMediaPlayer ?? true
                onCheckedChanged: Config.setNestedValue("workspaceStrip.showMediaPlayer", checked)
            }

            ConfigSwitch {
                setting: "workspaceStrip.perMonitor"
                text: Translation.tr("Per-monitor workspaces")
                description: CompositorService.isNiri
                    ? Translation.tr("Each screen shows only its own Niri workspaces")
                    : Translation.tr("Only available on Niri")
                enabled: CompositorService.isNiri
                checked: Config.options?.workspaceStrip?.perMonitor ?? true
                onCheckedChanged: Config.setNestedValue("workspaceStrip.perMonitor", checked)
            }
        }
    }
        }
    }
}
