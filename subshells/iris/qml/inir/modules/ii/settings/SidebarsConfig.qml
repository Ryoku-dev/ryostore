import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.modules.ii.frame
import inir.modules.common.functions

ContentPage {
    id: root

    function _log(...args): void {
        if (Quickshell.env("QS_DEBUG") === "1") console.log(...args);
    }

    settingsPageIndex: 23
    settingsPageName: Translation.tr("Sidebars")

    property bool isIiActive: (Config.options?.panelFamily ?? "ii") === "ii"

    property string activeSection: "general"
    property string pendingProfileAvatarPath: ""

    function activateSettingsSearchSection(section: string): bool {
        const normalized = String(section ?? "").trim().toLowerCase()
        const aliases = ({
            general: "general",
            left: "left",
            right: "right",
            media: "media",
            open: "open",
            opening: "open"
        })
        const target = aliases[normalized]
        if (!target)
            return false
        root.activeSection = target
        return true
    }

    function openAccountSettings(): void {
        AppLauncher.launch("manageUser")
    }

    Process {
        id: setProfileAvatarProcess
        command: [Directories.inir, "__set-avatar", root.pendingProfileAvatarPath]
        onExited: exitCode => {
            if (exitCode === 0)
                Directories.userAvatarRevision++
            root.pendingProfileAvatarPath = ""
        }
    }

    SettingsTaskNavigator {
        icon: "side_navigation"
        title: Translation.tr("Sidebars")
        description: Translation.tr("Configure the sidebars in focused views: layout, widgets, media panels and edge opening behavior.")
        summary: Translation.tr("General \u00b7 Left \u00b7 Right \u00b7 Media \u00b7 Opening")
        currentValue: root.activeSection
        onSelected: value => root.activeSection = value
        options: [
            { displayName: Translation.tr("General"), icon: "tune", value: "general" },
            { displayName: Translation.tr("Left sidebar"), icon: "first_page", value: "left" },
            { displayName: Translation.tr("Right sidebar"), icon: "last_page", value: "right" },
            { displayName: Translation.tr("Media & content"), icon: "music_note", value: "media" },
            { displayName: Translation.tr("Opening"), icon: "swipe", value: "open" }
        ]
    }

    SettingsTaskLoader {
        requested: root.isIiActive && !(Config.options?.material?.settingsUi?.easyMode ?? false) && root.activeSection === "general"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "general"
        expanded: true
        icon: "tune"
        title: Translation.tr("General")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Style")

                ConfigSelectionArray {
                    setting: "material.sidebar.style"
                    currentValue: Config.options?.material?.sidebar?.style ?? "panel"
                    onSelected: newValue => {
                        Config.setNestedValue("material.sidebar.style", newValue);
                    }
                    options: [
                        { displayName: Translation.tr("Panel"), icon: "side_navigation", value: "panel" },
                        { displayName: Translation.tr("Island"), icon: "blur_on", value: "island" }
                    ]
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Island wraps both sidebars in the gradient card look used by the island bar and dock.")
                    color: Appearance.colors.colSubtext
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    wrapMode: Text.WordWrap
                }

                SettingsSwitch {
                    setting: "material.sidebar.cardStyle"
                    buttonIcon: "branding_watermark"
                    text: Translation.tr("Use Card style")
                    enabled: Appearance.globalStyle === "material"
                        || Appearance.globalStyle === "inir"
                        || Appearance.editorialEverywhere
                    checked: Config.options.material.sidebar?.cardStyle ?? false
                    onCheckedChanged: {
                        Config.setNestedValue("material.sidebar.cardStyle", checked);
                    }
                    StyledToolTip {
                        text: (Appearance.globalStyle === "material"
                            || Appearance.globalStyle === "inir"
                            || Appearance.editorialEverywhere)
                            ? Translation.tr("Apply rounded card styling to sidebars")
                            : Translation.tr("Only available with Material, Editorial, or Shima global style")
                    }
                }

                SettingsSwitch {
                    setting: "material.sidebar.collapseEmptyNotifications"
                    buttonIcon: "unfold_less"
                    text: Translation.tr("Collapse notifications when empty")
                    checked: Config.options.material.sidebar?.collapseEmptyNotifications ?? false
                    onCheckedChanged: Config.setNestedValue("material.sidebar.collapseEmptyNotifications", checked)
                    StyledToolTip {
                        text: Translation.tr("Shrink the right sidebar when there are no notifications")
                    }
                }

                SettingsSwitch {
                    setting: "material.sidebar.collapseWidgetsTab"
                    buttonIcon: "fit_screen"
                    text: Translation.tr("Fit left sidebar to widgets")
                    checked: Config.options.material.sidebar?.collapseWidgetsTab ?? false
                    onCheckedChanged: Config.setNestedValue("material.sidebar.collapseWidgetsTab", checked)
                    StyledToolTip {
                        text: Translation.tr("Shrink the left sidebar to its content on the Widgets tab instead of full height")
                    }
                }

                SidebarHeightPreview {
                    Layout.fillWidth: true
                }

            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Sidebar content is preserved after first use so searches, conversations and navigation resume where you left them.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smaller
                wrapMode: Text.WordWrap
            }

            SettingsSwitch {
                setting: "material.sidebar.instantOpen"
                buttonIcon: "animation"
                text: Translation.tr("Instant sidebar opening")
                checked: Config.options.material.sidebar?.instantOpen ?? false
                onCheckedChanged: Config.setNestedValue("material.sidebar.instantOpen", checked)
                StyledToolTip {
                    text: Translation.tr("Skips the slide animation to reduce stutter under load.")
                }
            }

            // seven choices read at a glance as chips, like Dock style; a menu hid six of them
            ContentSubsection {
                visible: !(Config.options?.material?.sidebar?.instantOpen ?? false)
                title: Translation.tr("Sidebar animation")

                ConfigSelectionArray {
                    id: sidebarMotionChoice
                    setting: "material.sidebar.animationType"
                    currentValue: MaterialFrame.sidebarMotion
                    onSelected: newValue => Config.setNestedValue("material.sidebar.animationType", newValue)
                    readonly property var motions: [
                        { displayName: Translation.tr("Slide"), icon: "swipe_right", value: "slide" },
                        { displayName: Translation.tr("Fade"), icon: "gradient", value: "fade" },
                        { displayName: Translation.tr("Pop"), icon: "zoom_in", value: "pop" },
                        { displayName: Translation.tr("Reveal"), icon: "visibility", value: "reveal" },
                        { displayName: Translation.tr("Swing"), icon: "rotate_right", value: "swing" },
                        { displayName: Translation.tr("Drop"), icon: "south", value: "drop" },
                        { displayName: Translation.tr("Elastic"), icon: "waves", value: "elastic" }
                    ]
                    options: MaterialFrame.active
                        ? sidebarMotionChoice.motions.filter(motion => MaterialFrame.edgeMotions.includes(motion.value))
                        : sidebarMotionChoice.motions
                }
            }

            SettingsSwitch {
                setting: "material.sidebar.openFolderOnDownload"
                buttonIcon: "folder_open"
                text: Translation.tr("Open folder after wallpaper download")
                checked: Config.options.material.sidebar?.openFolderOnDownload ?? false
                onCheckedChanged: Config.setNestedValue("material.sidebar.openFolderOnDownload", checked)
                StyledToolTip {
                    text: Translation.tr("Open file manager when downloading wallpapers from Wallhaven or Booru")
                }
            }
            }


            ContentSubsection {
                title: Translation.tr("Arrange")
                tooltip: Translation.tr("Arrange sidebar sections, tab order and elastic heights")

                SidebarLayoutEditor {
                    Layout.fillWidth: true
                }
            }

        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isIiActive && !(Config.options?.material?.settingsUi?.easyMode ?? false) && root.activeSection === "left"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "left"
        expanded: true
        icon: "first_page"
        title: Translation.tr("Left sidebar")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Left Sidebar")
                tooltip: Translation.tr("Choose which tabs appear in the left sidebar")

                SettingsSwitch {
                    setting: "material.sidebar.widgets.enable"
                    buttonIcon: "widgets"
                    text: Translation.tr("Widgets")
                    checked: Config.options.material.sidebar?.widgets?.enable ?? true
                    onCheckedChanged: Config.setNestedValue("material.sidebar.widgets.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("Dashboard with clock, weather, media controls and quick actions")
                    }
                }

                SettingsSwitch {
                    setting: "policies.ai"
                    buttonIcon: "neurology"
                    text: Translation.tr("AI Chat")
                    readonly property int currentAiPolicy: Config.options?.policies?.ai ?? 0
                    checked: currentAiPolicy !== 0
                    onCheckedChanged: {
                        // Preserve "Local only" (2) if it was set, otherwise use "Yes" (1)
                        const newValue = checked ? (currentAiPolicy === 2 ? 2 : 1) : 0
                        Config.setNestedValue("policies.ai", newValue)
                    }
                    StyledToolTip {
                        text: Translation.tr("Chat with AI assistants (OpenAI, Gemini, local models)")
                    }
                }

                SettingsSwitch {
                    setting: "translator.enable"
                    buttonIcon: "translate"
                    text: Translation.tr("Translator")
                    checked: Config.options?.translator?.enable ?? false
                    onCheckedChanged: Config.setNestedValue("translator.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("Translate text between languages")
                    }
                }

                SettingsSwitch {
                    setting: "policies.weeb"
                    buttonIcon: "bookmark_heart"
                    text: Translation.tr("Anime")
                    readonly property int currentWeebPolicy: Config.options?.policies?.weeb ?? 0
                    checked: currentWeebPolicy !== 0
                    onCheckedChanged: {
                        // Preserve "Closet" (2) if it was set, otherwise use "Yes" (1)
                        const newValue = checked ? (currentWeebPolicy === 2 ? 2 : 1) : 0
                        Config.setNestedValue("policies.weeb", newValue)
                    }
                    StyledToolTip {
                        text: Translation.tr("Browse anime artwork from booru sites")
                    }
                }

                SettingsSwitch {
                    setting: "wallhaven.enable"
                    buttonIcon: "image"
                    text: Translation.tr("Wallhaven")
                    checked: Config.options?.wallhaven?.enable ?? true
                    onCheckedChanged: Config.setNestedValue("wallhaven.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("Browse and download wallpapers from Wallhaven")
                    }
                }

                SettingsSwitch {
                    setting: "news.enable"
                    buttonIcon: "newspaper"
                    text: Translation.tr("News")
                    checked: Config.options?.news?.enable ?? true
                    onCheckedChanged: Config.setNestedValue("news.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("Local and topic headlines from Google News")
                    }
                }

                SettingsSwitch {
                    setting: "animeSchedule.enable"
                    buttonIcon: "calendar_month"
                    text: Translation.tr("Anime Schedule")
                    checked: Config.options?.animeSchedule?.enable ?? false
                    onCheckedChanged: Config.setNestedValue("animeSchedule.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("View anime airing schedule, seasonal and top anime")
                    }
                }

                SettingsSwitch {
                    setting: "material.sidebar.tools.enable"
                    buttonIcon: "build"
                    text: Translation.tr("Tools")
                    checked: Config.options.material.sidebar?.tools?.enable ?? false
                    onCheckedChanged: Config.setNestedValue("material.sidebar.tools.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("Niri debug options and quick actions")
                    }
                }

                SettingsSwitch {
                    setting: "material.sidebar.software.enable"
                    buttonIcon: "store"
                    text: Translation.tr("Software")
                    checked: Config.options.material.sidebar?.software?.enable ?? false
                    onCheckedChanged: Config.setNestedValue("material.sidebar.software.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("Browse and install curated companion apps")
                    }
                }

                SettingsSwitch {
                    setting: "ytmusic.enable"
                    buttonIcon: "library_music"
                    text: Translation.tr("YT Music")
                    checked: Config.options?.ytmusic?.enable ?? false
                    onCheckedChanged: Config.setNestedValue("ytmusic.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("Search and play music from YouTube using yt-dlp")
                    }
                }

                // Only where the runtime can host Chromium (SidebarLeftContent.webAppsAvailable)
                SettingsSwitch {
                    setting: "material.sidebar.plugins.enable"
                    visible: SystemInfo.runtimeHas(["webengine"])
                    buttonIcon: "extension"
                    text: Translation.tr("Web Apps")
                    checked: Config.options?.material?.sidebar?.plugins?.enable ?? false
                    onCheckedChanged: Config.setNestedValue("material.sidebar.plugins.enable", checked)
                    StyledToolTip {
                        text: Translation.tr("Embed web apps like Discord, YouTube Music and more in the sidebar")
                    }
                }
            }

        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isIiActive && !(Config.options?.material?.settingsUi?.easyMode ?? false) && root.activeSection === "right"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "right"
        expanded: true
        icon: "last_page"
        title: Translation.tr("Right sidebar")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Right sidebar header")
                tooltip: Translation.tr("Look of the system section at the top of the right sidebar")

                ConfigSelectionArray {
                    setting: "material.sidebar.right.headerStyle"
                    Layout.fillWidth: false
                    currentValue: Config.options?.material?.sidebar?.right?.headerStyle ?? "profile"
                    onSelected: newValue => {
                        Config.setNestedValue("material.sidebar.right.headerStyle", newValue);
                    }
                    options: [
                        { displayName: Translation.tr("Profile card"), icon: "account_box", value: "profile" },
                        { displayName: Translation.tr("Classic"), icon: "view_agenda", value: "classic" }
                    ]
                }

                ContentSubsectionLabel {
                    visible: (Config.options?.material?.sidebar?.right?.headerStyle ?? "profile") === "profile"
                    text: Translation.tr("Profile picture")
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: (Config.options?.material?.sidebar?.right?.headerStyle ?? "profile") === "profile"

                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: width / 2
                        color: Appearance.colors.colLayer2
                        border.width: 1
                        border.color: Appearance.colors.colPrimary

                        ClippingRectangle {
                            anchors.centerIn: parent
                            width: parent.width - 4
                            height: parent.height - 4
                            radius: width / 2
                            color: "transparent"

                            Image {
                                id: profileAvatarPreview
                                anchors.fill: parent
                                source: profileAvatarResolver.resolvedSource
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                smooth: true
                                visible: status === Image.Ready
                            }
                        }

                        QtObject {
                            id: profileAvatarResolver
                            property int avatarIndex: 0
                            readonly property string resolvedSource: Directories.avatarSourceAt(avatarIndex)
                            readonly property string primaryWatch: Directories.userAvatarSourcePrimary
                            onPrimaryWatchChanged: avatarIndex = 0
                            readonly property int imgStatus: profileAvatarPreview.status
                            onImgStatusChanged: {
                                if (imgStatus !== Image.Error)
                                    return
                                const next = avatarIndex + 1
                                if (next < Directories.userAvatarPaths.length)
                                    avatarIndex = next
                            }
                        }

                        MaterialSymbol {
                            anchors.centerIn: parent
                            visible: profileAvatarPreview.status !== Image.Ready
                            text: "person"
                            iconSize: 20
                            color: Appearance.colors.colPrimary
                        }
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Translation.tr("Manage my account")
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colSubtext
                        elide: Text.ElideMiddle
                        wrapMode: Text.NoWrap
                    }

                    RippleButtonWithIcon {
                        materialIcon: "folder_open"
                        mainText: Translation.tr("Choose")
                        onClicked: profileAvatarDialog.open()
                    }

                    RippleButtonWithIcon {
                        materialIcon: "manage_accounts"
                        mainText: Translation.tr("Manage my account")
                        onClicked: root.openAccountSettings()
                    }
                }

                FilePickerDialog {
                    id: profileAvatarDialog
                    title: Translation.tr("Profile picture")
                    nameFilters: [
                        Translation.tr("Images") + " (*.png *.jpg *.jpeg *.webp *.bmp *.avif)",
                        Translation.tr("All files") + " (*)"
                    ]
                    onAccepted: {
                        root.pendingProfileAvatarPath = FileUtils.trimFileProtocol(String(selectedFile))
                        setProfileAvatarProcess.running = true
                    }
                }

                SettingsNativeDialogGuard {
                    dialog: profileAvatarDialog
                    dialogKey: "profile-avatar"
                }

                ContentSubsectionLabel {
                    visible: (Config.options?.material?.sidebar?.right?.headerStyle ?? "profile") === "profile"
                    text: Translation.tr("Banner")
                }

                ConfigSelectionArray {
                    setting: "material.sidebar.right.headerBanner"
                    Layout.fillWidth: false
                    visible: (Config.options?.material?.sidebar?.right?.headerStyle ?? "profile") === "profile"
                    currentValue: Config.options?.material?.sidebar?.right?.headerBanner ?? "wallpaper"
                    onSelected: newValue => {
                        Config.setNestedValue("material.sidebar.right.headerBanner", newValue);
                    }
                    options: [
                        { displayName: Translation.tr("Wallpaper"), icon: "wallpaper", value: "wallpaper" },
                        { displayName: Translation.tr("Custom media"), icon: "perm_media", value: "custom" },
                        { displayName: Translation.tr("Solid"), icon: "format_color_fill", value: "solid" },
                        { displayName: Translation.tr("None"), icon: "block", value: "none" }
                    ]
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: (Config.options?.material?.sidebar?.right?.headerStyle ?? "profile") === "profile"
                        && (Config.options?.material?.sidebar?.right?.headerBanner ?? "wallpaper") === "custom"

                    StyledText {
                        Layout.fillWidth: true
                        text: (Config.options?.material?.sidebar?.right?.headerBannerPath ?? "").length > 0
                            ? Directories.shortHomePath(Config.options.material.sidebar.right.headerBannerPath)
                            : Translation.tr("No media selected")
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colSubtext
                        elide: Text.ElideMiddle
                        wrapMode: Text.NoWrap
                    }

                    RippleButtonWithIcon {
                        materialIcon: "folder_open"
                        mainText: Translation.tr("Choose")
                        onClicked: bannerImageDialog.open()
                    }
                }

                FilePickerDialog {
                    id: bannerImageDialog
                    title: Translation.tr("Choose header media")
                    nameFilters: [
                        Translation.tr("Images and animations") + " (*.png *.jpg *.jpeg *.webp *.bmp *.avif *.gif *.mp4 *.webm *.mkv *.avi *.mov)",
                        Translation.tr("All files") + " (*)"
                    ]
                    onAccepted: Config.setNestedValue("material.sidebar.right.headerBannerPath",
                        FileUtils.trimFileProtocol(String(selectedFile)))
                }

                SettingsNativeDialogGuard {
                    dialog: bannerImageDialog
                    dialogKey: "sidebar-header-media"
                }
            }


            ContentSubsection {
                id: rightSidebarWidgets
                title: Translation.tr("Right Sidebar")
                tooltip: Translation.tr("Toggle which widgets appear in the right sidebar")

                readonly property var defaults: ["calendar", "todo", "notepad", "calculator", "sysmon", "weather", "timer"]

                function isEnabled(widgetId) {
                    return (Config.options?.material?.sidebar?.right?.enabledWidgets ?? defaults).includes(widgetId)
                }

                function settingOf(widgetId, alongside = []) {
                    const own = ConfigFactory.member("material.sidebar.right.enabledWidgets", [widgetId])
                    return { modified: own.modified || ConfigFactory.modified(alongside),
                        restore: () => { own.restore(); ConfigFactory.restore(alongside) } }
                }

                function setWidget(widgetId, active) {
                    _log(`[RightSidebar] setWidget(${widgetId}, ${active})`)
                    let current = [...(Config.options?.material?.sidebar?.right?.enabledWidgets ?? defaults)]
                    _log(`[RightSidebar] Current widgets:`, JSON.stringify(current))

                    if (active && !current.includes(widgetId)) {
                        current.push(widgetId)
                        _log(`[RightSidebar] Adding ${widgetId}, new array:`, JSON.stringify(current))
                        Config.setNestedValue("material.sidebar.right.enabledWidgets", current)
                    } else if (!active && current.includes(widgetId)) {
                        current.splice(current.indexOf(widgetId), 1)
                        _log(`[RightSidebar] Removing ${widgetId}, new array:`, JSON.stringify(current))
                        Config.setNestedValue("material.sidebar.right.enabledWidgets", current)
                    } else {
                        _log(`[RightSidebar] No change needed`)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "calendar_month"
                    text: Translation.tr("Calendar")
                    setting: rightSidebarWidgets.settingOf("calendar")
                    checked: rightSidebarWidgets.isEnabled("calendar")
                    onClicked: {
                        rightSidebarWidgets.setWidget("calendar", checked)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "event_upcoming"
                    text: Translation.tr("Events")
                    setting: rightSidebarWidgets.settingOf("events")
                    checked: rightSidebarWidgets.isEnabled("events")
                    onClicked: {
                        rightSidebarWidgets.setWidget("events", checked)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "done_outline"
                    text: Translation.tr("To Do")
                    setting: rightSidebarWidgets.settingOf("todo")
                    checked: rightSidebarWidgets.isEnabled("todo")
                    onClicked: {
                        rightSidebarWidgets.setWidget("todo", checked)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "edit_note"
                    text: Translation.tr("Notepad")
                    setting: rightSidebarWidgets.settingOf("notepad")
                    checked: rightSidebarWidgets.isEnabled("notepad")
                    onClicked: {
                        rightSidebarWidgets.setWidget("notepad", checked)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "calculate"
                    text: Translation.tr("Calculator")
                    setting: rightSidebarWidgets.settingOf("calculator")
                    checked: rightSidebarWidgets.isEnabled("calculator")
                    onClicked: {
                        rightSidebarWidgets.setWidget("calculator", checked)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "monitor_heart"
                    text: Translation.tr("System Monitor")
                    setting: rightSidebarWidgets.settingOf("sysmon")
                    checked: rightSidebarWidgets.isEnabled("sysmon")
                    onClicked: {
                        rightSidebarWidgets.setWidget("sysmon", checked)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "partly_cloudy_day"
                    text: Translation.tr("Weather")
                    setting: rightSidebarWidgets.settingOf("weather")
                    checked: rightSidebarWidgets.isEnabled("weather")
                    onClicked: {
                        rightSidebarWidgets.setWidget("weather", checked)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "schedule"
                    text: Translation.tr("Timer")
                    setting: rightSidebarWidgets.settingOf("timer")
                    checked: rightSidebarWidgets.isEnabled("timer")
                    onClicked: {
                        rightSidebarWidgets.setWidget("timer", checked)
                    }
                }

                SettingsSwitch {
                    buttonIcon: "av_timer"
                    text: Translation.tr("Screen Time")
                    setting: rightSidebarWidgets.settingOf("screentime", ["screenTime.enable"])
                    checked: rightSidebarWidgets.isEnabled("screentime")
                    onClicked: {
                        rightSidebarWidgets.setWidget("screentime", checked)
                        Config.setNestedValue("screenTime.enable", checked)
                    }
                }

                ContentSubsection {
                    visible: Config.options?.screenTime?.enable ?? false
                    title: Translation.tr("Keep screen time for")
                    ConfigSelectionArray {
                        setting: "screenTime.retentionDays"
                        currentValue: Config.options?.screenTime?.retentionDays ?? 30
                        onSelected: newValue => Config.setNestedValue("screenTime.retentionDays", newValue)
                        options: [
                            { displayName: Translation.tr("%1 days").arg(7), value: 7 },
                            { displayName: Translation.tr("%1 days").arg(30), value: 30 },
                            { displayName: Translation.tr("%1 days").arg(90), value: 90 },
                            { displayName: Translation.tr("%1 days").arg(365), value: 365 }
                        ]
                    }
                }

                // Installed hub widgets with a face for this side (BottomWidgetGroup.hubTabs).
                Repeater {
                    model: CustomWidgets.ready ? CustomWidgets.widgets.filter(widget => {
                        const face = widget.faces?.ii
                        const slots = Array.from(face?.slots ?? [])
                        return String(face?.path ?? "").length > 0 && (slots.length === 0 || slots.includes("sidebar.right"))
                    }) : []
                    delegate: SettingsSwitch {
                        required property var modelData
                        buttonIcon: modelData.icon
                        text: modelData.name
                        setting: rightSidebarWidgets.settingOf("custom." + modelData.id)
                        checked: rightSidebarWidgets.isEnabled("custom." + modelData.id)
                        onClicked: rightSidebarWidgets.setWidget("custom." + modelData.id, checked)
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Quick toggles")

                ConfigSelectionArray {
                    setting: "material.sidebar.quickToggles.style"
                    Layout.fillWidth: false
                    currentValue: Config.options.material.sidebar.quickToggles.style
                    onSelected: newValue => {
                        Config.setNestedValue("material.sidebar.quickToggles.style", newValue);
                    }
                    options: [
                        { displayName: Translation.tr("Classic"), icon: "password_2", value: "classic" },
                        { displayName: Translation.tr("Android"), icon: "action_key", value: "android" }
                    ]
                }

                ConfigSpinBox {
                    setting: "material.sidebar.quickToggles.android.columns"
                    enabled: Config.options.material.sidebar.quickToggles.style === "android"
                    icon: "splitscreen_left"
                    text: Translation.tr("Columns")
                    value: Config.options.material.sidebar.quickToggles.android.columns
                    from: 1
                    to: 8
                    stepSize: 1
                    onValueModified: {
                        Config.setNestedValue("material.sidebar.quickToggles.android.columns", value);
                    }
                    StyledToolTip {
                        text: Translation.tr("Number of columns for the Android-style quick settings grid")
                    }
                }

                SettingsSwitch {
                    setting: "vpn.quickToggle"
                    buttonIcon: "vpn_key"
                    text: Translation.tr("VPN button in quick controls")
                    checked: Config.options?.vpn?.quickToggle ?? true
                    onCheckedChanged: Config.setNestedValue("vpn.quickToggle", checked)
                    StyledToolTip {
                        text: Translation.tr("For the classic buttons and the control panel. The Android grid adds it in its edit mode.")
                    }
                }
            }


            ContentSubsection {
                title: Translation.tr("Sliders")

                SettingsSwitch {
                    setting: "material.sidebar.quickSliders.enable"
                    buttonIcon: "check"
                    text: Translation.tr("Enable")
                    checked: Config.options.material.sidebar.quickSliders.enable
                    onCheckedChanged: {
                        Config.setNestedValue("material.sidebar.quickSliders.enable", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show volume/brightness/mic sliders in the sidebar")
                    }
                }

                SettingsSwitch {
                    setting: "material.sidebar.quickSliders.showBrightness"
                    buttonIcon: "brightness_6"
                    text: Translation.tr("Brightness")
                    enabled: Config.options.material.sidebar.quickSliders.enable
                    checked: Config.options.material.sidebar.quickSliders.showBrightness
                    onCheckedChanged: {
                        Config.setNestedValue("material.sidebar.quickSliders.showBrightness", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show brightness slider")
                    }
                }

                SettingsSwitch {
                    setting: "material.sidebar.quickSliders.showVolume"
                    buttonIcon: "volume_up"
                    text: Translation.tr("Volume")
                    enabled: Config.options.material.sidebar.quickSliders.enable
                    checked: Config.options.material.sidebar.quickSliders.showVolume
                    onCheckedChanged: {
                        Config.setNestedValue("material.sidebar.quickSliders.showVolume", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show volume slider")
                    }
                }

                SettingsSwitch {
                    setting: "material.sidebar.quickSliders.showMic"
                    buttonIcon: "mic"
                    text: Translation.tr("Microphone")
                    enabled: Config.options.material.sidebar.quickSliders.enable
                    checked: Config.options.material.sidebar.quickSliders.showMic
                    onCheckedChanged: {
                        Config.setNestedValue("material.sidebar.quickSliders.showMic", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show microphone input level slider")
                    }
                }
            }

        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isIiActive && !(Config.options?.material?.settingsUi?.easyMode ?? false) && root.activeSection === "media"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "media"
        expanded: true
        icon: "music_note"
        title: Translation.tr("Media & content")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("YT Music")
                tooltip: Translation.tr("Control how next-track notifications behave")
                visible: Config.options?.ytmusic?.enable ?? false

                SettingsSwitch {
                    setting: "ytmusic.upNextNotifications"
                    buttonIcon: "music_note"
                    text: Translation.tr("Up Next notifications")
                    checked: Config.options?.ytmusic?.upNextNotifications ?? true
                    onCheckedChanged: Config.setNestedValue("ytmusic.upNextNotifications", checked)
                    StyledToolTip {
                        text: Translation.tr("Show a desktop notification with the upcoming track when playback auto-advances")
                    }
                }

                SettingsSwitch {
                    setting: "ytmusic.suppressUpNextInFullscreen"
                    buttonIcon: "sports_esports"
                    text: Translation.tr("Mute while fullscreen or GameMode")
                    enabled: Config.options?.ytmusic?.upNextNotifications ?? true
                    checked: Config.options?.ytmusic?.suppressUpNextInFullscreen ?? true
                    onCheckedChanged: Config.setNestedValue("ytmusic.suppressUpNextInFullscreen", checked)
                    StyledToolTip {
                        text: Translation.tr("Suppress Up Next notifications when a fullscreen app is active or GameMode is enabled")
                    }
                }

                ConfigSelectionArray {
                    setting: "ytmusic.audioQuality"
                    options: [
                        { displayName: Translation.tr("Best"), icon: "high_quality", value: "best" },
                        { displayName: Translation.tr("Medium (≤128 kbps)"), icon: "graphic_eq", value: "medium" },
                        { displayName: Translation.tr("Low"), icon: "data_saver_on", value: "low" }
                    ]
                    currentValue: Config.options?.ytmusic?.audioQuality ?? "best"
                    onSelected: (newValue) => Config.setNestedValue("ytmusic.audioQuality", newValue)
                    StyledToolTip {
                        text: Translation.tr("Audio quality for playback — lower quality uses less bandwidth")
                    }
                }

                SettingsSwitch {
                    setting: "ytmusic.normalizeVolume"
                    buttonIcon: "graphic_eq"
                    text: Translation.tr("Normalize loudness")
                    checked: Config.options?.ytmusic?.normalizeVolume ?? true
                    onCheckedChanged: Config.setNestedValue("ytmusic.normalizeVolume", checked)
                    StyledToolTip {
                        text: Translation.tr("Even out volume across tracks (EBU R128, like YouTube Music). Disable for the unprocessed stream.")
                    }
                }
            }


            ContentSubsection {
                title: Translation.tr("Anime Schedule")
                visible: Config.options?.animeSchedule?.enable ?? false

                SettingsSwitch {
                    setting: "animeSchedule.showNsfw"
                    buttonIcon: "visibility_off"
                    text: Translation.tr("Show NSFW")
                    checked: Config.options?.animeSchedule?.showNsfw ?? false
                    onCheckedChanged: Config.setNestedValue("animeSchedule.showNsfw", checked)
                    StyledToolTip {
                        text: Translation.tr("Include adult-rated anime in results")
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    MaterialSymbol {
                        text: "play_circle"
                        iconSize: Appearance.font.pixelSize.larger
                        color: Appearance.colors.colOnLayer1
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        StyledText {
                            text: Translation.tr("Watch site")
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: Appearance.colors.colOnLayer1
                        }

                        MaterialTextField {
                            setting: "animeSchedule.watchSite"
                            Layout.fillWidth: true
                            placeholderText: "https://9animetv.to/search?keyword=%s"
                            text: Config.options?.animeSchedule?.watchSite ?? ""
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colOnSurface
                            placeholderTextColor: Appearance.colors.colSubtext
                            background: Rectangle {
                                color: Appearance.colors.colLayer1
                                radius: Appearance.rounding.small
                                border.width: parent.activeFocus ? 2 : 1
                                border.color: parent.activeFocus ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                            }
                            onTextEdited: Config.setNestedValue("animeSchedule.watchSite", text)

                            StyledToolTip {
                                text: Translation.tr("Custom streaming site URL. Use %s for search query.")
                            }
                        }
                    }
                }
            }


            ContentSubsection {
                title: Translation.tr("Gelbooru")
                visible: (Config.options?.policies?.weeb ?? 0) !== 0

                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Gelbooru currently requires account API credentials for API access.")
                    wrapMode: Text.Wrap
                    color: Appearance.colors.colSubtext
                    font.pixelSize: Appearance.font.pixelSize.smaller
                }

                ConfigRow {
                    Layout.fillWidth: true
                    spacing: 6

                    MaterialTextField {
                        setting: "booru.gelbooru.userId"
                        Layout.fillWidth: true
                        placeholderText: Translation.tr("User ID")
                        text: Config.options?.booru?.gelbooru?.userId ?? ""
                        onEditingFinished: Config.setNestedValue("booru.gelbooru.userId", text.trim())
                    }

                    MaterialTextField {
                        setting: "booru.gelbooru.apiKey"
                        Layout.fillWidth: true
                        placeholderText: Translation.tr("API key")
                        echoMode: TextInput.Password
                        text: Config.options?.booru?.gelbooru?.apiKey ?? ""
                        onEditingFinished: Config.setNestedValue("booru.gelbooru.apiKey", text.trim())
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Booru download paths")
                visible: (Config.options?.policies?.weeb ?? 0) !== 0

                ContentSubsectionLabel {
                    text: Translation.tr("SFW download folder (empty = wallpapers dir)")
                }
                MaterialTextField {
                    setting: "booru.downloadPath.sfw"
                    Layout.fillWidth: true
                    placeholderText: Directories.wallpapersPath
                    text: Config.options?.booru?.downloadPath?.sfw ?? ""
                    onEditingFinished: Config.setNestedValue("booru.downloadPath.sfw", text)
                }

                ContentSubsectionLabel {
                    text: Translation.tr("NSFW download folder (empty = wallpapers/pepper)")
                }
                MaterialTextField {
                    setting: "booru.downloadPath.nsfw"
                    Layout.fillWidth: true
                    placeholderText: Directories.wallpapersPath + "/pepper"
                    text: Config.options?.booru?.downloadPath?.nsfw ?? ""
                    onEditingFinished: Config.setNestedValue("booru.downloadPath.nsfw", text)
                }
            }


            ContentSubsection {
                title: Translation.tr("Wallhaven")
                visible: Config.options?.wallhaven?.enable ?? true

                ConfigSpinBox {
                    setting: "wallhaven.limit"
                    icon: "format_list_numbered"
                    text: Translation.tr("Results per page")
                    value: Config.options?.wallhaven?.limit ?? 24
                    from: 12
                    to: 72
                    stepSize: 4
                    onValueModified: Config.setNestedValue("wallhaven.limit", value)
                    StyledToolTip {
                        text: Translation.tr("Number of wallpapers to fetch per request")
                    }
                }

                ConfigRow {
                    Layout.fillWidth: true
                    spacing: 6

                    MaterialSymbol {
                        text: "key"
                        iconSize: Appearance.font.pixelSize.larger
                        color: Appearance.colors.colSubtext
                    }
                    StyledText {
                        text: Translation.tr("API key")
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnSurface
                    }
                    MaterialTextField {
                        id: wallhavenApiInput
                        setting: "wallhaven.apiKey"
                        Layout.fillWidth: true
                        placeholderText: Translation.tr("Optional - for NSFW content")
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnSurface
                        placeholderTextColor: Appearance.colors.colSubtext
                        echoMode: TextInput.Password
                        text: Config.options?.wallhaven?.apiKey ?? ""
                        background: Rectangle {
                            color: Appearance.colors.colLayer1
                            radius: Appearance.rounding.small
                            border.width: wallhavenApiInput.activeFocus ? 2 : 1
                            border.color: wallhavenApiInput.activeFocus ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                        }
                        onTextChanged: Config.setNestedValue("wallhaven.apiKey", text)
                    }
                }
            }

        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isIiActive && !(Config.options?.material?.settingsUi?.easyMode ?? false) && root.activeSection === "open"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "open"
        expanded: true
        icon: "swipe"
        title: Translation.tr("Opening")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Side edge open")
                tooltip: Translation.tr("Open the left or right sidebar by touching that screen edge")

                ConfigRow {
                    uniform: true
                    SettingsSwitch {
                        setting: "material.sidebar.edgeOpen.enable"
                        buttonIcon: "dock_to_left"
                        text: Translation.tr("Hover screen edges")
                        checked: Config.options?.material?.sidebar?.edgeOpen?.enable ?? false
                        onCheckedChanged: Config.setNestedValue("material.sidebar.edgeOpen.enable", checked)
                    }
                    ConfigSpinBox {
                        setting: "material.sidebar.edgeOpen.regionWidth"
                        icon: "width"
                        text: Translation.tr("Trigger width (px)")
                        value: Config.options?.material?.sidebar?.edgeOpen?.regionWidth ?? 2
                        from: 1
                        to: 12
                        stepSize: 1
                        enabled: Config.options?.material?.sidebar?.edgeOpen?.enable ?? false
                        opacity: enabled ? 1 : 0.5
                        onValueModified: Config.setNestedValue("material.sidebar.edgeOpen.regionWidth", value)
                    }
                }
            }


            ContentSubsection {
                title: Translation.tr("Corner open")
                tooltip: Translation.tr("Allows you to open sidebars by clicking or hovering screen corners regardless of bar position")
                ConfigRow {
                    uniform: true
                    SettingsSwitch {
                        setting: "cornerOpen.enable"
                        buttonIcon: "check"
                        text: Translation.tr("Enable")
                        checked: Config.options.cornerOpen.enable
                        onCheckedChanged: {
                            Config.setNestedValue("cornerOpen.enable", checked);
                        }
                        StyledToolTip {
                            text: Translation.tr("Allow opening sidebars by interacting with screen corners")
                        }
                    }
                }
                SettingsSwitch {
                    setting: "cornerOpen.clickless"
                    buttonIcon: "highlight_mouse_cursor"
                    text: Translation.tr("Hover to trigger")
                    checked: Config.options.cornerOpen.clickless
                    onCheckedChanged: {
                        Config.setNestedValue("cornerOpen.clickless", checked);
                    }

                    StyledToolTip {
                        text: Translation.tr("When this is off you'll have to click")
                    }
                }
                ConfigRow {
                    SettingsSwitch {
                        setting: "cornerOpen.clicklessCornerEnd"
                        enabled: !Config.options.cornerOpen.clickless
                        text: Translation.tr("Force hover open at absolute corner")
                        checked: Config.options.cornerOpen.clicklessCornerEnd
                        onCheckedChanged: {
                            Config.setNestedValue("cornerOpen.clicklessCornerEnd", checked);
                        }

                        StyledToolTip {
                            text: Translation.tr("When the previous option is off and this is on,\nyou can still hover the corner's end to open sidebar,\nand the remaining area can be used for volume/brightness scroll")
                        }
                    }
                    ConfigSpinBox {
                        setting: "cornerOpen.clicklessCornerVerticalOffset"
                        icon: "arrow_cool_down"
                        text: Translation.tr("with vertical offset")
                        unit: "px"
                        value: Config.options.cornerOpen.clicklessCornerVerticalOffset
                        from: 0
                        to: 20
                        stepSize: 1
                        onValueModified: {
                            Config.setNestedValue("cornerOpen.clicklessCornerVerticalOffset", value);
                        }
                        StyledToolTip {
                            text: Translation.tr("Why this is cool:\nFor non-0 values, it won't trigger when you reach the\nscreen corner along the horizontal edge, but it will when\nyou do along the vertical edge")
                        }
                    }
                }

                ConfigRow {
                    uniform: true
                    SettingsSwitch {
                        setting: "cornerOpen.bottom"
                        buttonIcon: "vertical_align_bottom"
                        text: Translation.tr("Place at bottom")
                        checked: Config.options.cornerOpen.bottom
                        onCheckedChanged: {
                            Config.setNestedValue("cornerOpen.bottom", checked);
                        }

                        StyledToolTip {
                            text: Translation.tr("Place the corners to trigger at the bottom")
                        }
                    }
                    SettingsSwitch {
                        setting: "cornerOpen.valueScroll"
                        buttonIcon: "unfold_more_double"
                        text: Translation.tr("Value scroll")
                        checked: Config.options.cornerOpen.valueScroll
                        onCheckedChanged: {
                            Config.setNestedValue("cornerOpen.valueScroll", checked);
                        }

                        StyledToolTip {
                            text: Translation.tr("Brightness and volume")
                        }
                    }
                }
                SettingsSwitch {
                    setting: "cornerOpen.visualize"
                    buttonIcon: "visibility"
                    text: Translation.tr("Visualize region")
                    checked: Config.options.cornerOpen.visualize
                    onCheckedChanged: {
                        Config.setNestedValue("cornerOpen.visualize", checked);
                    }
                    StyledToolTip {
                        text: Translation.tr("Show a colored overlay indicating the corner trigger areas (debug)")
                    }
                }
                ConfigRow {
                    ConfigSpinBox {
                        setting: "cornerOpen.cornerRegionWidth"
                        icon: "arrow_range"
                        text: Translation.tr("Region width")
                        unit: "px"
                        value: Config.options.cornerOpen.cornerRegionWidth
                        from: 1
                        to: 300
                        stepSize: 1
                        onValueModified: {
                            Config.setNestedValue("cornerOpen.cornerRegionWidth", value);
                        }
                        StyledToolTip {
                            text: Translation.tr("Horizontal size of the active corner area")
                        }
                    }
                    ConfigSpinBox {
                        setting: "cornerOpen.cornerRegionHeight"
                        icon: "height"
                        text: Translation.tr("Region height")
                        unit: "px"
                        value: Config.options.cornerOpen.cornerRegionHeight
                        from: 1
                        to: 300
                        stepSize: 1
                        onValueModified: {
                            Config.setNestedValue("cornerOpen.cornerRegionHeight", value);
                        }
                        StyledToolTip {
                            text: Translation.tr("Vertical size of the active corner area")
                        }
                    }
                }
            }
        }
    }
        }
    }

}
