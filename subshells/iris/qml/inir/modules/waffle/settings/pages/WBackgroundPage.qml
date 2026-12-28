pragma ComponentBehavior: Bound
import inir
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.functions as CF
import inir.modules.common.glyph
import inir.modules.waffle.looks
import inir.modules.waffle.settings


WSettingsPage {
    id: root
    settingsPageIndex: 3
    pageTitle: Translation.tr("Background")
    pageIcon: "image"
    pageDescription: Translation.tr("Wallpaper effects and backdrop settings for Waffle")
    
    // Shorthand for waffle background config
    readonly property var wBg: Config.options?.waffles?.background ?? {}
    readonly property var wEffects: wBg.effects ?? {}
    readonly property var wClock: wBg.widgets?.clock ?? {}
    readonly property var wBackdrop: wBg.backdrop ?? {}
    readonly property bool waffleUseMainWallpaper: wBg.useMainWallpaper ?? true
    readonly property bool wallpaperTransitionEnabled: Config.options?.background?.transition?.enable ?? true
    readonly property string wallpaperTransitionRawType: Config.options?.background?.transition?.type ?? "crossfade"
    readonly property bool wallpaperTransitionIsShader: AwwwBackend.isInternalShaderTransitionType(root.wallpaperTransitionRawType)
    readonly property string wallpaperTransitionUiType: root.wallpaperTransitionIsShader
        ? root.wallpaperTransitionRawType
        : AwwwBackend.normalizedAwwwTransitionType(
            root.wallpaperTransitionRawType,
            Config.options?.background?.transition?.direction ?? "right")
    readonly property bool wallpaperTransitionShowsDirection: root.wallpaperTransitionEnabled
        && !root.wallpaperTransitionIsShader
        && ["wipe", "wave"].includes(root.wallpaperTransitionUiType)
    readonly property bool wallpaperTransitionShowsDuration: root.wallpaperTransitionEnabled
        && (root.wallpaperTransitionIsShader
            || (root.wallpaperTransitionUiType !== "simple" && root.wallpaperTransitionUiType !== "none"))

    property bool backgroundBrowserPrimed: false
    property bool heavySectionsReady: false
    property string pendingBackgroundBrowserPath: ""
    property bool settingsHandlersReady: false
    property bool deferredDetailCardsReady: false

    function setNestedValueWhenReady(nestedKey, value): void {
        if (!settingsHandlersReady)
            return

        Config.setNestedValue(nestedKey, value)
    }
    

    function ensureHeavySectionsReady(effectivePath: string): void {
        if (heavySectionsReady)
            return

        heavySectionsReady = true
        pendingBackgroundBrowserPath = effectivePath
        backgroundBrowserInitTimer.restart()
    }

    function primeBackgroundBrowser(effectivePath: string): void {
        if (backgroundBrowserPrimed)
            return

        backgroundBrowserPrimed = true

        if (effectivePath && effectivePath.length > 0) {
            const clean = CF.FileUtils.trimFileProtocol(String(effectivePath))
            const dir = CF.FileUtils.parentDirectory(clean)
            if (dir && dir.length > 0 && dir !== Wallpapers.effectiveDirectory) {
                Wallpapers.setDirectory(dir)
                return
            }
        }

        Wallpapers.generateThumbnail("large")
    }

    Timer {
        id: backgroundBrowserInitTimer
        interval: 50
        repeat: false
        onTriggered: root.primeBackgroundBrowser(root.pendingBackgroundBrowserPath)
    }

    Connections {
        target: Wallpapers
        function onFolderChanged() {
            if (root.backgroundBrowserPrimed && root.heavySectionsReady)
                Wallpapers.generateThumbnail("large")
        }
    }

    Component.onCompleted: Qt.callLater(() => {
        root.settingsHandlersReady = true
        root.deferredDetailCardsReady = true
    })

    WSettingsCard {
        title: Translation.tr("Wallpaper")
        icon: "image"
        
        WSettingsSwitch {
            setting: "waffles.background.useMainWallpaper" // Ryoku: see WSettingsRow
            label: Translation.tr("Use Material wallpaper")
            icon: "link"
            description: Translation.tr("Adopt the same wallpaper used by Material ii")
            checked: root.waffleUseMainWallpaper
            onToggled: checked => root.setNestedValueWhenReady("waffles.background.useMainWallpaper", checked)
        }

        WSettingsSwitch {
            setting: "background.multiMonitor.enable" // Ryoku: see WSettingsRow
            label: Translation.tr("Per-monitor wallpapers")
            icon: "settings-cog-multiple"
            description: Translation.tr("Set different wallpapers for each monitor")
            checked: Config.options?.background?.multiMonitor?.enable ?? false
            onToggled: checked => {
                if (!root.settingsHandlersReady)
                    return
                Config.setNestedValue("background.multiMonitor.enable", checked)
                if (!checked) {
                    const globalPath = Config.options?.background?.wallpaperPath ?? ""
                    if (globalPath) {
                        Wallpapers.apply(globalPath, Appearance.m3colors.darkmode)
                    }
                }
            }
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.colorsOnlyMode" // Ryoku: see WSettingsRow
            label: Translation.tr("Colors only mode")
            icon: "eyedropper"
            description: Translation.tr("Use a wallpaper as a palette source without replacing the background")
            checked: Config.options?.appearance?.wallpaperTheming?.colorsOnlyMode ?? false
            onToggled: checked => {
                if (checked === (Config.options?.appearance?.wallpaperTheming?.colorsOnlyMode ?? false)) return
                Config.setNestedValue("appearance.wallpaperTheming.colorsOnlyMode", checked)
                if (!checked)
                    Config.setNestedValue("appearance.wallpaperTheming.previewSourcePath", "")
            }
        }

        WSettingsSwitch {
            label: Translation.tr("Hide main wallpaper in fullscreen")
            icon: "eye-off"
            description: Translation.tr("Hide the main wallpaper while a fullscreen window is active. The Task View backdrop stays available.")
            checked: root.wBg.hideWhenFullscreen ?? true
            onToggled: checked => root.setNestedValueWhenReady("waffles.background.hideWhenFullscreen", checked)
        }

        WSettingsDropdown {
            setting: "background.fillMode" // Ryoku: see WSettingsRow
            label: Translation.tr("Scaling")
            icon: "border-outside"
            description: Translation.tr("Fill crops, Fit shows bars, Span lays one picture across every screen.")
            currentValue: Config.options?.background?.fillMode ?? "fill"
            options: [
                { value: "fill", displayName: Translation.tr("Fill") },
                { value: "fit", displayName: Translation.tr("Fit") },
                { value: "stretch", displayName: Translation.tr("Stretch") },
                { value: "tile", displayName: Translation.tr("Tile") },
                { value: "center", displayName: Translation.tr("Center") },
                { value: "span", displayName: Translation.tr("Span") }
            ]
            onSelected: value => root.setNestedValueWhenReady("background.fillMode", value)
        }

        WSettingsDropdown {
            label: Translation.tr("Wallpaper selector")
            icon: "image"
            description: Translation.tr("Choose how the wallpaper library opens")
            currentValue: Config.options?.wallpaperSelector?.style ?? "grid"
            options: [
                { value: "grid", displayName: Translation.tr("Grid") },
                { value: "coverflow", displayName: Translation.tr("Coverflow") },
                { value: "launcher", displayName: Translation.tr("Launcher") }
            ]
            onSelected: value => Config.setNestedValue("wallpaperSelector.style", value)
        }


        // ─── Wallpaper folder browser ───
        ColumnLayout {
            id: wpBrowser
            Layout.fillWidth: true
            Layout.topMargin: 4
            spacing: 3

            readonly property string _effectivePath: Wallpapers.currentWallpaperPathForTarget("waffle", "")

            Component.onCompleted: {
                root.pendingBackgroundBrowserPath = _effectivePath
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                FluentIcon {
                    icon: "folder"
                    implicitSize: 11
                    color: Looks.colors.subfg
                    opacity: 0.6
                }
                WText {
                    Layout.fillWidth: true
                    text: {
                        if (!root.heavySectionsReady) return Translation.tr("Wallpapers")
                        const dir = Wallpapers.effectiveDirectory
                        if (!dir) return Translation.tr("Wallpapers")
                        const parts = dir.split("/")
                        return parts[parts.length - 1] || parts[parts.length - 2] || Translation.tr("Wallpapers")
                    }
                    font.pixelSize: Looks.font.pixelSize.tiny
                    color: Looks.colors.subfg
                    opacity: 0.6
                    elide: Text.ElideMiddle
                }
                WText {
                    visible: root.heavySectionsReady
                    text: root.heavySectionsReady ? (Wallpapers.folderModel.count + " " + Translation.tr("items")) : ""
                    font.pixelSize: Looks.font.pixelSize.tiny
                    color: Looks.colors.subfg
                    opacity: 0.5
                }
            }

            // the strip loads on demand: a line on this plate, not a card of its own inside it
            RowLayout {
                visible: !root.heavySectionsReady
                Layout.fillWidth: true
                Layout.topMargin: Looks.dp(4)
                spacing: Looks.dp(12)
                WText {
                    Layout.fillWidth: true
                    text: Translation.tr("Wallpaper previews")
                    font.pixelSize: Looks.settings.body
                    elide: Text.ElideRight
                }
                WButton {
                    text: Translation.tr("Load")
                    icon.name: "image"
                    colBackground: Looks.colors.interactiveSurface
                    colBackgroundHover: Looks.colors.interactiveSurfaceHover
                    colBackgroundActive: Looks.colors.interactiveSurfaceActive
                    onClicked: root.ensureHeavySectionsReady(wpBrowser._effectivePath)
                }
            }

            ListView {
                id: mainWpStrip
                visible: root.heavySectionsReady
                Layout.fillWidth: true
                Layout.preferredHeight: 74
                orientation: ListView.Horizontal
                spacing: 4
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.heavySectionsReady && Wallpapers.folderModelReady ? Wallpapers.folderModel : null

                delegate: Rectangle {
                    id: mainWpThumb
                    required property int index
                    required property string filePath
                    required property string fileName
                    required property bool fileIsDir
                    required property url fileUrl

                    readonly property string _currentWp: Wallpapers.currentWallpaperPathForTarget("waffle", "")
                    readonly property bool isCurrent: filePath === _currentWp
                    readonly property string thumbSource: {
                        if (fileIsDir) return ""
                        const thumb = Wallpapers.getExpectedThumbnailPath(filePath, "large")
                        if (thumb) return FileUtils.fileUrl(thumb)
                        return FileUtils.fileUrl(filePath)
                    }

                    width: fileIsDir ? 58 : 74
                    height: mainWpStrip.height
                    radius: Looks.radius.medium
                    color: fileIsDir ? Looks.colors.bg1 : "transparent"
                    border.width: isCurrent ? 2 : 0
                    border.color: isCurrent ? Looks.colors.accent : "transparent"
                    clip: true

                    scale: mainThumbMa.containsMouse ? 0.95 : 1.0
                    Behavior on scale { animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard } }

                    FluentIcon {
                        visible: mainWpThumb.fileIsDir
                        anchors.centerIn: parent
                        icon: "folder"
                        implicitSize: 20
                        color: Looks.colors.subfg
                    }
                    WText {
                        visible: mainWpThumb.fileIsDir
                        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 3 }
                        text: mainWpThumb.fileName
                        font.pixelSize: Looks.font.pixelSize.tiny
                        color: Looks.colors.subfg
                        width: parent.width - 4
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Image {
                        id: mainThumbImg
                        visible: !mainWpThumb.fileIsDir && !WallpaperListener.isVideoPath(mainWpThumb.filePath)
                        anchors.fill: parent
                        anchors.margins: mainWpThumb.border.width
                        fillMode: Image.PreserveAspectCrop
                        source: visible ? mainWpThumb.thumbSource : ""
                        sourceSize.width: 140
                        sourceSize.height: 140
                        cache: true
                        asynchronous: true
                        onStatusChanged: {
                            if (status === Image.Error && mainWpThumb.filePath)
                                source = FileUtils.fileUrl(mainWpThumb.filePath)
                        }
                        Connections {
                            target: Wallpapers
                            function onThumbnailGenerated(directory) {
                                if (mainThumbImg.status !== Image.Ready && mainWpThumb.filePath) {
                                    mainThumbImg.source = ""
                                    mainThumbImg.source = mainWpThumb.thumbSource
                                }
                            }
                        }
                    }
                    GlyphField {
                        anchors.fill: mainThumbImg
                        source: mainThumbImg
                        tracker: mainWpThumb
                        active: mainThumbImg.visible
                        tint: Lattice.accent
                    }
                    Image {
                        visible: !mainWpThumb.fileIsDir && WallpaperListener.isVideoPath(mainWpThumb.filePath)
                        anchors.fill: parent
                        anchors.margins: mainWpThumb.border.width
                        fillMode: Image.PreserveAspectCrop
                        source: {
                            if (!visible) return ""
                            const ff = Wallpapers.videoFirstFrames[mainWpThumb.filePath]
                            return ff ? FileUtils.fileUrl(ff) : ""
                        }
                        cache: true
                        asynchronous: true
                        Component.onCompleted: {
                            if (root.heavySectionsReady)
                                Wallpapers.ensureVideoFirstFrame(mainWpThumb.filePath)
                        }
                    }

                    Rectangle {
                        visible: mainWpThumb.isCurrent && !mainWpThumb.fileIsDir
                        anchors { top: parent.top; right: parent.right; margins: 2 }
                        width: 11; height: 11; radius: 6
                        color: Looks.colors.accent
                        FluentIcon {
                            anchors.centerIn: parent
                            icon: "checkmark"
                            implicitSize: 6
                            color: Looks.colors.accentFg
                        }
                    }

                    MouseArea {
                        id: mainThumbMa
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: {
                            if (mainWpThumb.fileIsDir) {
                                Wallpapers.setDirectory(mainWpThumb.filePath)
                                return
                            }
                            Wallpapers.select(mainWpThumb.filePath, Appearance.m3colors.darkmode, "", "waffle")
                        }
                    }

                    WToolTip {
                        visible: mainThumbMa.containsMouse
                        text: mainWpThumb.fileName
                    }
                }
            }
        }
    }

    Loader {
        active: Config.options?.background?.multiMonitor?.enable ?? false
        asynchronous: true
        Layout.fillWidth: true
        sourceComponent: multiMonCardComponent
    }

    Component {
        id: multiMonCardComponent

        WSettingsCard {
            setting: "background.multiMonitor.enable" // Ryoku: see WSettingsCard
            id: multiMonCard
            width: parent?.width ?? 0
            title: Translation.tr("Monitor Wallpapers")
            icon: "settings-cog-multiple"

            property string selectedMonitor: {
                const primary = GlobalStates.primaryScreen
                const primaryName = primary ? (WallpaperListener.getMonitorName(primary) ?? "") : ""
                if (primaryName) return primaryName
                const focused = WallpaperListener.getFocusedMonitor()
                if (focused) return focused
                const screens = Quickshell.screens
                if (!screens || screens.length === 0) return ""
                return WallpaperListener.getMonitorName(screens[0]) ?? ""
            }
            property bool showBackdropView: false
            readonly property var selMonData: WallpaperListener.effectivePerMonitor[selectedMonitor] ?? ({})
            readonly property string selMonPath: Wallpapers.currentWallpaperPathForTarget("waffle", selectedMonitor)
            readonly property string backdropPath: selMonData.backdropPath ?? ""
            Layout.bottomMargin: 4
            implicitHeight: 140

            Rectangle {
                anchors.fill: parent
                radius: Looks.radius.small
                color: Looks.colors.bg1
                border.width: 1
                border.color: Looks.colors.bg2Border

                Row {
                    anchors.centerIn: parent
                    spacing: 4
                    height: parent.height - 12

                    Repeater {
                        model: root.heavySectionsReady ? Quickshell.screens : []

                        Rectangle {
                            id: wMonitorCard
                            required property var modelData
                            required property int index

                            readonly property string monName: WallpaperListener.getMonitorName(modelData) ?? ""
                            readonly property var wpData: WallpaperListener.effectivePerMonitor[monName] ?? { path: "" }
                            readonly property string wpPath: Wallpapers.currentWallpaperPathForTarget("waffle", monName)
                            readonly property bool isSelected: monName === multiMonCard.selectedMonitor
                            readonly property real aspectRatio: modelData.width / Math.max(1, modelData.height)

                            onWpPathChanged: if (WallpaperListener.isVideoPath(wpPath)) Wallpapers.ensureVideoFirstFrame(wpPath)

                            width: (parent.height) * aspectRatio
                            height: parent.height
                            radius: Looks.radius.small
                            color: "transparent"
                            border.width: isSelected ? 2 : 1
                            border.color: isSelected ? Looks.colors.accent : Looks.colors.bg2Border
                            clip: true

                            scale: isSelected ? 1.0 : (wMonCardMa.containsMouse ? 0.97 : 0.93)
                            opacity: isSelected ? 1.0 : (wMonCardMa.containsMouse ? 0.95 : 0.8)
                            Behavior on scale {
                                animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                            }
                            Behavior on opacity {
                                animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                            }
                            Behavior on border.color {
                                animation: ColorAnimation { duration: Looks.transition.enabled ? 70 : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
                            }

                            MouseArea {
                                id: wMonCardMa
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: true
                                onClicked: multiMonCard.selectedMonitor = wMonitorCard.monName
                            }

                            Image {
                                visible: !WallpaperListener.isVideoPath(wMonitorCard.wpPath) && !WallpaperListener.isGifPath(wMonitorCard.wpPath)
                                anchors.fill: parent
                                anchors.margins: wMonitorCard.border.width
                                fillMode: Image.PreserveAspectCrop
                                source: (!WallpaperListener.isVideoPath(wMonitorCard.wpPath) && !WallpaperListener.isGifPath(wMonitorCard.wpPath)) ? (wMonitorCard.wpPath || "") : ""
                                sourceSize.width: 200
                                sourceSize.height: 200
                                cache: true
                                asynchronous: true
                                layer.enabled: true
                                layer.effect: OpacityMask {
                                    maskSource: Rectangle {
                                        width: wMonitorCard.width - wMonitorCard.border.width * 2
                                        height: wMonitorCard.height - wMonitorCard.border.width * 2
                                        radius: Math.max(0, Looks.radius.small - wMonitorCard.border.width)
                                    }
                                }
                            }
                            AnimatedImage {
                                visible: WallpaperListener.isGifPath(wMonitorCard.wpPath)
                                anchors.fill: parent
                                anchors.margins: wMonitorCard.border.width
                                fillMode: Image.PreserveAspectCrop
                                source: {
                                    if (!WallpaperListener.isGifPath(wMonitorCard.wpPath)) return ""
                                    const p = wMonitorCard.wpPath
                                    return FileUtils.fileUrl(p)
                                }
                                asynchronous: true
                                cache: true
                                playing: false
                            }
                            Image {
                                visible: WallpaperListener.isVideoPath(wMonitorCard.wpPath)
                                anchors.fill: parent
                                anchors.margins: wMonitorCard.border.width
                                fillMode: Image.PreserveAspectCrop
                                source: {
                                    const ff = Wallpapers.videoFirstFrames[wMonitorCard.wpPath]
                                    return ff ? FileUtils.fileUrl(ff) : ""
                                }
                                cache: true
                                asynchronous: true
                                Component.onCompleted: {
                                    if (root.heavySectionsReady)
                                        Wallpapers.ensureVideoFirstFrame(wMonitorCard.wpPath)
                                }
                            }

                            // Media type badge (video/gif)
                            Rectangle {
                                visible: WallpaperListener.isAnimatedPath(wMonitorCard.wpPath)
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.margins: 4
                                width: wMediaBadgeRow.implicitWidth + 8
                                height: wMediaBadgeRow.implicitHeight + 4
                                radius: height / 2
                                color: Qt.rgba(0, 0, 0, 0.65)
                                Row {
                                    id: wMediaBadgeRow
                                    anchors.centerIn: parent
                                    spacing: 3
                                    FluentIcon {
                                        icon: WallpaperListener.isVideoPath(wMonitorCard.wpPath) ? "video" : "gif"
                                        implicitSize: Looks.font.pixelSize.small - 2
                                        color: "white"
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    WText {
                                        text: WallpaperListener.mediaTypeLabel(wMonitorCard.wpPath)
                                        font.pixelSize: Looks.font.pixelSize.small
                                        color: "white"
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                            }

                            // Bottom label gradient overlay
                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.right: parent.right
                                height: Math.max(wMonLabelCol.implicitHeight + 12, parent.height * 0.45)
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 0.55; color: Qt.rgba(0, 0, 0, 0.35) }
                                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.8) }
                                }
                                ColumnLayout {
                                    id: wMonLabelCol
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottomMargin: 4
                                    spacing: 0
                                    WText {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: wMonitorCard.monName || ("Monitor " + (wMonitorCard.index + 1))
                                        font.pixelSize: Looks.font.pixelSize.small
                                        font.weight: Font.Medium
                                        color: "white"
                                    }
                                    WText {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: wMonitorCard.modelData.width + "×" + wMonitorCard.modelData.height
                                        font.pixelSize: Looks.font.pixelSize.small
                                        color: Qt.rgba(1, 1, 1, 0.6)
                                    }
                                }
                            }

                            // Selected check badge
                            Rectangle {
                                visible: wMonitorCard.isSelected
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 4
                                width: 16; height: 16
                                radius: 8
                                color: Looks.colors.accent
                                FluentIcon {
                                    anchors.centerIn: parent
                                    icon: "checkmark"
                                    implicitSize: 10
                                    color: Looks.colors.accentFg
                                }
                            }

                            // Custom wallpaper indicator dot
                            Rectangle {
                                visible: (wMonitorCard.wpData.hasCustomWallpaper ?? false) && !wMonitorCard.isSelected
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 6
                                width: 7; height: 7
                                radius: 4
                                color: Looks.colors.accent
                                opacity: 0.8
                            }
                        }
                    }
                }
        }

        // Unified preview + controls card
        Rectangle {
            id: wMonPreviewCard
            Layout.fillWidth: true
            Layout.leftMargin: 0
            Layout.rightMargin: 0
            Layout.bottomMargin: 4
            implicitHeight: wMonPreviewCol.implicitHeight
            radius: Looks.radius.large
            color: Looks.colors.bg2Base
            border.width: 1
            border.color: Looks.colors.bg2Border
            clip: true

            readonly property string displayPath: multiMonCard.showBackdropView ? multiMonCard.backdropPath : multiMonCard.selMonPath
            readonly property string wpUrl: {
                const path = displayPath
                if (!path) return ""
                return FileUtils.fileUrl(path)
            }
            readonly property bool isVideo: WallpaperListener.isVideoPath(displayPath)
            readonly property bool isGif: WallpaperListener.isGifPath(displayPath)

            Connections {
                target: multiMonCard
                function onSelMonPathChanged() {
                    if (root.heavySectionsReady && wMonPreviewCard.isVideo) Wallpapers.ensureVideoFirstFrame(wMonPreviewCard.displayPath)
                }
                function onBackdropPathChanged() {
                    if (root.heavySectionsReady && WallpaperListener.isVideoPath(multiMonCard.backdropPath)) Wallpapers.ensureVideoFirstFrame(multiMonCard.backdropPath)
                }
            }

            ColumnLayout {
                id: wMonPreviewCol
                anchors { left: parent.left; right: parent.right }
                spacing: 0

                    // Hero preview area — frozen first frame for videos/GIFs to save resources
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 140
                        clip: true

                        Image {
                            id: wMonPreviewImage
                            visible: root.heavySectionsReady && !wMonPreviewCard.isGif && !wMonPreviewCard.isVideo
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            source: visible ? wMonPreviewCard.wpUrl : ""
                            asynchronous: true
                            cache: false
                        }

                        AnimatedImage {
                            id: wMonPreviewGif
                            visible: root.heavySectionsReady && wMonPreviewCard.isGif
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            source: visible ? wMonPreviewCard.wpUrl : ""
                            asynchronous: true
                            cache: false
                            playing: false
                        }

                        Image {
                            id: wMonPreviewVideo
                            visible: root.heavySectionsReady && wMonPreviewCard.isVideo
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            source: {
                                if (!root.heavySectionsReady) return ""
                                const ff = Wallpapers.videoFirstFrames[wMonPreviewCard.displayPath]
                                return ff ? FileUtils.fileUrl(ff) : ""
                            }
                            asynchronous: true
                            cache: false
                            Component.onCompleted: {
                                if (root.heavySectionsReady)
                                    Wallpapers.ensureVideoFirstFrame(wMonPreviewCard.displayPath)
                            }
                        }

                        // Bottom gradient overlay with monitor info
                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: parent.height * 0.55
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "transparent" }
                                GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, 0.4) }
                                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.8) }
                            }

                            RowLayout {
                                anchors {
                                    bottom: parent.bottom; left: parent.left; right: parent.right
                                    margins: 10; bottomMargin: 8
                                }
                                spacing: 6

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    WText {
                                        text: multiMonCard.selectedMonitor || Translation.tr("No monitor selected")
                                        font.pixelSize: Looks.font.pixelSize.large
                                        font.weight: Font.DemiBold
                                        color: Looks.colors.fg
                                    }
                                    WText {
                                        text: {
                                            if (multiMonCard.showBackdropView) return Translation.tr("Backdrop")
                                            const custom = multiMonCard.selMonData.hasCustomWallpaper ?? false
                                            const animated = multiMonCard.selMonData.isAnimated ?? false
                                            let label = custom ? Translation.tr("Custom wallpaper") : Translation.tr("Global wallpaper")
                                            if (animated) label += " · " + WallpaperListener.mediaTypeLabel(multiMonCard.selMonPath)
                                            return label
                                        }
                                        font.pixelSize: Looks.font.pixelSize.small - 1
                                        color: Qt.rgba(1, 1, 1, 0.7)
                                    }
                                }

                                // Media type badge
                                Rectangle {
                                    visible: wMonPreviewCard.isVideo || wMonPreviewCard.isGif
                                    width: wPreviewBadgeRow.implicitWidth + 8
                                    height: 18
                                    radius: 9
                                    color: Qt.rgba(1, 1, 1, 0.15)
                                    Row {
                                        id: wPreviewBadgeRow
                                        anchors.centerIn: parent
                                        spacing: 3
                                        FluentIcon {
                                            icon: WallpaperListener.isVideoPath(wMonPreviewCard.displayPath) ? "video" : "gif"
                                            implicitSize: 8
                                            color: Looks.colors.fg
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                        WText {
                                            text: WallpaperListener.mediaTypeLabel(wMonPreviewCard.displayPath)
                                            font.pixelSize: Looks.font.pixelSize.small - 2
                                            color: Looks.colors.fg
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Separator
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: Looks.colors.bg2Border
                        opacity: 0.5
                    }

                    // Controls section
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.margins: 12
                        Layout.topMargin: 10
                        Layout.bottomMargin: 12
                        spacing: 8

                        // Wallpaper path
                        WText {
                            Layout.fillWidth: true
                            elide: Text.ElideMiddle
                            font.pixelSize: Looks.font.pixelSize.small
                            color: Looks.colors.subfg
                            opacity: 0.7
                            text: {
                                const path = multiMonCard.showBackdropView ? multiMonCard.backdropPath : multiMonCard.selMonPath
                                return path ? String(path).replace(/^file:\/\//, "") : Translation.tr("No wallpaper set")
                            }
                        }

                        // Primary actions: Change + Random (wallpaper mode)
                        RowLayout {
                            visible: !multiMonCard.showBackdropView
                            Layout.fillWidth: true
                            spacing: 6
                            WButton {
                                Layout.fillWidth: true
                                text: Translation.tr("Change")
                                icon.name: "image"
                                colBackground: Looks.colors.accent
                                colBackgroundHover: Looks.colors.accentHover
                                colBackgroundActive: Looks.colors.accentActive
                                colForeground: Looks.colors.accentFg
                                onClicked: {
                                    const mon = multiMonCard.selectedMonitor
                                    if (mon) {
                                        Config.setNestedValue("wallpaperSelector.selectionTarget", "main")
                                        Config.setNestedValue("wallpaperSelector.targetMonitor", mon)
                                        ShellExec.ipc("wallpaperSelector", "toggle")
                                    }
                                }
                            }
                            WButton {
                                Layout.fillWidth: true
                                text: Translation.tr("Random")
                                icon.name: "arrow-sync"
                                colBackground: Looks.colors.bg2
                                colBackgroundHover: Looks.colors.bg2Hover
                                colBackgroundActive: Looks.colors.bg2Active
                                colForeground: Looks.colors.fg
                                onClicked: {
                                    const mon = multiMonCard.selectedMonitor
                                    if (mon) {
                                        Wallpapers.randomFromCurrentFolder(Appearance.m3colors.darkmode, mon)
                                    }
                                }
                            }
                        }

                        // Primary actions: Change backdrop + Back (backdrop mode)
                        RowLayout {
                            visible: multiMonCard.showBackdropView
                            Layout.fillWidth: true
                            spacing: 6
                            WButton {
                                Layout.fillWidth: true
                                text: Translation.tr("Change backdrop")
                                icon.name: "image"
                                colBackground: Looks.colors.accent
                                colBackgroundHover: Looks.colors.accentHover
                                colBackgroundActive: Looks.colors.accentActive
                                colForeground: Looks.colors.accentFg
                                onClicked: {
                                    Config.setNestedValue("wallpaperSelector.selectionTarget", "waffle-backdrop")
                                    ShellExec.ipc("wallpaperSelector", "toggle")
                                }
                            }
                            WButton {
                                Layout.fillWidth: true
                                text: Translation.tr("Back to wallpaper")
                                icon.name: "arrow-left"
                                colBackground: Looks.colors.bg2
                                colBackgroundHover: Looks.colors.bg2Hover
                                colBackgroundActive: Looks.colors.bg2Active
                                colForeground: Looks.colors.fg
                                onClicked: multiMonCard.showBackdropView = false
                            }
                        }

                        // Secondary actions: Reset + Apply all (wallpaper mode only)
                        RowLayout {
                            visible: !multiMonCard.showBackdropView
                            Layout.fillWidth: true
                            spacing: 6
                            WButton {
                                Layout.fillWidth: true
                                text: Translation.tr("Reset to global")
                                icon.name: "arrow-reset"
                                colBackground: Looks.colors.bg2
                                colBackgroundHover: Looks.colors.bg2Hover
                                colBackgroundActive: Looks.colors.bg2Active
                                colForeground: Looks.colors.fg
                                onClicked: {
                                    const mon = multiMonCard.selectedMonitor
                                    if (!mon) return
                                    const globalPath = Wallpapers.currentWallpaperPathForTarget("waffle", "")
                                    if (globalPath) {
                                        Wallpapers.select(globalPath, Appearance.m3colors.darkmode, mon, "main")
                                    }
                                }
                            }
                            WButton {
                                Layout.fillWidth: true
                                text: Translation.tr("Apply to all")
                                icon.name: "select-all-on"
                                colBackground: Looks.colors.bg2
                                colBackgroundHover: Looks.colors.bg2Hover
                                colBackgroundActive: Looks.colors.bg2Active
                                colForeground: Looks.colors.fg
                                onClicked: {
                                    const globalPath = Wallpapers.currentWallpaperPathForTarget("waffle", multiMonCard.selectedMonitor)
                                    if (globalPath) {
                                        Wallpapers.apply(globalPath, Appearance.m3colors.darkmode)
                                    }
                                }
                            }
                        }

                        // View backdrop shortcut (wallpaper mode only)
                        WButton {
                            visible: !multiMonCard.showBackdropView && (root.wBackdrop.enable ?? true)
                            Layout.fillWidth: true
                            text: Translation.tr("View backdrop")
                            icon.name: "eye"
                            colBackground: Looks.colors.bg2
                            colBackgroundHover: Looks.colors.bg2Hover
                            colBackgroundActive: Looks.colors.bg2Active
                            colForeground: Looks.colors.fg
                            onClicked: multiMonCard.showBackdropView = true
                            WToolTip {
                                visible: parent.hovered
                                text: Translation.tr("Change the backdrop wallpaper (used for overview/blur)")
                            }
                        }

                        // Derive theme colors from backdrop
                        WSettingsSwitch {
                            setting: "appearance.wallpaperTheming.useBackdropForColors" // Ryoku: see WSettingsRow
                            visible: root.wBackdrop.enable ?? true
                            label: Translation.tr("Derive theme colors from backdrop")
                            icon: "eyedropper"
                            checked: Config.options?.appearance?.wallpaperTheming?.useBackdropForColors ?? false
                            onToggled: checked => {
                                if (!root.settingsHandlersReady)
                                    return
                                Config.setNestedValue("appearance.wallpaperTheming.useBackdropForColors", checked)
                                if (checked && !(root.wBackdrop.useMainWallpaper ?? true)) {
                                    Quickshell.execDetached([...Directories.wallpaperSwitchCommand, "--noswitch"])
                                }
                            }
                        }

                        // Inline wallpaper browser
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            spacing: 3

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                FluentIcon {
                                    icon: "folder"
                                    implicitSize: 11
                                    color: Looks.colors.subfg
                                    opacity: 0.6
                                }
                                WText {
                                    Layout.fillWidth: true
                                    text: {
                                        if (!root.heavySectionsReady) return Translation.tr("Wallpapers")
                                        const dir = Wallpapers.effectiveDirectory
                                        if (!dir) return Translation.tr("Wallpapers")
                                        const parts = dir.split("/")
                                        return parts[parts.length - 1] || parts[parts.length - 2] || Translation.tr("Wallpapers")
                                    }
                                    font.pixelSize: Looks.font.pixelSize.tiny
                                    color: Looks.colors.subfg
                                    opacity: 0.6
                                    elide: Text.ElideMiddle
                                }
                                WText {
                                    visible: root.heavySectionsReady
                                    text: root.heavySectionsReady ? (Wallpapers.folderModel.count + " " + Translation.tr("items")) : ""
                                    font.pixelSize: Looks.font.pixelSize.tiny
                                    color: Looks.colors.subfg
                                    opacity: 0.5
                                }
                            }

                            ListView {
                                id: bgWpStrip
                                visible: root.heavySectionsReady
                                Layout.fillWidth: true
                                Layout.preferredHeight: 70
                                orientation: ListView.Horizontal
                                spacing: 3
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds
                                model: root.heavySectionsReady && Wallpapers.folderModelReady ? Wallpapers.folderModel : null

                                delegate: Rectangle {
                                    id: bgWpThumb
                                    required property int index
                                    required property string filePath
                                    required property string fileName
                                    required property bool fileIsDir
                                    required property url fileUrl

                                    readonly property bool isCurrent: filePath === multiMonCard.selMonPath
                                    readonly property string thumbSource: {
                                        if (fileIsDir) return ""
                                        const thumb = Wallpapers.getExpectedThumbnailPath(filePath, "large")
                                        if (thumb) return FileUtils.fileUrl(thumb)
                                        return FileUtils.fileUrl(filePath)
                                    }

                                    width: fileIsDir ? 56 : 70
                                    height: bgWpStrip.height
                                    radius: Looks.radius.medium
                                    color: fileIsDir ? Looks.colors.bg1 : "transparent"
                                    border.width: isCurrent ? 2 : 0
                                    border.color: isCurrent ? Looks.colors.accent : "transparent"
                                    clip: true

                                    scale: bgThumbMa.containsMouse ? 0.95 : 1.0
                                    Behavior on scale { animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard } }

                                    FluentIcon {
                                        visible: bgWpThumb.fileIsDir
                                        anchors.centerIn: parent
                                        icon: "folder"
                                        implicitSize: 20
                                        color: Looks.colors.subfg
                                    }
                                    WText {
                                        visible: bgWpThumb.fileIsDir
                                        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 3 }
                                        text: bgWpThumb.fileName
                                        font.pixelSize: Looks.font.pixelSize.tiny
                                        color: Looks.colors.subfg
                                        width: parent.width - 4
                                        elide: Text.ElideRight
                                        horizontalAlignment: Text.AlignHCenter
                                    }

                                    Image {
                                        id: bgThumbImg
                                        visible: !bgWpThumb.fileIsDir && !WallpaperListener.isVideoPath(bgWpThumb.filePath)
                                        anchors.fill: parent
                                        anchors.margins: bgWpThumb.border.width
                                        fillMode: Image.PreserveAspectCrop
                                        source: visible ? bgWpThumb.thumbSource : ""
                                        sourceSize.width: 140
                                        sourceSize.height: 140
                                        cache: true
                                        asynchronous: true
                                        onStatusChanged: {
                                            if (status === Image.Error && bgWpThumb.filePath)
                                                source = FileUtils.fileUrl(bgWpThumb.filePath)
                                        }
                                        Connections {
                                            target: Wallpapers
                                            function onThumbnailGenerated(directory) {
                                                if (bgThumbImg.status !== Image.Ready && bgWpThumb.filePath) {
                                                    bgThumbImg.source = ""
                                                    bgThumbImg.source = bgWpThumb.thumbSource
                                                }
                                            }
                                        }
                                    }
                                    Image {
                                        visible: !bgWpThumb.fileIsDir && WallpaperListener.isVideoPath(bgWpThumb.filePath)
                                        anchors.fill: parent
                                        anchors.margins: bgWpThumb.border.width
                                        fillMode: Image.PreserveAspectCrop
                                        source: {
                                            if (!visible) return ""
                                            const ff = Wallpapers.videoFirstFrames[bgWpThumb.filePath]
                                            return ff ? FileUtils.fileUrl(ff) : ""
                                        }
                                        cache: true
                                        asynchronous: true
                                        Component.onCompleted: {
                                            if (root.heavySectionsReady && WallpaperListener.isVideoPath(bgWpThumb.filePath))
                                                Wallpapers.ensureVideoFirstFrame(bgWpThumb.filePath)
                                        }
                                    }

                                    Rectangle {
                                        visible: bgWpThumb.isCurrent && !bgWpThumb.fileIsDir
                                        anchors { top: parent.top; right: parent.right; margins: 2 }
                                        width: 11; height: 11; radius: 6
                                        color: Looks.colors.accent
                                        FluentIcon {
                                            anchors.centerIn: parent
                                            icon: "checkmark"
                                            implicitSize: 6
                                            color: Looks.colors.accentFg
                                        }
                                    }

                                    MouseArea {
                                        id: bgThumbMa
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        hoverEnabled: true
                                        onClicked: {
                                            if (bgWpThumb.fileIsDir) {
                                                Wallpapers.setDirectory(bgWpThumb.filePath)
                                                return
                                            }
                                            if (multiMonCard.showBackdropView) {
                                                Wallpapers.updatePerMonitorBackdropConfig(bgWpThumb.filePath, multiMonCard.selectedMonitor)
                                            } else {
                                                Wallpapers.select(bgWpThumb.filePath, Appearance.m3colors.darkmode, multiMonCard.selectedMonitor, "main")
                                            }
                                        }
                                    }

                                    WToolTip {
                                        visible: bgThumbMa.containsMouse
                                        text: bgWpThumb.fileName
                                    }
                                }
                            }

                            WText {
                                Layout.fillWidth: true
                                Layout.topMargin: 2
                                font.pixelSize: Looks.font.pixelSize.small - 2
                                color: Looks.colors.subfg
                                opacity: 0.6
                                text: Translation.tr("%1 monitors detected").arg(WallpaperListener.screenCount) + "  ·  " + Translation.tr("Ctrl+Alt+T targets focused output")
                            }
                        }
                    }
                }
            }
        }
    }

    WSettingsCard {
        title: Translation.tr("Wallpapers from the web")
        icon: "globe-search"

        WSettingsSwitch {
            label: Translation.tr("Search online in the wallpaper picker")
            icon: "globe-search"
            description: Translation.tr("Pictures and live wallpapers beside your folders")
            checked: Config.options?.wallhaven?.enable ?? true
            onToggled: checked => root.setNestedValueWhenReady("wallhaven.enable", checked)
        }

        // One switch per catalog (`wallhaven.sources`): the picker lists only the ones that are on.
        Repeater {
            model: (Config.options?.wallhaven?.enable ?? true) ? Wallhaven.wallpaperProviderIds : []
            delegate: WSettingsSwitch {
                required property string modelData
                label: Wallhaven.providerName(modelData)
                icon: Wallhaven.isLive(modelData) ? "video" : "image"
                description: Wallhaven.isLive(modelData) ? Translation.tr("Live wallpapers") : Translation.tr("Pictures")
                checked: Wallhaven.pickedProviderIds.includes(modelData)
                onToggled: checked => {
                    if (root.settingsHandlersReady && checked !== Wallhaven.pickedProviderIds.includes(modelData))
                        Wallhaven.setPicked(modelData, checked)
                }
            }
        }
    }

    WSettingsCard {
        title: Translation.tr("Shuffle")
        icon: "image-copy"

        WSettingsSwitch {
            label: Translation.tr("Shuffle wallpapers")
            icon: "arrow-sync"
            checked: Config.options?.background?.autoWallpaper?.enable ?? false
            onToggled: checked => Config.setNestedValue("background.autoWallpaper.enable", checked)
        }

        WSettingsSpinBox {
            visible: Config.options?.background?.autoWallpaper?.enable ?? false
            label: Translation.tr("Change every")
            icon: "timer"
            suffix: " min"
            from: 1; to: 240; stepSize: 1
            value: Config.options?.background?.autoWallpaper?.intervalMinutes ?? 30
            onValueChanged: Config.setNestedValue("background.autoWallpaper.intervalMinutes", value)
        }

        WSettingsTextField {
            visible: Config.options?.background?.autoWallpaper?.enable ?? false
            label: Translation.tr("From the folder")
            icon: "folder"
            placeholderText: "~/Pictures/Wallpapers"
            text: Config.options?.background?.autoWallpaper?.folder ?? ""
            onTextEdited: newText => Config.setNestedValue("background.autoWallpaper.folder", newText)
        }

        WSettingsSwitch {
            visible: Config.options?.background?.autoWallpaper?.enable ?? false
            label: Translation.tr("Colours follow")
            icon: "color"
            checked: Config.options?.background?.autoWallpaper?.generateColors ?? true
            onToggled: checked => Config.setNestedValue("background.autoWallpaper.generateColors", checked)
        }
    }

    WSettingsCard {
        title: Translation.tr("Wallpaper transitions")
        icon: "arrow-sync"

        WSettingsSwitch {
            setting: "background.transition.enable" // Ryoku: see WSettingsRow
            label: Translation.tr("Enable wallpaper transitions")
            icon: "play"
            description: Translation.tr("Animate wallpaper changes and previews. This is shared with Material ii so both panel families use the same transition pipeline.")
            checked: root.wallpaperTransitionEnabled
            onToggled: checked => root.setNestedValueWhenReady("background.transition.enable", checked)
        }

        WSettingsDropdown {
            setting: "background.transition.type" // Ryoku: see WSettingsRow
            visible: root.wallpaperTransitionEnabled
            label: Translation.tr("Transition style")
            icon: "arrow-sync"
            description: root.wallpaperTransitionIsShader
                ? Translation.tr("Rendered by Shima so both wallpapers stay synchronized during the shader effect")
                : Translation.tr("Rendered by AWWW using the same effect for previews and final wallpaper changes")
            currentValue: root.wallpaperTransitionUiType
            options: [
                { value: "none", displayName: Translation.tr("None") },
                { value: "simple", displayName: Translation.tr("Simple") },
                { value: "fade", displayName: Translation.tr("Fade") },
                { value: "left", displayName: Translation.tr("From left") },
                { value: "right", displayName: Translation.tr("From right") },
                { value: "top", displayName: Translation.tr("From top") },
                { value: "bottom", displayName: Translation.tr("From bottom") },
                { value: "wipe", displayName: Translation.tr("Wipe") },
                { value: "wave", displayName: Translation.tr("Wave") },
                { value: "grow", displayName: Translation.tr("Grow") },
                { value: "center", displayName: Translation.tr("Center") },
                { value: "any", displayName: Translation.tr("Any") },
                { value: "outer", displayName: Translation.tr("Outer") },
                { value: "random", displayName: Translation.tr("Random") },
                { value: "circleSelect", displayName: Translation.tr("Circle shader") },
                { value: "circlePit", displayName: Translation.tr("Circle pit") },
                { value: "magic", displayName: Translation.tr("Magic") },
                { value: "Doom", displayName: Translation.tr("Doom") },
                { value: "Peel", displayName: Translation.tr("Peel") },
                { value: "transition", displayName: Translation.tr("Shader fade") },
                { value: "pixelate", displayName: Translation.tr("Pixelate") },
                { value: "stripes", displayName: Translation.tr("Stripes") },
                { value: "crt", displayName: Translation.tr("CRT") },
                { value: "dissolve", displayName: Translation.tr("Dissolve") },
                { value: "glitch", displayName: Translation.tr("Glitch") },
                { value: "ripple", displayName: Translation.tr("Ripple") },
                { value: "shatter", displayName: Translation.tr("Shatter") },
                { value: "inirMelt", displayName: Translation.tr("Shima Melt") },
                { value: "inirVeil", displayName: Translation.tr("Chromatic Veil") },
                { value: "inirFracture", displayName: Translation.tr("Glass Fracture") },
                { value: "inirInk", displayName: Translation.tr("Sumi Wash") },
                { value: "inirPrism", displayName: Translation.tr("Prism Slices") },
                { value: "photoCutout", displayName: Translation.tr("Photo Cutout") },
                { value: "cropRelay", displayName: Translation.tr("Crop Relay") },
                { value: "softWarp", displayName: Translation.tr("Soft Warp") },
                { value: "filmGate", displayName: Translation.tr("Film Gate") },
                { value: "silkFold", displayName: Translation.tr("Silk Fold") },
                { value: "glassTide", displayName: Translation.tr("Glass Tide") },
                { value: "orbitPrint", displayName: Translation.tr("Orbit Print") },
                { value: "shaderRandom", displayName: Translation.tr("Random shader") }
            ]
            onSelected: value => root.setNestedValueWhenReady("background.transition.type", value)
        }

        WSettingsDropdown {
            setting: "background.transition.direction" // Ryoku: see WSettingsRow
            visible: root.wallpaperTransitionShowsDirection
            label: Translation.tr("Transition direction")
            icon: "arrow-right"
            description: Translation.tr("Choose where wipe and wave transitions travel from")
            currentValue: Config.options?.background?.transition?.direction ?? "right"
            options: [
                { value: "left", displayName: Translation.tr("From left") },
                { value: "right", displayName: Translation.tr("From right") },
                { value: "top", displayName: Translation.tr("From top") },
                { value: "bottom", displayName: Translation.tr("From bottom") }
            ]
            onSelected: value => root.setNestedValueWhenReady("background.transition.direction", value)
        }

        WSettingsSpinBox {
            setting: "background.transition.duration" // Ryoku: see WSettingsRow
            visible: root.wallpaperTransitionShowsDuration
            label: Translation.tr("Transition duration")
            icon: "timer"
            description: Translation.tr("How long the wallpaper transition takes")
            suffix: " ms"
            from: 0
            to: 6000
            stepSize: 100
            specialValueText: Translation.tr("Automatic")
            value: Config.options?.background?.transition?.duration ?? 0
            onValueChanged: root.setNestedValueWhenReady("background.transition.duration", value)
        }
    }

    WSettingsCard {
        title: Translation.tr("Wallpaper Effects")
                icon: "wand"

                WSettingsSwitch {
                    label: Translation.tr("Enable animated wallpapers (videos/GIFs)")
                    icon: "play"
                    description: Translation.tr("Play videos and GIFs as wallpaper. When disabled, shows a frozen frame")
                    checked: root.wBg.enableAnimation ?? true
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.enableAnimation", checked)
                }

                WSettingsSwitch {
                    setting: "background.pauseAnimationOnBattery" // Ryoku: see WSettingsRow
                    visible: root.wBg.enableAnimation ?? true
                    label: Translation.tr("Pause animated wallpapers on battery")
                    icon: "battery-saver"
                    description: Translation.tr("Freeze videos and GIFs while on battery power to save energy")
                    checked: Config.options?.background?.pauseAnimationOnBattery ?? true
                    onToggled: checked => root.setNestedValueWhenReady("background.pauseAnimationOnBattery", checked)
                }

                WSettingsDropdown {
                    setting: "background.videoPause" // Ryoku: see WSettingsRow
                    visible: root.wBg.enableAnimation ?? true
                    label: Translation.tr("Pause")
                    icon: "pause"
                    description: Translation.tr("A hidden wallpaper stops decoding and keeps its frame.")
                    currentValue: Config.options?.background?.videoPause ?? "covered"
                    options: [
                        { value: "never", displayName: Translation.tr("Never") },
                        { value: "fullscreen", displayName: Translation.tr("Behind fullscreen") },
                        { value: "covered", displayName: Translation.tr("When covered") }
                    ]
                    onSelected: newValue => root.setNestedValueWhenReady("background.videoPause", newValue)
                }

                WSettingsSwitch {
                    label: Translation.tr("Draw the wallpaper as glyphs")
                    icon: "grid"
                    description: Translation.tr("Pictures, GIFs and videos are redrawn as glowing characters.")
                    checked: Config.options?.background?.effects?.glyphs?.enable ?? false
                    onToggled: checked => root.setNestedValueWhenReady("background.effects.glyphs.enable", checked)
                }

                Loader {
                    Layout.fillWidth: true
                    active: Config.options?.background?.effects?.glyphs?.enable ?? false
                    visible: active
                    sourceComponent: WGlyphArtSettings {}
                }

                WSettingsSwitch {
                    label: Translation.tr("Enable blur")
                    icon: "eye"
                    description: Translation.tr("Blur wallpaper when windows are open. Temporarily hides during wallpaper transitions.")
                    checked: root.wEffects.enableBlur ?? false
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.effects.enableBlur", checked)
                }

                WSettingsSwitch {
                    visible: root.wBg.enableAnimation ?? true
                    label: Translation.tr("Blur animated wallpapers (videos/GIFs)")
                    icon: "pulse"
                    description: Translation.tr("Apply blur to animated wallpapers. Independent from window blur. May significantly impact performance.")
                    checked: root.wEffects.enableAnimatedBlur ?? false
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.effects.enableAnimatedBlur", checked)
                }

                WSettingsSpinBox {
                    visible: root.wEffects.enableBlur ?? false
                    label: Translation.tr("Blur radius")
                    icon: "settings"
                    description: Translation.tr("Amount of blur applied to wallpaper")
                    from: 0; to: 100; stepSize: 5
                    value: root.wEffects.blurRadius ?? 32
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.effects.blurRadius", value)
                }

                WSettingsSpinBox {
                    visible: root.wEffects.enableAnimatedBlur ?? false
                    label: Translation.tr("Animated blur strength")
                    icon: "options"
                    description: Translation.tr("Blur intensity for animated wallpapers (0-100%)")
                    suffix: "%"
                    from: 0; to: 100; stepSize: 5
                    value: root.wEffects.thumbnailBlurStrength ?? 70
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.effects.thumbnailBlurStrength", value)
                }

                WSettingsSpinBox {
                    label: Translation.tr("Dim overlay")
                    icon: "dark-theme"
                    description: Translation.tr("Darken the wallpaper")
                    suffix: "%"
                    from: 0; to: 100; stepSize: 5
                    value: root.wEffects.dim ?? 0
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.effects.dim", value)
                }

                WSettingsSpinBox {
                    label: Translation.tr("Extra dim with windows")
                    icon: "weather-moon"
                    description: Translation.tr("Additional dim when windows are present")
                    suffix: "%"
                    from: 0; to: 100; stepSize: 5
                    value: root.wEffects.dynamicDim ?? 0
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.effects.dynamicDim", value)
                }
            }

            WSettingsCard {
                title: Translation.tr("Backdrop (Overview)")
                icon: "library"

                WSettingsSwitch {
                    label: Translation.tr("Enable backdrop")
                    icon: "eye"
                    description: Translation.tr("Show backdrop layer for overview")
                    checked: root.wBackdrop.enable ?? true
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.backdrop.enable", checked)
                }

                WSettingsSwitch {
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Enable animated wallpapers (videos/GIFs)")
                    icon: "play"
                    description: Translation.tr("Play videos and GIFs in backdrop (may impact performance)")
                    checked: root.wBackdrop.enableAnimation ?? false
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.backdrop.enableAnimation", checked)
                }

                WSettingsSwitch {
                    visible: (root.wBackdrop.enable ?? true) && (root.wBackdrop.enableAnimation ?? false)
                    label: Translation.tr("Blur animated wallpapers (videos/GIFs)")
                    icon: "pulse"
                    description: Translation.tr("Apply blur to animated wallpapers in backdrop. May significantly impact performance.")
                    checked: root.wBackdrop.enableAnimatedBlur ?? false
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.backdrop.enableAnimatedBlur", checked)
                }

                WSettingsSwitch {
                    setting: "waffles.background.backdrop.useMainWallpaper" // Ryoku: see WSettingsRow
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Use separate wallpaper")
                    icon: "image"
                    description: Translation.tr("Use a different wallpaper for backdrop")
                    checked: !(root.wBackdrop.useMainWallpaper ?? true)
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.backdrop.useMainWallpaper", !checked)
                }

                WSettingsButton {
                    visible: (root.wBackdrop.enable ?? true) && !(root.wBackdrop.useMainWallpaper ?? true)
                    label: Translation.tr("Backdrop wallpaper")
                    icon: "image-copy"
                    buttonText: Translation.tr("Change")
                    onButtonClicked: {
                        Config.setNestedValue("wallpaperSelector.selectionTarget", "waffle-backdrop")
                        ShellExec.ipc("wallpaperSelector", "toggle")
                    }
                }

                WSettingsSwitch {
                    setting: "appearance.wallpaperTheming.useBackdropForColors" // Ryoku: see WSettingsRow
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Derive theme colors from backdrop")
                    icon: "eyedropper"
                    description: Translation.tr("Generate theme colors from the backdrop wallpaper instead of the main wallpaper")
                    checked: Config.options?.appearance?.wallpaperTheming?.useBackdropForColors ?? false
                    onToggled: checked => {
                        if (!root.settingsHandlersReady)
                            return
                        Config.setNestedValue("appearance.wallpaperTheming.useBackdropForColors", checked)
                        if (checked && !(root.wBackdrop.useMainWallpaper ?? true)) {
                            Quickshell.execDetached([...Directories.wallpaperSwitchCommand, "--noswitch"])
                        }
                    }
                }

                WSettingsSwitch {
                    setting: "waffles.background.backdrop.hideWallpaper" // Ryoku: see WSettingsRow
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Hide main wallpaper")
                    icon: "eye-off"
                    description: Translation.tr("Show only backdrop, hide main wallpaper")
                    checked: root.wBackdrop.hideWallpaper ?? false
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.backdrop.hideWallpaper", checked)
                }

                WSettingsSpinBox {
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Backdrop blur")
                    icon: "auto"
                    description: Translation.tr("Amount of blur for backdrop layer")
                    from: 0; to: 100; stepSize: 5
                    value: root.wBackdrop.blurRadius ?? 64
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.backdrop.blurRadius", value)
                }

                WSettingsSpinBox {
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Backdrop dim")
                    icon: "dark-theme"
                    description: Translation.tr("Darken the backdrop layer")
                    suffix: "%"
                    from: 0; to: 100; stepSize: 5
                    value: root.wBackdrop.dim ?? 0
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.backdrop.dim", value)
                }

                WSettingsSpinBox {
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Backdrop saturation")
                    icon: "weather-sunny"
                    description: Translation.tr("Increase color intensity")
                    suffix: "%"
                    from: -100; to: 100; stepSize: 10
                    value: root.wBackdrop.saturation ?? 0
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.backdrop.saturation", value)
                }

                WSettingsSpinBox {
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Backdrop contrast")
                    icon: "flash-on"
                    description: Translation.tr("Increase light/dark difference")
                    suffix: "%"
                    from: -100; to: 100; stepSize: 10
                    value: root.wBackdrop.contrast ?? 0
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.backdrop.contrast", value)
                }

                WSettingsSwitch {
                    visible: root.wBackdrop.enable ?? true
                    label: Translation.tr("Enable vignette")
                    icon: "border-outside"
                    description: Translation.tr("Add a dark gradient around the edges of the backdrop")
                    checked: root.wBackdrop.vignetteEnabled ?? false
                    onToggled: checked => root.setNestedValueWhenReady("waffles.background.backdrop.vignetteEnabled", checked)
                }

                WSettingsSpinBox {
                    visible: (root.wBackdrop.enable ?? true) && (root.wBackdrop.vignetteEnabled ?? false)
                    label: Translation.tr("Vignette intensity")
                    icon: "brightness-high"
                    description: Translation.tr("How dark the vignette effect should be")
                    suffix: "%"
                    from: 0; to: 100; stepSize: 5
                    value: Math.round((root.wBackdrop.vignetteIntensity ?? 0.5) * 100)
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.backdrop.vignetteIntensity", value / 100.0)
                }

                WSettingsSpinBox {
                    visible: (root.wBackdrop.enable ?? true) && (root.wBackdrop.vignetteEnabled ?? false)
                    label: Translation.tr("Vignette radius")
                    icon: "eye"
                    description: Translation.tr("How far the vignette extends from the edges")
                    suffix: "%"
                    from: 10; to: 100; stepSize: 5
                    value: Math.round((root.wBackdrop.vignetteRadius ?? 0.7) * 100)
                    onValueChanged: root.setNestedValueWhenReady("waffles.background.backdrop.vignetteRadius", value / 100.0)
                }
            }

    WSettingsCard {
        title: Translation.tr("Desktop Clock")
        icon: "schedule"

        WSettingsSwitch {
            label: Translation.tr("Enable clock")
            icon: "schedule"
            description: Translation.tr("Show a desktop clock on the Waffle wallpaper layer")
            checked: root.wClock.enable ?? false
            onToggled: checked => root.setNestedValueWhenReady("waffles.background.widgets.clock.enable", checked)
        }

        ColumnLayout {
            visible: root.wClock.enable ?? false
            Layout.fillWidth: true
            spacing: 0

                    WSettingsRow {
                        label: Translation.tr("Placement")
                        icon: "drag_pan"
                        description: Translation.tr("Use Draggable to place it manually, or let Waffle choose the least busy region")
                    }

                    WSettingsChoiceGroup {
                        Layout.leftMargin: 0
                        Layout.rightMargin: 0
                        Layout.bottomMargin: 8
                        columns: 3
                        options: [
                            { label: Translation.tr("Draggable"), value: "free" },
                            { label: Translation.tr("Least busy"), value: "leastBusy" },
                            { label: Translation.tr("Most busy"), value: "mostBusy" }
                        ]
                        currentValue: root.wClock.placementStrategy ?? "leastBusy"
                        onSelected: newValue => Config.setNestedValue("waffles.background.widgets.clock.placementStrategy", newValue)
                    }

                    WSettingsButton {
                        visible: (root.wClock.placementStrategy ?? "leastBusy") === "free"
                        label: Translation.tr("Reset free position")
                        icon: "arrow-counterclockwise"
                        description: Translation.tr("Move the draggable clock back to its default position")
                        buttonText: Translation.tr("Center")
                        buttonIcon: "arrow-counterclockwise"
                        onButtonClicked: {
                            Config.setNestedValue("waffles.background.widgets.clock.x", 100)
                            Config.setNestedValue("waffles.background.widgets.clock.y", 100)
                        }
                    }

                    WSettingsDropdown {
                        label: Translation.tr("Clock style")
                        icon: "options"
                        description: Translation.tr("Choose how prominent the wallpaper clock feels")
                        currentValue: root.wClock.style ?? "hero"
                        options: [
                            { value: "hero", displayName: Translation.tr("Hero") },
                            { value: "balanced", displayName: Translation.tr("Balanced") },
                            { value: "minimal", displayName: Translation.tr("Minimal") },
                            { value: "card", displayName: Translation.tr("Card") }
                        ]
                        onSelected: newValue => Config.setNestedValue("waffles.background.widgets.clock.style", newValue)
                    }

                    WSettingsDropdown {
                        label: Translation.tr("Time format")
                        icon: "schedule"
                        description: Translation.tr("Follow the global clock format or override it for the wallpaper clock")
                        currentValue: root.wClock.timeFormat ?? "system"
                        options: [
                            { value: "system", displayName: Translation.tr("Follow system") },
                            { value: "24h", displayName: Translation.tr("24-hour") },
                            { value: "12h", displayName: Translation.tr("12-hour") }
                        ]
                        onSelected: newValue => Config.setNestedValue("waffles.background.widgets.clock.timeFormat", newValue)
                    }

                    WSettingsSwitch {
                        label: Translation.tr("Show seconds")
                        icon: "timer"
                        description: Translation.tr("Update the wallpaper clock every second")
                        checked: root.wClock.showSeconds ?? false
                        onToggled: checked => root.setNestedValueWhenReady("waffles.background.widgets.clock.showSeconds", checked)
                    }

                    WSettingsSwitch {
                        label: Translation.tr("Show date")
                        icon: "news"
                        description: Translation.tr("Display a second line with the current date")
                        checked: root.wClock.showDate ?? true
                        onToggled: checked => root.setNestedValueWhenReady("waffles.background.widgets.clock.showDate", checked)
                    }

                    WSettingsDropdown {
                        visible: root.wClock.showDate ?? true
                        label: Translation.tr("Date style")
                        icon: "list"
                        description: Translation.tr("Control how much date information is shown")
                        currentValue: root.wClock.dateStyle ?? "long"
                        options: [
                            { value: "long", displayName: Translation.tr("Long") },
                            { value: "minimal", displayName: Translation.tr("Minimal") },
                            { value: "weekday", displayName: Translation.tr("Weekday only") },
                            { value: "numeric", displayName: Translation.tr("Numeric") }
                        ]
                        onSelected: newValue => Config.setNestedValue("waffles.background.widgets.clock.dateStyle", newValue)
                    }

                    WSettingsDropdown {
                        label: Translation.tr("Color tone")
                        icon: "eyedropper"
                        description: Translation.tr("Blend with wallpaper colors or keep the text neutral")
                        currentValue: root.wClock.colorMode ?? "adaptive"
                        options: [
                            { value: "adaptive", displayName: Translation.tr("Adaptive") },
                            { value: "accent", displayName: Translation.tr("Accent") },
                            { value: "plain", displayName: Translation.tr("Plain") }
                        ]
                        onSelected: newValue => Config.setNestedValue("waffles.background.widgets.clock.colorMode", newValue)
                    }

                    WSettingsSwitch {
                        label: Translation.tr("Animate time change")
                        icon: "arrow-clockwise"
                        description: Translation.tr("Smoothly animate the clock text when time changes")
                        checked: root.wClock.digital?.animateChange ?? true
                        onToggled: checked => root.setNestedValueWhenReady("waffles.background.widgets.clock.digital.animateChange", checked)
                    }

                    WSettingsSpinBox {
                        label: Translation.tr("Clock dim")
                        icon: "dark-theme"
                        description: Translation.tr("Darken the clock text without affecting the wallpaper")
                        suffix: "%"
                        from: 0; to: 100; stepSize: 5
                        value: root.wClock.dim ?? 55
                        onValueChanged: root.setNestedValueWhenReady("waffles.background.widgets.clock.dim", value)
                    }

                    WSettingsSpinBox {
                        label: Translation.tr("Time scale")
                        icon: "schedule"
                        description: Translation.tr("Scale the main time line independently")
                        suffix: "%"
                        from: 65; to: 160; stepSize: 5
                        value: root.wClock.timeScale ?? 100
                        onValueChanged: root.setNestedValueWhenReady("waffles.background.widgets.clock.timeScale", value)
                    }

                    WSettingsSpinBox {
                        visible: root.wClock.showDate ?? true
                        label: Translation.tr("Date scale")
                        icon: "text-font"
                        description: Translation.tr("Scale the date line independently")
                        suffix: "%"
                        from: 65; to: 160; stepSize: 5
                        value: root.wClock.dateScale ?? 100
                        onValueChanged: root.setNestedValueWhenReady("waffles.background.widgets.clock.dateScale", value)
                    }

                    WSettingsSwitch {
                        label: Translation.tr("Show shadow")
                        icon: "dark-theme"
                        description: Translation.tr("Use a shadow behind the text for better contrast")
                        checked: root.wClock.showShadow ?? true
                        onToggled: checked => root.setNestedValueWhenReady("waffles.background.widgets.clock.showShadow", checked)
                    }

                    WSettingsSwitch {
                        label: Translation.tr("Show lock status")
                        icon: "lock-closed"
                        description: Translation.tr("Show the locked status row when the screen is locked")
                        checked: root.wClock.showLockStatus ?? true
                        onToggled: checked => root.setNestedValueWhenReady("waffles.background.widgets.clock.showLockStatus", checked)
                    }

                    WSettingsFontSelector {
                        label: Translation.tr("Clock font")
                        icon: "text-font"
                        description: Translation.tr("Choose a font for the Waffle desktop clock")
                        currentFont: root.wClock.fontFamily ?? "Roboto Flex"
                        featuredFonts: [
                            Looks.font.family.ui,
                            "Space Grotesk",
                            "Roboto Flex",
                            "Segoe UI Variable Display",
                            "Segoe UI Variable Text",
                            "Inter"
                        ]
                        onSelected: fontFamily => Config.setNestedValue("waffles.background.widgets.clock.fontFamily", fontFamily)
                    }
        }
    }
}
