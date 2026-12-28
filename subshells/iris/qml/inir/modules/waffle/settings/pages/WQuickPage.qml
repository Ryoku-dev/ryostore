pragma ComponentBehavior: Bound
import inir
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Widgets
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.common.glyph
import inir.modules.waffle.looks
import inir.services
import inir.modules.waffle.settings

WSettingsPage {
    id: root

    settingsPageIndex: 0
    pageTitle: Translation.tr("Quick Settings")
    pageIcon: "flash-on"
    pageDescription: Translation.tr("Fast access to the settings you tweak most")

    readonly property bool multiMonitorEnabled: Config.options?.background?.multiMonitor?.enable ?? false
    readonly property bool colorsOnlyMode: Config.options?.appearance?.wallpaperTheming?.colorsOnlyMode ?? false
    readonly property string previewWallpaperPath: Config.options?.appearance?.wallpaperTheming?.previewSourcePath ?? ""
    readonly property string currentWallpaperPath: Wallpapers.currentWallpaperPathForTarget("waffle", multiMonitorEnabled ? targetMonitor : "")
    readonly property string selectedWallpaperPath: (colorsOnlyMode && previewWallpaperPath.length > 0)
        ? previewWallpaperPath
        : currentWallpaperPath
    readonly property string displayWallpaperPath: selectedWallpaperPath.length > 0
        ? selectedWallpaperPath
        : currentWallpaperPath
    readonly property string currentWpUrl: {
        if (!displayWallpaperPath)
            return ""

        return FileUtils.fileUrl(displayWallpaperPath)
    }
    readonly property bool wpIsVideo: WallpaperListener.isVideoPath(displayWallpaperPath)
    readonly property bool wpIsGif: WallpaperListener.isGifPath(displayWallpaperPath)
    readonly property var activeThemePreset: ThemePresets.getPreset(ThemeService.currentTheme)
    readonly property string activeThemeName: activeThemePreset?.name ?? Translation.tr("Auto")
    readonly property string activeThemeDescription: activeThemePreset?.description ?? Translation.tr("Wallpaper-reactive")
    readonly property string backgroundShortcutSummary: {
        const blur = Config.options?.waffles?.background?.effects?.enableBlur ?? false
        const transitions = Config.options?.waffles?.background?.transition?.enable ?? true
        if (blur && transitions)
            return Translation.tr("Blur + transitions enabled")
        if (blur)
            return Translation.tr("Blur enabled")
        if (transitions)
            return Translation.tr("Transitions enabled")
        return Translation.tr("Static background")
    }
    readonly property string waffleStyleSummary: {
        const palette = Looks.useMaterial
            ? Translation.tr("Material colors")
            : Translation.tr("Native Waffle colors")
        const chrome = Looks.glassActive
            ? Translation.tr("glass chrome")
            : Translation.tr("solid chrome")
        return palette + " · " + chrome
    }
    readonly property string currentScheme: Config.options?.appearance?.palette?.type ?? "auto"
    readonly property string effectiveRecordingPath: {
        const configured = Config.options?.screenRecord?.savePath ?? ""
        return configured.length > 0 ? configured : Directories.videosPath
    }
    readonly property string effectiveScreenshotPath: Directories.screenshotsPath

    property string targetMonitor: {
        if (!root.multiMonitorEnabled)
            return ""

        const primary = GlobalStates.primaryScreen
        const primaryName = primary ? (WallpaperListener.getMonitorName(primary) ?? "") : ""
        if (primaryName)
            return primaryName

        const focused = WallpaperListener.getFocusedMonitor()
        if (focused)
            return focused

        const screens = Quickshell.screens
        if (!screens || screens.length === 0)
            return ""

        return WallpaperListener.getMonitorName(screens[0]) ?? ""
    }

    property string rootWallpaperDir: ""

    readonly property bool isInSubfolder: {
        const current = FileUtils.trimFileProtocol(Wallpapers.effectiveDirectory)
        return root.rootWallpaperDir.length > 0 && current !== root.rootWallpaperDir
    }

    readonly property string currentFolderName: {
        const dir = FileUtils.trimFileProtocol(Wallpapers.effectiveDirectory)
        if (!dir)
            return ""

        const parts = dir.replace(/\/+$/, "").split("/")
        return parts[parts.length - 1] || ""
    }

    readonly property real _dpr: Math.max(
        1, root.QsWindow?.window?.devicePixelRatio ?? 1)

    readonly property string gridThumbnailSizeName: {
        const cell = Math.round(Math.max(1, wallpaperGrid.cellWidth) * root._dpr)
        const auto = Images.thumbnailSizeNameForDimensions(cell, cell)
        return auto
    }

    readonly property int gridThumbnailDecodeWidth: {
        const tier = Images.thumbnailSizes[root.gridThumbnailSizeName] ?? 512
        const wanted = Math.round(Math.max(1, wallpaperGrid.cellWidth) * root._dpr)
        return Math.max(1, Math.min(wanted, tier))
    }

    readonly property int gridThumbnailDecodeHeight: {
        const tier = Images.thumbnailSizes[root.gridThumbnailSizeName] ?? 512
        const wanted = Math.round(Math.max(1, wallpaperGrid.cellHeight) * root._dpr)
        return Math.max(1, Math.min(wanted, tier))
    }

    function refreshGridThumbnails(): void {
        Wallpapers.generateThumbnail(root.gridThumbnailSizeName)
    }

    Component.onCompleted: {
        Wallpapers.load()
        if (root.wpIsVideo) Wallpapers.ensureVideoFirstFrame(root.displayWallpaperPath)
    }
    onDisplayWallpaperPathChanged: if (root.wpIsVideo) Wallpapers.ensureVideoFirstFrame(root.displayWallpaperPath)
    onGridThumbnailSizeNameChanged: root.refreshGridThumbnails()

    Connections {
        target: Wallpapers
        function onFolderChanged() {
            root.refreshGridThumbnails()
            if (root.rootWallpaperDir.length === 0)
                root.rootWallpaperDir = FileUtils.trimFileProtocol(Wallpapers.effectiveDirectory)
        }
    }

    function quickApplyTarget(): string {
        if (root.multiMonitorEnabled && root.targetMonitor.length > 0)
            return "main"

        return (Config.options?.waffles?.background?.useMainWallpaper ?? true) ? "main" : "waffle"
    }

    function applyQuickWallpaper(path: string): void {
        if (!path || path.length === 0)
            return

        if (root.colorsOnlyMode) {
            Wallpapers.applyColorsOnly(path, Appearance.m3colors.darkmode)
            return
        }

        const mon = root.multiMonitorEnabled ? root.targetMonitor : ""
        Wallpapers.applySelectionTarget(path, root.quickApplyTarget(), Appearance.m3colors.darkmode, mon)
    }

    function applyRandomQuickWallpaper(): void {
        const model = Wallpapers.folderModel
        const candidates = []
        const count = model?.count ?? 0

        for (let i = 0; i < count; ++i) {
            if (model.get(i, "fileIsDir"))
                continue

            const filePath = model.get(i, "filePath")
            if (filePath && filePath.length > 0)
                candidates.push(filePath)
        }

        if (candidates.length === 0)
            return

        root.applyQuickWallpaper(candidates[Math.floor(Math.random() * candidates.length)])
    }

    function openWallpaperBrowser(): void {
        const useMain = Config.options?.waffles?.background?.useMainWallpaper ?? true
        if (root.multiMonitorEnabled && root.targetMonitor) {
            Config.setNestedValue("wallpaperSelector.selectionTarget", "main")
            Config.setNestedValue("wallpaperSelector.targetMonitor", root.targetMonitor)
        } else {
            Config.setNestedValue("wallpaperSelector.selectionTarget", useMain ? "main" : "waffle")
        }

        ShellExec.ipc("wallpaperSelector", "toggle")
    }

    function navigateToParentFolder(): void {
        const dir = FileUtils.trimFileProtocol(Wallpapers.effectiveDirectory)
        if (!dir)
            return

        const clean = dir.replace(/\/+$/, "")
        const lastSlash = clean.lastIndexOf("/")
        if (lastSlash > 0)
            Wallpapers.setDirectory(clean.substring(0, lastSlash))
    }

    // The desktop this page is about: what it looks like now, and the two things people change first.
    WHero {
        title: SystemInfo.hostname
        facts: root.activeThemeName + " · Waffle"
        picture: root.wpIsVideo ? FileUtils.fileUrl(Wallpapers.videoFirstFrames[root.displayWallpaperPath] ?? "") : root.currentWpUrl
        glyph: "image"
        pressName: Translation.tr("Background")
        onPressed: root.openWallpaperBrowser()

        LSegmented {
            Layout.fillWidth: true
            Layout.topMargin: Lattice.space4
            Layout.maximumWidth: Lattice.s(320)
            options: [
                { value: "light", label: "Light mode" },
                { value: "dark", label: "Dark mode" }
            ]
            current: Lattice.dark ? "dark" : "light"
            onPicked: value => MaterialThemeLoader.setDarkMode(value === "dark")
        }
        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Lattice.space2
            spacing: Lattice.space2
            LButton {
                kind: "accent"
                text: Translation.tr("Change wallpaper")
                icon: "image"
                onClicked: root.openWallpaperBrowser()
            }
            LButton {
                text: Translation.tr("Display")
                icon: "desktop"
                onClicked: root.navigateRequested(19)
            }
        }
    }

    WSettingsSection { title: Translation.tr("Families") }
    WFamilyRow {}

    WSettingsSection { title: Translation.tr("Recommended settings") }
    WSettingsCard {
        WSettingsRow {
            label: Translation.tr("Background")
            icon: "image"
            description: root.backgroundShortcutSummary
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(3)
        }

        WSettingsRow {
            label: Translation.tr("Colors")
            icon: "dark-theme"
            description: root.activeThemeName + " · " + root.activeThemeDescription
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(24)
        }

        WSettingsRow {
            label: Translation.tr("Display")
            icon: "desktop"
            description: Translation.tr("Resolution, scale, refresh rate")
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(19)
        }
    }

    WSettingsSection {
        visible: !!Bluetooth.defaultAdapter
        title: Translation.tr("Bluetooth devices")
    }
    WSettingsCard {
        visible: !!Bluetooth.defaultAdapter
        WSettingsSwitch {
            label: Translation.tr("Bluetooth")
            icon: "bluetooth"
            checked: Bluetooth.defaultAdapter?.enabled ?? false
            onToggled: enabled => {
                if (Bluetooth.defaultAdapter)
                    Bluetooth.defaultAdapter.enabled = enabled
            }
        }
        WSettingsRow {
            label: Translation.tr("View all devices")
            icon: "add"
            clickable: true
            showChevron: true
            onClicked: AppLauncher.launch("bluetooth")
        }
    }

    WSettingsSection { title: Translation.tr("Network") }
    WSettingsCard {
        WSettingsRow {
            label: Network.networkName || (Network.ethernet ? Translation.tr("Ethernet") : Translation.tr("Not connected"))
            icon: Network.ethernet ? "ethernet" : "wifi-1"
            description: Network.ethernet ? Translation.tr("Ethernet") : Translation.tr("Wi-Fi")
            clickable: true
            showChevron: true
            onClicked: AppLauncher.launchNetworkSettings(Network.ethernet)
        }
    }

    RowLayout {
        Layout.fillWidth: true
        WSettingsSection { Layout.fillWidth: true; title: Translation.tr("Themes") }
        LButton {
            Layout.alignment: Qt.AlignBottom
            kind: "subtle"
            text: Translation.tr("See all")
            onClicked: root.navigateRequested(4)
        }
    }
    WThemeRow {}

    RowLayout {
        Layout.fillWidth: true
        spacing: Lattice.space2
        WSettingsSection { Layout.fillWidth: true; title: Translation.tr("Wallpapers") }
        LButton {
            visible: false // Ryoku: colours-only is chosen in Ryoku's wallpaper settings
            Layout.alignment: Qt.AlignBottom
            kind: "subtle"
            text: Translation.tr("Colors only")
            tip: root.colorsOnlyMode
                ? Translation.tr("Picking a thumbnail only recolours the theme. Click to also set the wallpaper.")
                : Translation.tr("Picking a thumbnail sets the wallpaper. Click to only take colours from it.")
            checkable: true
            checked: root.colorsOnlyMode
            onClicked: {
                const next = !root.colorsOnlyMode
                Config.setNestedValue("appearance.wallpaperTheming.colorsOnlyMode", next)
                if (!next)
                    Config.setNestedValue("appearance.wallpaperTheming.previewSourcePath", "")
            }
        }
        LButton {
            Layout.alignment: Qt.AlignBottom
            kind: "subtle"
            text: Translation.tr("Shuffle")
            icon: "arrow-sync"
            onClicked: root.applyRandomQuickWallpaper()
        }
    }

    Rectangle {
        id: gridCard
        readonly property int itemCount: Wallpapers.folderModel?.count ?? 0
        readonly property int cols: Math.max(1, Math.floor(((parent?.width ?? 0) - 12) / Lattice.s(112)))
        readonly property real cell: ((parent?.width ?? 0) - 12) / cols
        readonly property bool hugs: itemCount > 0 && itemCount < cols && !root.isInSubfolder
        Layout.fillWidth: !hugs
        Layout.preferredWidth: hugs ? Math.ceil(itemCount * cell + 12) : -1
        Layout.preferredHeight: {
            const navH = root.isInSubfolder ? 36 : 0
            if (itemCount === 0)
                return Math.max(160, navH + 80)

            return Math.min(380, Math.ceil(itemCount / cols) * cell * 0.625 + 12 + navH)
        }
        radius: Looks.settings.radiusLarge
        color: Looks.settings.card
        border.width: 1
        border.color: Looks.settings.cardStroke
        clip: true


        Item {
            id: folderNavHeader
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: root.isInSubfolder ? 36 : 0
            visible: root.isInSubfolder

            Row {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 8
                spacing: 4

                Rectangle {
                    width: 28; height: 28
                    radius: Looks.radius.medium
                    color: folderBackMa.containsMouse ? Looks.colors.bg1Hover : "transparent"
                    anchors.verticalCenter: parent.verticalCenter

                    Behavior on color {
                        animation: ColorAnimation { duration: Looks.transition.enabled ? 70 : 0 }
                    }

                    FluentIcon {
                        anchors.centerIn: parent
                        icon: "chevron-left"
                        implicitSize: 14
                        color: folderBackMa.containsMouse ? Looks.colors.accent : Looks.colors.subfg

                        Behavior on color {
                            animation: ColorAnimation { duration: Looks.transition.enabled ? 70 : 0 }
                        }
                    }

                    MouseArea {
                        id: folderBackMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.navigateToParentFolder()
                    }
                }

                WText {
                    text: root.currentFolderName
                    font.pixelSize: Looks.font.pixelSize.normal
                    font.weight: Looks.font.weight.strong
                    color: Looks.colors.fg
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                height: 1
                color: Looks.colors.bg1Border
            }
        }

        GridView {
            id: wallpaperGrid
            clip: true
            anchors.top: folderNavHeader.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            anchors.bottomMargin: 6
            anchors.topMargin: root.isInSubfolder ? 2 : 6
            model: Wallpapers.folderModelReady ? Wallpapers.folderModel : null
            Component.onCompleted: root.refreshGridThumbnails()

            cellWidth: gridCard.cell
            cellHeight: cellWidth * 0.625

            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            cacheBuffer: cellHeight * 2
            property int currentHoverIndex: -1

            ScrollBar.vertical: ScrollBar {
                policy: wallpaperGrid.interactive ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
            }

            delegate: Item {
                id: wpDelegateItem
                required property int index
                required property bool fileIsDir
                required property string filePath
                required property string fileName
                required property url fileUrl

                width: wallpaperGrid.cellWidth
                height: wallpaperGrid.cellHeight

                Rectangle {
                    id: wpThumb
                    anchors.fill: parent
                    anchors.margins: Looks.dp(4)
                    radius: Looks.settings.radiusSmall
                    color: Looks.colors.bg2Base
                    clip: true
                    border.width: 0
                    border.color: wpThumbSelected ? Looks.colors.accent : Looks.colors.bg2Border

                    Behavior on border.width {
                        animation: NumberAnimation { duration: Looks.transition.enabled ? 70 : 0 }
                    }
                    Behavior on border.color {
                        animation: ColorAnimation { duration: Looks.transition.enabled ? 70 : 0 }
                    }

                    readonly property bool wpThumbSelected: {
                        if (wpDelegateItem.fileIsDir) return false
                        if (root.colorsOnlyMode) {
                            return wpDelegateItem.filePath === root.previewWallpaperPath
                        }
                        return wpDelegateItem.filePath === root.displayWallpaperPath
                    }

                    ThumbnailImage {
                        id: stillPicture
                        visible: !WallpaperListener.isVideoPath(wpDelegateItem.filePath) && !WallpaperListener.isGifPath(wpDelegateItem.filePath) && !wpDelegateItem.fileIsDir
                        anchors.fill: parent
                        anchors.margins: parent.border.width
                        fillMode: Image.PreserveAspectCrop
                        sourcePath: visible ? wpDelegateItem.filePath : ""
                        cache: true
                        thumbnailSizeName: root.gridThumbnailSizeName
                        smooth: true
                        mipmap: true
                        sourceSize.width: root.gridThumbnailDecodeWidth
                        sourceSize.height: root.gridThumbnailDecodeHeight
                    }
                    GlyphField {
                        anchors.fill: stillPicture
                        source: stillPicture
                        tracker: wpDelegateItem
                        active: stillPicture.visible
                        tint: Lattice.accent
                    }

                    AnimatedImage {
                        visible: WallpaperListener.isGifPath(wpDelegateItem.filePath)
                        anchors.fill: parent
                        anchors.margins: parent.border.width
                        fillMode: Image.PreserveAspectCrop
                        source: visible ? FileUtils.fileUrl(wpDelegateItem.filePath) : ""
                        asynchronous: true
                        cache: true
                        playing: false
                    }

                    Image {
                        visible: WallpaperListener.isVideoPath(wpDelegateItem.filePath)
                        anchors.fill: parent
                        anchors.margins: parent.border.width
                        fillMode: Image.PreserveAspectCrop
                        source: {
                            const ff = Wallpapers.videoFirstFrames[wpDelegateItem.filePath]
                            return ff ? FileUtils.fileUrl(ff) : ""
                        }
                        asynchronous: true
                        cache: true
                        Component.onCompleted: Wallpapers.ensureVideoFirstFrame(wpDelegateItem.filePath)
                    }

                    Rectangle {
                        visible: wpDelegateItem.fileIsDir
                        anchors.fill: parent
                        color: Looks.colors.bg2Base
                        radius: parent.radius

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 3

                            FluentIcon {
                                Layout.alignment: Qt.AlignHCenter
                                icon: "folder"
                                implicitSize: 28
                                color: Looks.colors.accent
                            }

                            WText {
                                Layout.alignment: Qt.AlignHCenter
                                Layout.maximumWidth: wpThumb.width - 12
                                text: wpDelegateItem.fileName
                                font.pixelSize: Looks.font.pixelSize.small
                                color: Looks.colors.subfg
                                elide: Text.ElideMiddle
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    Rectangle {
                        visible: wpThumb.wpThumbSelected
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 5
                        width: 20; height: 20
                        radius: 10
                        color: Looks.colors.accent

                        FluentIcon {
                            anchors.centerIn: parent
                            icon: "checkmark"
                            implicitSize: 12
                            color: Looks.colors.accentFg
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: wallpaperGrid.currentHoverIndex = wpDelegateItem.index
                        onExited: if (wallpaperGrid.currentHoverIndex === wpDelegateItem.index) wallpaperGrid.currentHoverIndex = -1
                        onClicked: {
                            if (wpDelegateItem.fileIsDir) {
                                Wallpapers.setDirectory(wpDelegateItem.filePath)
                            } else if (root.colorsOnlyMode) {
                                Wallpapers.applyColorsOnly(wpDelegateItem.filePath, Appearance.m3colors.darkmode)
                            } else {
                                root.applyQuickWallpaper(wpDelegateItem.filePath)
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            anchors.centerIn: parent
            visible: (Wallpapers.folderModel?.count ?? 0) === 0
            spacing: 6

            FluentIcon {
                Layout.alignment: Qt.AlignHCenter
                icon: "image"
                implicitSize: 32
                color: Looks.colors.accent
                opacity: 0.4
            }

            WText {
                Layout.alignment: Qt.AlignHCenter
                text: Translation.tr("No images found")
                font.pixelSize: Looks.font.pixelSize.normal
                color: Looks.colors.subfg
                opacity: 0.7
            }
        }
    }


    WSettingsSection {
        title: Translation.tr("Related settings")
        icon: "open"
    }

    WSettingsCard {
        WSettingsRow {
            label: Translation.tr("Taskbar")
            icon: "panel-left-expand"
            description: Translation.tr("Layout, tray, clock, and peek options")
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(2)
        }

        WSettingsRow {
            label: Translation.tr("Desktop widgets")
            icon: "widgets"
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(22)
        }

        WSettingsRow {
            label: Translation.tr("Today")
            icon: "schedule"
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(23)
        }
        WSettingsRow {
            label: Translation.tr("Waffle Style")
            icon: "wand"
            description: root.waffleStyleSummary
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(8)
        }
    }

    WSettingsSection {
        title: Translation.tr("Capture locations")
        icon: "folder"
    }

    WSettingsCard {
        WSettingsRow {
            label: Translation.tr("Recordings folder")
            icon: "record"
            description: Directories.shortHomePath(root.effectiveRecordingPath)
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(6)
        }

        WSettingsRow {
            visible: Config.options?.regionSelector?.saveToDisk ?? true
            label: Translation.tr("Screenshots folder")
            icon: "image"
            description: Directories.shortHomePath(root.effectiveScreenshotPath)
            clickable: true
            showChevron: true
            onClicked: root.navigateRequested(6)
        }
    }
}
