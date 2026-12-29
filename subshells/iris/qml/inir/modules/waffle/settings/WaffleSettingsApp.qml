import inir
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions as CF
import inir.modules.waffle.looks
import inir.modules.waffle.settings
import inir.host

ApplicationWindow {
    id: root
    
    property bool uiReady: Config.ready
    property string pendingStartSection: ""
    
    property var pages: [
        {
            name: Translation.tr("Home"),
            desc: Translation.tr("What you change most"),
            icon: "flash-on",
            component: Qt.resolvedUrl("pages/WQuickPage.qml")
        },
        {
            name: Translation.tr("General"),
            desc: Translation.tr("Keyboard indicators, welcome screen and game mode"),
            icon: "settings",
            component: Qt.resolvedUrl("pages/WGeneralPage.qml")
        },
        {
            name: Translation.tr("Taskbar"),
            desc: Translation.tr("Alignment, icons, clock, tray"),
            icon: "pin",
            component: Qt.resolvedUrl("pages/WBarPage.qml")
        },
        {
            name: Translation.tr("Background"),
            desc: Translation.tr("Wallpaper, slideshow, effects"),
            icon: "image",
            component: Qt.resolvedUrl("pages/WBackgroundPage.qml")
        },
        {
            name: Translation.tr("Themes"),
            desc: Translation.tr("Browse and apply themes"),
            icon: "dark-theme",
            component: Qt.resolvedUrl("pages/WThemesPage.qml")
        },
        {
            name: Translation.tr("Gowall"),
            desc: Translation.tr("Recolor wallpapers to your theme"),
            icon: "wand",
            component: Qt.resolvedUrl("pages/WGowallPage.qml")
        },
        {
            name: Translation.tr("Interface"),
            desc: Translation.tr("Action Center, recording and overlays"),
            icon: "board",
            component: Qt.resolvedUrl("pages/WInterfacePage.qml")
        },
        {
            name: Translation.tr("Modules"),
            desc: Translation.tr("Which parts of the shell run"),
            icon: "settings-cog-multiple",
            component: Qt.resolvedUrl("pages/WModulesPage.qml")
        },
        {
            name: Translation.tr("Waffle Style"),
            desc: Translation.tr("Waffle's look and its details"),
            icon: "start-here",
            component: Qt.resolvedUrl("pages/WWaffleStylePage.qml")
        },
        {
            name: Translation.tr("Shortcuts"),
            desc: Translation.tr("Every key combination"),
            icon: "keyboard",
            component: Qt.resolvedUrl("pages/WShortcutsPage.qml")
        },
        {
            name: Translation.tr("About"),
            desc: Translation.tr("Version, system, credits"),
            icon: "info",
            component: Qt.resolvedUrl("pages/WAboutPage.qml")
        },
        {
            name: Translation.tr("Monitors"),
            desc: Translation.tr("What shows on each display"),
            icon: "desktop",
            component: Qt.resolvedUrl("pages/WMonitorVisibilityPage.qml")
        },
        {
            name: Translation.tr("Autostart"),
            desc: Translation.tr("Apps that start with Shima"),
            icon: "power",
            component: Qt.resolvedUrl("pages/WAutostartPage.qml")
        },
        {
            name: Translation.tr("Workspace Strip"),
            desc: Translation.tr("The workspace switcher at the screen edge"),
            icon: "panel-left-expand",
            component: Qt.resolvedUrl("pages/WWorkspaceStripPage.qml")
        },
        {
            name: Translation.tr("Mascot"),
            desc: Translation.tr("Kira on your desktop"),
            icon: "people",
            component: Qt.resolvedUrl("pages/WMascotPage.qml")
        },
        {
            name: Translation.tr("AI"),
            desc: Translation.tr("Models, providers, privacy"),
            icon: "wand",
            component: Qt.resolvedUrl("pages/WAiPage.qml")
        },
        {
            name: Translation.tr("Effects"),
            desc: Translation.tr("Blur, glass, motion"),
            icon: "eye",
            component: Qt.resolvedUrl("pages/WEffectsPage.qml")
        },
        {
            name: Translation.tr("Shell Layout"),
            desc: Translation.tr("Move and size the panels"),
            icon: "panel-left-contract",
            component: Qt.resolvedUrl("pages/WShellLayoutPage.qml")
        },
        {
            key: "hub",
            name: Translation.tr("Hub"),
            desc: Translation.tr("Widgets, themes and web apps"),
            icon: "store-microsoft",
            component: Qt.resolvedUrl("pages/WHubPage.qml")
        },
        {
            key: "display",
            name: Translation.tr("Display"),
            desc: Translation.tr("Arrangement, scale, resolution, colour, workspaces"),
            icon: "desktop-edit",
            component: Qt.resolvedUrl("pages/WDisplayPage.qml")
        },
        {
            key: "windows",
            name: Translation.tr("Windows"),
            desc: Translation.tr("Layout, app rules, borders, movement"),
            icon: "window-multiple",
            component: Qt.resolvedUrl("pages/WWindowsPage.qml")
        },
        {
            key: "devices",
            name: Translation.tr("Devices"),
            desc: Translation.tr("Keyboard, mouse, trackpad, pen, touch"),
            icon: "phone-desktop",
            component: Qt.resolvedUrl("pages/WDevicesPage.qml")
        },
        {
            key: "widgets",
            name: Translation.tr("Desktop widgets"),
            desc: Translation.tr("Show on desktop"),
            icon: "board",
            component: Qt.resolvedUrl("pages/WWidgetsPage.qml")
        },
        {
            key: "today",
            name: Translation.tr("Today"),
            desc: Translation.tr("Weather, media and quick actions"),
            icon: "schedule",
            component: Qt.resolvedUrl("pages/WTodayPage.qml")
        },
        {
            key: "colors",
            name: Translation.tr("Colors"),
            desc: Translation.tr("Mode, accent and wallpaper palette"),
            icon: "color",
            component: Qt.resolvedUrl("pages/WColorsPage.qml")
        },
        {
            key: "appcolors",
            name: Translation.tr("App colors"),
            desc: Translation.tr("Apps, terminal and visualizer"),
            icon: "apps",
            component: Qt.resolvedUrl("pages/WAppColorsPage.qml")
        },
        {
            key: "fonts",
            name: Translation.tr("Fonts"),
            desc: Translation.tr("Font family and scale"),
            icon: "text-font",
            component: Qt.resolvedUrl("pages/WFontsPage.qml")
        },
        {
            key: "sound",
            name: Translation.tr("Sound"),
            desc: Translation.tr("Volume, sound pack and event sounds"),
            icon: "speaker-2",
            component: Qt.resolvedUrl("pages/WSoundPage.qml")
        },
        {
            key: "power",
            name: Translation.tr("Power"),
            desc: Translation.tr("Battery, idle and sleep"),
            icon: "battery-charge",
            component: Qt.resolvedUrl("pages/WPowerPage.qml")
        },
        {
            key: "time",
            name: Translation.tr("Time & language"),
            desc: Translation.tr("Clock, language and calendar"),
            icon: "clock",
            component: Qt.resolvedUrl("pages/WTimePage.qml")
        },
        {
            key: "network",
            name: Translation.tr("Network & internet"),
            desc: Translation.tr("Connections and hotspot"),
            icon: "wifi-1",
            component: Qt.resolvedUrl("pages/WNetworkPage.qml")
        },
        {
            key: "notifications",
            name: Translation.tr("Notifications"),
            desc: Translation.tr("Banners, history and quiet hours"),
            icon: "alert",
            component: Qt.resolvedUrl("pages/WNotificationsPage.qml")
        },
        {
            key: "start",
            name: Translation.tr("Start"),
            desc: Translation.tr("Layout, columns, labels and size"),
            icon: "start-here",
            component: Qt.resolvedUrl("pages/WStartPage.qml")
        }
    ]

    readonly property var categories: [
        { name: Translation.tr("Home"), icon: "home", pages: [0] },
        { name: Translation.tr("System"), desc: Translation.tr("Sound, power, displays and what starts with you"), icon: "desktop", pages: [19, 27, 31, 28, 11, 12, 1], hero: "system" },
        { name: Translation.tr("Devices"), icon: "phone-desktop", pages: [21] },
        { name: Translation.tr("Network & internet"), icon: "wifi-1", pages: [30] },
        { name: Translation.tr("Personalization"), desc: Translation.tr("Wallpaper, colours, the taskbar and its style"), icon: "paint-bucket", pages: [3, 24, 4, 32, 2, 26, 16, 8, 25, 5].concat(MascotCatalog.packAvailable ? [14] : []), hero: "desktop" },
        { name: Translation.tr("Desktop widgets"), icon: "board", pages: [22] },
        { name: Translation.tr("Today"), icon: "schedule", pages: [23] },
        { name: Translation.tr("Windows & layout"), desc: Translation.tr("How windows open, move and look"), icon: "apps", pages: [20, 6, 7, 17, 13] },
        { name: Translation.tr("Time & language"), icon: "clock", pages: [29] },
        { name: Translation.tr("Keyboard & shortcuts"), icon: "keyboard", pages: [9] },
        { name: Translation.tr("AI"), icon: "wand", pages: [15] },
        { name: Translation.tr("Hub"), icon: "store-microsoft", pages: [18] },
        { name: Translation.tr("About"), icon: "info", pages: [10], apart: true }
    ]

    property int currentPage: 0
    property int _requestedStartPage: -1
    property bool _navigationInitialized: false

    function _persistCurrentPage(): void {
        if (root._navigationInitialized && Persistent.ready && Persistent.states?.settings)
            Persistent.states.settings.wafflePage = Math.max(0, Math.min(root.currentPage, root.pages.length - 1))
    }

    function initializeNavigation(): void {
        if (root._navigationInitialized || !Persistent.ready)
            return
        const persisted = Persistent.states?.settings?.wafflePage ?? 0
        const requested = root._requestedStartPage >= 0 ? root._requestedStartPage : persisted
        root.currentPage = Math.max(0, Math.min(requested, root.pages.length - 1))
        root._navigationInitialized = true
        root._persistCurrentPage()
        root.tryOpenPendingSection()
    }

    onCurrentPageChanged: root._persistCurrentPage()
    
    visible: true
    onClosing: Host.closeSettings()
    title: "Settings — Shima"

    function tryOpenPendingSection(): void {
        if (!root.pendingStartSection || !root.uiReady)
            return

        const targetLabel = root.pendingStartSection
        root.pendingStartSection = ""
        Qt.callLater(() => {
            settingsContent.openSearchResult({
                pageIndex: root.currentPage,
                targetLabel: targetLabel
            })
        })
    }
    
    Component.onCompleted: {
        Host.watchFiles = false
        Config.readWriteDelay = 0
        const startEnv = GlobalStates.settingsWindowPage ?? "";
        const startPage = parseInt(startEnv);
        if (!isNaN(startPage)) root._requestedStartPage = startPage;
        else if (startEnv.length > 0) root._requestedStartPage = root.pages.findIndex(page => page.key === startEnv);

        const startSection = GlobalStates.settingsWindowSection;
        if (startSection)
            root.pendingStartSection = startSection;

        root.initializeNavigation()
    }

    Connections {
        target: Persistent
        function onReadyChanged() { root.initializeNavigation() }
    }

    Connections {
        target: Hub
        ignoreUnknownSignals: true
        function onNavigationRequested(): void {
            const index = root.pages.findIndex(page => page.key === "hub")
            root._requestedStartPage = index
            if (root._navigationInitialized)
                settingsContent.openPage(index)
        }
    }
    
    Connections {
        target: Config
        function onReadyChanged() {
            if (Config.ready) ThemeService.applyCurrentTheme()
            root.tryOpenPendingSection()
        }
    }
    
    minimumWidth: 700
    minimumHeight: 450
    width: 1280
    height: 820
    color: root.uiReady ? Looks.settings.canvas : "transparent"
    
    Item {
        anchors.fill: parent
        visible: !root.uiReady
        
        ColumnLayout {
            anchors.centerIn: parent
            spacing: 16
            
            FluentIcon {
                Layout.alignment: Qt.AlignHCenter
                icon: "settings"
                implicitSize: 32
                color: Looks.colors.accent
                opacity: loadingPulse.running ? 1 : 0.6
                
                SequentialAnimation on opacity {
                    id: loadingPulse
                    running: !root.uiReady
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.3; duration: 800; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 0.9; duration: 800; easing.type: Easing.InOutQuad }
                }
                
                RotationAnimation on rotation {
                    running: !root.uiReady
                    from: 0; to: 360
                    duration: 3000
                    loops: Animation.Infinite
                }
            }
            
            WText {
                Layout.alignment: Qt.AlignHCenter
                text: Translation.tr("Loading...")
                font.pixelSize: Looks.settings.body
                color: Looks.colors.subfg
            }
        }
    }
    
    WSettingsContent {
        id: settingsContent
        anchors.fill: parent
        visible: root.uiReady
        opacity: visible ? 1 : 0
        
        pages: root.pages
        categories: root.categories
        currentPage: root.currentPage
        loadEnabled: root.uiReady && root._navigationInitialized
        onCurrentPageChanged: {
            if (navigationReady && root.currentPage !== currentPage)
                root.currentPage = currentPage
        }
        onCloseRequested: root.close()
        Component.onCompleted: root.tryOpenPendingSection()
        
        Behavior on opacity {
            NumberAnimation { duration: 150; easing.type: Easing.OutQuad }
        }
    }
    
    Shortcut {
        sequence: "Ctrl+PgDown"
        onActivated: settingsContent.stepCategory(1, false)
    }

    Shortcut {
        sequence: "Ctrl+PgUp"
        onActivated: settingsContent.stepCategory(-1, false)
    }

    Shortcut {
        sequence: "Ctrl+Tab"
        onActivated: settingsContent.stepCategory(1, true)
    }

    Shortcut {
        sequence: "Ctrl+Shift+Tab"
        onActivated: settingsContent.stepCategory(-1, true)
    }
}
