.pragma library

// Files loaded by Settings and its search surfaces, keyed by stable page id.
var byId = {
    'colors': {
        component: "modules/settings/configs/ColorsThemesConfig.qml",
        subPages: ["widgets/OpenRGBConfig.qml", "widgets/WallpaperEngineConfig.qml", "widgets/MatugenTemplatesConfig.qml"],
        searchSources: ["sections/ColorsPreviewSection.qml", "sections/ColorsSchedulingSection.qml", "sections/ColorsWallpaperThemingSection.qml", "sections/ColorsWallpaperVariantsSection.qml", "sections/ColorsPickerSection.qml"],
    },
    'bar': {
        component: "modules/settings/configs/BarConfig.qml",
        searchSources: ["sections/BarPlacementSection.qml", "sections/BarAppearanceSection.qml"],
        subPages: ["widgets/BarAppearanceConfig.qml", "widgets/BarLayoutConfig.qml", "widgets/BarWidgetsWaffleConfig.qml", "widgets/ActiveWindowConfig.qml", "widgets/SearchBarWidgetConfig.qml", "widgets/DateBarWidgetConfig.qml", "widgets/ClockBarWidgetConfig.qml", "widgets/WeatherBarWidgetConfig.qml", "widgets/MediaPlayerConfig.qml", "widgets/UtilButtonsConfig.qml", "widgets/KeyboardLayoutConfig.qml", "widgets/SystemMonitorConfig.qml", "widgets/AiPlanUsageConfig.qml", "widgets/PortWatcherConfig.qml", "widgets/PasswordManagerConfig.qml", "widgets/NetworkSpeedConfig.qml", "widgets/PrivacyPillConfig.qml", "widgets/IndicatorsConfig.qml", "widgets/RecordIndicatorConfig.qml", "widgets/BluetoothConfig.qml", "widgets/SystemTrayConfig.qml", "widgets/BatteryConfig.qml", "widgets/DashboardButtonConfig.qml", "widgets/ClockDateWidgetConfig.qml", "widgets/WaffleTweaksConfig.qml", "widgets/DockToPanelConfig.qml", "widgets/BarScrollActionsConfig.qml", "widgets/BarTooltipsConfig.qml", "widgets/BarPopupsConfig.qml"],
    },
    'wallpaper': {
        component: "modules/settings/configs/BackgroundConfig.qml",
        subPages: ["widgets/ParallaxConfig.qml", "widgets/MediaModeBackgroundConfig.qml", "widgets/DepthEffectConfig.qml", "widgets/VideoWallpaperConfig.qml"],
        searchSources: ["sections/BackgroundOptionsSection.qml", "sections/ContextMenusOptionsSection.qml"],
        searchSubPages: { "sections/ContextMenusOptionsSection.qml": "widgets/ContextMenusConfig.qml" },
    },
    'interfaceFonts': {
        component: "modules/settings/configs/InterfaceFontsConfig.qml",
        subPages: ["widgets/CustomFontsConfig.qml"],
        searchSources: ["sections/InterfaceFontsOptionsSection.qml"],
    },
    'presets': {
        component: "modules/settings/configs/PresetsConfig.qml",
        subPages: [
                "presets/PublishSubPage.qml",
                "presets/PresetDetailSubPage.qml",
                "presets/PushUpdateSubPage.qml",
                "presets/PresetScreenshotsSubPage.qml",
                "presets/PresetDiffSubPage.qml"
            ],
    },
    'tablet': {
        component: "modules/settings/configs/TabletConfig.qml",
        subPages: [],
    },
    'sidebars': {
        component: "modules/settings/configs/SidebarsConfig.qml",
        subPages: ["widgets/SidebarQuickTogglesConfig.qml", "widgets/ScreenCornersConfig.qml"],
        searchSources: ["sections/SidebarsOptionsSection.qml"],
    },
    'dock': {
        component: "modules/settings/configs/DockConfig.qml",
        subPages: [
                "widgets/DockUtilitiesConfig.qml",
                "widgets/DockOverviewButtonConfig.qml",
                "widgets/DockAppearanceConfig.qml",
                "widgets/DockLivePreviewConfig.qml",
                "widgets/DockMagnificationConfig.qml"
            ],
        searchSources: ["sections/DockLookSection.qml", "sections/DockWidgetsSection.qml"],
    },
    'workspaces': {
        component: "modules/settings/configs/WorkspacesConfig.qml",
        subPages: ["widgets/DockWorkspaceConfig.qml"],
        searchSources: ["sections/WorkspacesOptionsSection.qml"],
    },
    'overview': {
        component: "modules/settings/configs/OverviewConfig.qml",
        subPages: [],
    },
    'widgets': {
        component: "modules/settings/configs/WidgetsConfig.qml",
        subPages: ["widgets/DesktopClockWidgetConfig.qml", "widgets/DesktopWeatherWidgetConfig.qml", "widgets/DesktopMediaWidgetConfig.qml", "widgets/DesktopAtAGlanceConfig.qml"],
    },
    'dynamicIsland': {
        component: "modules/settings/configs/DynamicIslandConfig.qml",
        subPages: [
                "widgets/DynamicIslandActivitiesConfig.qml",
                "features/TeleprompterConfig.qml"
            ],
        searchSources: ["sections/DynamicIslandModeSection.qml", "sections/DynamicIslandActivitiesSection.qml"],
    },
    'overlays': {
        component: "modules/settings/configs/OverlaysConfig.qml",
        subPages: [
                "overlays/OsdConfig.qml",
                "overlays/KeyboardConfig.qml",
                "widgets/GameOverlayConfig.qml",
                "widgets/PerfMonitorConfig.qml",
                "widgets/OnScreenKeyboardConfig.qml",
                "widgets/OsdIndicatorsConfig.qml"
            ],
    },
    'modes': {
        component: "modules/settings/configs/OverlaysConfig.qml",
        subPages: [],
    },
    'screenCapture': {
        component: "modules/settings/configs/ScreenCaptureConfig.qml",
        subPages: ["widgets/ScreenRecordingConfig.qml", "widgets/ScreenCaptureLensConfig.qml"],
    },
    'notifications': {
        component: "modules/settings/configs/NotificationsConfig.qml",
        subPages: [],
    },
    'launcher': {
        component: "modules/settings/configs/LauncherConfig.qml",
        subPages: [
                "widgets/LauncherSearchMatchingConfig.qml",
                "widgets/LauncherResultsConfig.qml",
                "ClipboardConfig.qml",
                "widgets/LauncherSuggestionsConfig.qml",
                "widgets/LauncherPrefixesConfig.qml",
                "widgets/LauncherAliasesConfig.qml",
                "widgets/LauncherModulesConfig.qml",
                "widgets/LauncherQuicklinksConfig.qml",
                "widgets/LauncherWebSearchConfig.qml",
                "widgets/LauncherSnippetsConfig.qml",
                "widgets/LauncherShortcutsConfig.qml",
                "widgets/LauncherTypeToSearchConfig.qml",
                "widgets/LauncherAppearanceConfig.qml",
                "widgets/LauncherDataConfig.qml"
            ],
    },
    'dictation': {
        component: "modules/settings/configs/DictationConfig.qml",
        subPages: [],
    },
    'cheatSheet': {
        component: "modules/settings/configs/CheatSheetConfig.qml",
        subPages: [],
        searchSources: ["sections/CheatSheetOptionsSection.qml"],
    },
    'windows': {
        component: "modules/settings/configs/WindowsConfig.qml",
        subPages: ["widgets/WindowsBlurConfig.qml"],
    },
    'tiling': {
        component: "modules/settings/configs/TilingConfig.qml",
        subPages: [],
    },
    'displays': {
        component: "modules/settings/configs/DisplaysConfig.qml",
        subPages: [],
    },
    'hyprland': {
        component: "modules/settings/configs/HyprlandConfig.qml",
        subPages: [],
        searchSources: ["hyprland/InputTab.qml", "hyprland/LayoutTab.qml", "hyprland/ShortcutsTab.qml", "hyprland/DefaultAppsTab.qml", "hyprland/RulesTab.qml", "hyprland/EnvironmentTab.qml", "hyprland/AllOptionsTab.qml"],
    },
    'startup': {
        component: "modules/settings/configs/StartupServicesConfig.qml",
        subPages: ["startup/StartupEditConfig.qml"],
    },
    'touchGestures': {
        component: "modules/settings/configs/TouchGesturesConfig.qml",
        subPages: [
                "widgets/TouchpadGesturesConfig.qml",
                "widgets/TouchEdgeGesturesConfig.qml",
                "widgets/TouchSensitivityConfig.qml"
            ],
    },
    'mediaMusic': {
        component: "modules/settings/configs/MediaMusicConfig.qml",
        subPages: ["widgets/MusicRecognitionConfig.qml", "widgets/LyricsConfig.qml", "widgets/MediaDownloaderConfig.qml"],
    },
    'languageTime': {
        component: "modules/settings/configs/LanguageTimeConfig.qml",
        subPages: ["widgets/TimeDateFormatsConfig.qml"],
    },
    'apis': {
        component: "modules/settings/configs/ApisConfig.qml",
        subPages: ["apis/SportsApiConfig.qml", "apis/WeatherApiConfig.qml"],
    },
    'weather': {
        component: "modules/settings/configs/ApisConfig.qml",
        subPages: [],
    },
    'aiAssistant': {
        component: "modules/settings/configs/AiAssistantConfig.qml",
        subPages: [
                "ai/AiContextMemoryConfig.qml",
                "ai/AiConversationAppearanceConfig.qml",
                "ai/AiNotificationsConfig.qml",
                "ai/AiUsageCostConfig.qml",
                "ai/AiPromptPrivacyConfig.qml",
                "ai/AiModelsKeysConfig.qml",
                "ai/AiToolsPermissionsConfig.qml",
                "ai/AiFilesVisionVoiceConfig.qml",
                "ai/RagConfig.qml",
                "ai/AiRequestLimitsConfig.qml",
                "ai/AiRemoteAccessConfig.qml",
                "ai/AdvancedAiConfig.qml",
                "ai/CustomModelsConfig.qml"
            ],
    },
    'tasksAccounts': {
        component: "modules/settings/configs/TasksAccountsConfig.qml",
        subPages: ["widgets/GoogleDriveBackupConfig.qml", "widgets/AdvancedDriveConfig.qml", "widgets/CoreGoogleTasksConfig.qml", "widgets/CoreTickTickConfig.qml", "widgets/ShellBackupConfig.qml"],
    },
    'soundAlerts': {
        component: "modules/settings/configs/SoundAlertsConfig.qml",
        subPages: ["widgets/SoundEventsConfig.qml", "widgets/CustomSoundsConfig.qml", "widgets/AlarmAudioConfig.qml", "widgets/AudioProtectionConfig.qml"],
    },
    'power': {
        component: "modules/settings/configs/PowerConfig.qml",
        subPages: ["power/FanControlConfig.qml", "power/BatteryUsageConfig.qml",
                "power/BatteryAlertsConfig.qml", "power/KeepAwakeConfig.qml"],
    },
    'usageStats': {
        component: "modules/settings/configs/OverlaysConfig.qml",
        subPages: [],
    },
    'network': {
        component: "modules/settings/configs/NetworkConfig.qml",
        subPages: [],
        searchSources: ["network/WifiTab.qml", "network/BluetoothTab.qml", "network/HotspotTab.qml",
                "network/WiredTab.qml"],
    },
    'devicesPhone': {
        component: "modules/settings/configs/DevicesPhoneConfig.qml",
        subPages: ["devices/IiToolsConfig.qml"],
        searchSources: ["sections/PhoneBluetoothImagesSection.qml", "devices/LocalSendSection.qml"],
    },
    'iiTools': {
        component: "modules/settings/configs/devices/IiToolsConfig.qml",
        subPages: [],
    },
    'privacy': {
        component: "modules/settings/configs/PrivacyConfig.qml",
        subPages: ["widgets/VPNConfig.qml", "widgets/TailscaleConfig.qml"],
    },
    'lockScreen': {
        component: "modules/settings/configs/LockScreenConfig.qml",
        subPages: ["widgets/LockscreenNotificationsConfig.qml", "widgets/FingerprintConfig.qml"],
        searchSources: ["sections/LockLookSection.qml", "sections/LockGeneralSection.qml"],
    },
    'about': {
        component: "modules/settings/configs/AboutConfig.qml",
    },
    'profile': {
        component: "modules/settings/configs/UserProfileConfig.qml",
        subPages: ["widgets/BannerImageConfig.qml"],
    },
    'clipboard': {
        component: "modules/settings/configs/ClipboardConfig.qml",
        subPages: [],
    },
    'search': {
        component: "modules/settings/configs/SearchPage.qml",
        subPages: [],
    },
};
