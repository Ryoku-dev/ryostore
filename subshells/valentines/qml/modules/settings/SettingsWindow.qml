/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

PanelWindow {
    id: settingsWin

    property var targetScreen: Runtime.targetScreen
    screen: targetScreen
    signal closeRequested()

    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "valentines:settings"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    property int activePage: Runtime.settingsPage
    onActivePageChanged: if (Runtime.settingsPage !== activePage) Runtime.settingsPage = activePage
    Connections {
        target: Runtime
        function onSettingsPageChanged() { settingsWin.selectPage(Runtime.settingsPage); }
    }
    property int tvSourceMode: 0

    readonly property var pages: [
        { id: "appearance", icon: "palette",        title: "Appearance",     state: _colourLabel() },
        { id: "glass",      icon: "blur_on",        title: "Glass",          state: Settings.glassBlur ? ("Refraction " + Settings.glassLiquid.toFixed(2) + "x") : "Off" },
        { id: "layout",     icon: "dock_to_bottom", title: "Layout",         state: (Settings.barLayout === "unified" ? "Unified" : "Islands") + (Settings.dockEnabled ? (Settings.dockAutohide ? " · Autohide" : " · Dock") : "") },
        { id: "hardware",   icon: "piano",          title: "Synth & iPod",   state: (Settings.ipodPlacement === "pocket" ? "Pocket" : "Center") + " · " + _finishLabel() },
        { id: "media",      icon: "music_note",     title: "Media & profile",state: Settings.userName + " · " + (Settings.lyricsEnabled ? "Lyrics on" : "Lyrics off") },
        { id: "about",      icon: "favorite",       title: "About",          state: "Valentines 2.1.2" }
    ]

    function _colourLabel() {
        if (Settings.colorMode === "matugen") return "Wallpaper";
        if (Settings.colorMode === "cover") return "Playing cover";
        if (Settings.colorMode === "custom") return "Custom";
        return "Black & Pink";
    }

    function _finishLabel() {
        if (Settings.ipodFinish === "aluminum") return "Aluminum";
        if (Settings.ipodFinish === "tinted") return "Tinted";
        return "Obsidian";
    }

    function selectPage(idx) {
        if (idx === activePage) return;
        activePage = idx;
        studioTv.triggerStatic();
    }

    function close() {
        Runtime.settingsOpen = false;
        closeRequested();
    }

    readonly property var customSwatches: [
        { name: "Valen Pink",  hex: "#E84C8B" },
        { name: "Coral Ink",   hex: "#F07A65" },
        { name: "Amber Tape",  hex: "#E5A54B" },
        { name: "Sage Wall",   hex: "#5AC48A" },
        { name: "Ice Tube",    hex: "#5AA8E8" },
        { name: "Lilac Mist",  hex: "#A87CE8" }
    ]

    readonly property url tvPreviewUrl: {
        if (tvSourceMode === 1 && String(MediaService.artUrl).length > 0) return MediaService.artUrl;
        if (tvSourceMode === 2 && WallpaperService.resolvedWallpaper.length > 0) return "file://" + WallpaperService.resolvedWallpaper;
        if (Settings.userAvatar.length > 0) return "file://" + Settings.userAvatar;
        if (String(MediaService.artUrl).length > 0) return MediaService.artUrl;
        if (WallpaperService.resolvedWallpaper.length > 0) return "file://" + WallpaperService.resolvedWallpaper;
        return "";
    }

    ValenSpring {
        id: bloomSpring
        stiffness: Motion.springBloom.stiffness
        dampingRatio: Motion.springBloom.dampingRatio
        value: Motion.reducedMotion ? 1.0 : 0.91
        target: 1.0
        Component.onCompleted: {
            if (!Motion.reducedMotion) impulse(0.91, 1.0, 0.0);
        }
    }

    ValenBackdrop {
        id: settingsBackdrop
        targetScreen: settingsWin.screen
        needed: settingsWin.visible && Settings.glassBlur && !Motion.reducedMotion
    }

    Rectangle {
        anchors.fill: parent
        color: "#86000000"
        MouseArea { anchors.fill: parent; onClicked: settingsWin.close() }
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: settingsWin.close()
        Keys.onUpPressed: settingsWin.selectPage((settingsWin.activePage - 1 + settingsWin.pages.length) % settingsWin.pages.length)
        Keys.onDownPressed: settingsWin.selectPage((settingsWin.activePage + 1) % settingsWin.pages.length)
    }

    ClippingRectangle {
        id: windowFrame
        anchors.centerIn: parent
        width: Math.min(1120, parent.width - Dimens.step10)
        height: Math.min(720, parent.height - Dimens.step10)
        radius: Dimens.radiusArtwork
        color: ValenPalette.background
        scale: bloomSpring.value

        MouseArea { anchors.fill: parent }

        AmbientWash {
            anchors.fill: parent
            drift: settingsWin.visible
            fade: 0.72
            strength: 0.78 * Settings.washStrength
            pourOrigin: Qt.point(0.16, 0.28)
        }

        WallGrain {
            anchors.fill: parent
            strength: 0.85 * Settings.grainStrength
        }

        Rectangle {
            anchors.fill: parent
            radius: windowFrame.radius
            color: "transparent"
            border.width: 1
            border.color: ValenPalette.glassEdge
            z: 99
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Dimens.step5
            spacing: Dimens.step5

            GlassSurface {
                id: sidebarGlass
                Layout.preferredWidth: 288
                Layout.fillHeight: true
                radius: Dimens.radiusCard
                backdrop: settingsBackdrop
                screenX: windowFrame.x + Dimens.step5
                screenY: windowFrame.y + Dimens.step5
                blurRadius: Math.max(10, Settings.glassBlurRadius)
                tintStrength: Math.min(0.56, Settings.glassTint + 0.16)
                rimStrength: Settings.glassRim
                sweepKey: settingsWin.activePage

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Dimens.step4
                    spacing: Dimens.step3

                    RowLayout {
                        Layout.fillWidth: true
                        ValenTag {
                            width: 100
                            height: 68
                            animate: true
                        }
                        Item { Layout.fillWidth: true }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 190

                        CrtTv {
                            id: studioTv
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: -4
                            width: 176
                            height: 183
                            cabinetTint: ValenPalette.primary
                            screenSource: settingsWin.tvPreviewUrl
                            channelBadge: ""
                            fallbackText: Settings.userName.length > 0 ? Settings.userName.charAt(0).toUpperCase() : "V"
                            sway: settingsWin.visible
                            tubeFlashOnMount: true
                            onClicked: {
                                settingsWin.tvSourceMode = (settingsWin.tvSourceMode + 1) % 3;
                                triggerStatic();
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            text: "Click TV to change image"
                            color: ValenPalette.text3
                            font.family: Type.uiMediumFamily
                            font.pixelSize: 10
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: ValenPalette.hairline
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        LiquidDroplet {
                            anchors.fill: parent
                            vertical: true
                            targetX: 0
                            targetY: settingsWin.activePage * 52
                            targetWidth: parent.width
                            targetHeight: 48
                        }

                        Column {
                            anchors.fill: parent
                            spacing: 0

                            Repeater {
                                model: settingsWin.pages

                                ValenTap {
                                    id: idxRow
                                    required property var modelData
                                    required property int index
                                    readonly property bool selected: index === settingsWin.activePage

                                    width: parent.width
                                    height: 52
                                    radius: Dimens.radiusRow
                                    showHighlight: !selected
                                    onClicked: settingsWin.selectPage(index)

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step3
                                        anchors.rightMargin: Dimens.step3
                                        spacing: Dimens.step3

                                        MaterialIcon {
                                            icon: idxRow.modelData.icon
                                            size: 20
                                            filled: idxRow.selected
                                            color: idxRow.selected ? ValenPalette.primary : ValenPalette.text2
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1

                                            Text {
                                                text: idxRow.modelData.title
                                                color: idxRow.selected ? ValenPalette.textOnContainer : ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 13
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                text: idxRow.modelData.state
                                                color: idxRow.selected ? ValenPalette.withAlpha(ValenPalette.textOnContainer, 0.78) : ValenPalette.text3
                                                font.family: Type.uiMediumFamily
                                                font.pixelSize: 11
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Dimens.step4

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Dimens.step3

                    KineticText {
                        text: settingsWin.pages[settingsWin.activePage].title
                        pixelSize: Type.displaySmallSize
                        underline: true
                        maxUnderlineWidth: 260
                    }

                    Item { Layout.fillWidth: true }

                    ValenButton {
                        text: "Reset defaults"
                        role: "quiet"
                        compactHeight: 38
                        onClicked: {
                            Settings.applyDefaults();
                            studioTv.triggerStatic();
                        }
                    }

                    ValenTap {
                        width: 40
                        height: 40
                        radius: Dimens.radiusPill
                        baseColor: ValenPalette.fill
                        onClicked: settingsWin.close()
                        MaterialIcon { anchors.centerIn: parent; icon: "close"; size: 19; color: ValenPalette.text }
                    }
                }

                component LiquidSwitchRow: Item {
                    id: swRow
                    property string title: ""
                    property string subtitle: ""
                    property bool checked: false
                    property bool showDivider: true
                    signal toggled(bool value)

                    width: parent ? parent.width : 500
                    height: 66

                    Rectangle {
                        visible: swRow.showDivider
                        width: parent.width
                        height: 1
                        color: ValenPalette.hairline
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Dimens.step4
                        anchors.rightMargin: Dimens.step4
                        spacing: Dimens.step4

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: swRow.title
                                color: ValenPalette.text
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 14
                            }
                            Text {
                                visible: swRow.subtitle.length > 0
                                Layout.fillWidth: true
                                text: swRow.subtitle
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                        }

                        ValenLiquidSwitch {
                            checked: swRow.checked
                            onToggled: (v) => swRow.toggled(v)
                        }
                    }
                }

                component PaintSliderRow: Item {
                    id: slRow
                    property string label: ""
                    property string readout: ""
                    property real normValue: 0.5
                    property bool showDivider: true
                    signal movedNorm(real n)

                    width: parent ? parent.width : 500
                    height: 58

                    Rectangle {
                        visible: slRow.showDivider
                        width: parent.width
                        height: 1
                        color: ValenPalette.hairline
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Dimens.step4
                        anchors.rightMargin: Dimens.step4
                        spacing: Dimens.step4

                        Text {
                            Layout.preferredWidth: 162
                            text: slRow.label
                            color: ValenPalette.text
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: 13
                        }

                        PaintRail {
                            Layout.fillWidth: true
                            value: slRow.normValue
                            badgeText: slRow.readout
                            onMoved: (v) => slRow.movedNorm(v)
                        }

                        Text {
                            Layout.preferredWidth: 54
                            horizontalAlignment: Text.AlignRight
                            text: slRow.readout
                            color: ValenPalette.primary
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: 12
                            font.features: Type.tabularFeatures
                        }
                    }
                }

                Flickable {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentHeight: pageStack.implicitHeight + Dimens.step8
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: pageStack
                        width: parent.width
                        spacing: Dimens.step4

                        ColumnLayout {
                            visible: settingsWin.activePage === 0
                            Layout.fillWidth: true
                            spacing: Dimens.step4

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: Dimens.step3
                                rowSpacing: Dimens.step3

                                component ModeCard: ValenTap {
                                    id: mc
                                    property string modeId: ""
                                    property string title: ""
                                    property string desc: ""
                                    property color swatchBg: "#000000"
                                    property color swatchAccent: "#E84C8B"
                                    readonly property bool active: Settings.colorMode === modeId

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 88
                                    radius: Dimens.radiusRow
                                    baseColor: active ? ValenPalette.container : ValenPalette.surface
                                    onClicked: {
                                        Settings.colorMode = modeId;
                                        studioTv.triggerStatic();
                                        if (modeId === "matugen" && WallpaperService.resolvedWallpaper.length > 0) {
                                            ValenPalette.extractMatugenFromImage(WallpaperService.resolvedWallpaper);
                                        }
                                    }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: Dimens.step4
                                        spacing: Dimens.step3

                                        Rectangle {
                                            Layout.preferredWidth: 42
                                            Layout.preferredHeight: 42
                                            radius: 14
                                            color: mc.swatchBg
                                            border.color: ValenPalette.hairline
                                            border.width: 1
                                            Rectangle {
                                                width: 18; height: 18; radius: 9
                                                anchors.centerIn: parent
                                                color: mc.swatchAccent
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text {
                                                text: mc.title
                                                color: mc.active ? ValenPalette.textOnContainer : ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 14
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                text: mc.desc
                                                color: mc.active ? ValenPalette.withAlpha(ValenPalette.textOnContainer, 0.78) : ValenPalette.text2
                                                font.family: Type.uiMediumFamily
                                                font.pixelSize: 12
                                                wrapMode: Text.WordWrap
                                            }
                                        }

                                        PenMark {
                                            visible: mc.active
                                            kind: "tick"
                                            ink: ValenPalette.primary
                                            width: 18
                                            height: 18
                                        }
                                    }
                                }

                                ModeCard {
                                    modeId: "black-pink"
                                    title: "Black & Pink"
                                    desc: "Pure black background with Valen pink accents."
                                    swatchBg: "#000000"
                                    swatchAccent: "#E84C8B"
                                }
                                ModeCard {
                                    modeId: "matugen"
                                    title: "Wallpaper"
                                    desc: "Match colours to your current wallpaper."
                                    swatchBg: ValenPalette.surface2
                                    swatchAccent: ValenPalette.matugenSeed.length > 0 ? ValenPalette.matugenSeed : ValenPalette.primary
                                }
                                ModeCard {
                                    modeId: "cover"
                                    title: "Playing cover"
                                    desc: "Update colours from the active track artwork."
                                    swatchBg: ValenPalette.washFloor
                                    swatchAccent: ValenPalette.coverSeed.length > 0 ? ValenPalette.coverSeed : ValenPalette.primary
                                }
                                ModeCard {
                                    modeId: "custom"
                                    title: "Custom colour"
                                    desc: "Pick any accent colour below."
                                    swatchBg: Settings.customBlackWall ? "#000000" : ValenPalette.surface2
                                    swatchAccent: Settings.customSeed
                                }
                            }

                            GroupSurface {
                                Layout.fillWidth: true

                                Item {
                                    width: parent.width
                                    height: 76

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step3

                                        Repeater {
                                            model: settingsWin.customSwatches

                                            ValenTap {
                                                id: swBtn
                                                required property var modelData
                                                readonly property bool chosen: Settings.colorMode === "custom" && Settings.customSeed.toLowerCase() === modelData.hex.toLowerCase()

                                                width: 40
                                                height: 40
                                                radius: 20
                                                baseColor: modelData.hex
                                                onClicked: {
                                                    Settings.customSeed = modelData.hex;
                                                    Settings.colorMode = "custom";
                                                    studioTv.triggerStatic();
                                                }

                                                PenMark {
                                                    visible: swBtn.chosen
                                                    anchors.centerIn: parent
                                                    kind: "tick"
                                                    ink: "#000000"
                                                    width: 18
                                                    height: 18
                                                }
                                            }
                                        }

                                        Item { Layout.fillWidth: true }

                                        ValenButton {
                                            text: "Wallpapers"
                                            icon: "wallpaper"
                                            role: "tonal"
                                            compactHeight: 38
                                            onClicked: Runtime.toggleWallpapers(settingsWin.screen)
                                        }
                                    }
                                }

                                LiquidSwitchRow {
                                    title: "Pure black background for custom colour"
                                    subtitle: "Use #000000 surfaces instead of tinted dark surfaces"
                                    checked: Settings.customBlackWall
                                    onToggled: (v) => Settings.customBlackWall = v
                                }

                                PaintSliderRow {
                                    label: "Background grain"
                                    readout: Math.round(Settings.grainStrength * 100) + "%"
                                    normValue: Settings.grainStrength
                                    onMovedNorm: (n) => Settings.grainStrength = n
                                }

                                PaintSliderRow {
                                    label: "Ambient colour wash"
                                    readout: Math.round(Settings.washStrength * 100) + "%"
                                    normValue: Settings.washStrength
                                    onMovedNorm: (n) => Settings.washStrength = n
                                }

                                Rectangle { width: parent.width; height: 1; color: ValenPalette.hairline }

                                Item {
                                    width: parent.width
                                    height: 68
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step3

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text { text: "Overlay background"; color: ValenPalette.text; font.family: Type.uiFamily; font.weight: Font.DemiBold; font.pixelSize: 14 }
                                            Text { text: "Background used in Overview and Wallpaper Picker"; color: ValenPalette.text2; font.family: Type.uiMediumFamily; font.pixelSize: 12 }
                                        }

                                        Row {
                                            spacing: Dimens.step2
                                            ValenButton {
                                                text: "Blurred"
                                                role: Settings.overlayBackdrop === "blurred" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.overlayBackdrop = "blurred"
                                            }
                                            ValenButton {
                                                text: "Valen wall"
                                                role: Settings.overlayBackdrop === "valen" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.overlayBackdrop = "valen"
                                            }
                                        }
                                    }
                                }

                                LiquidSwitchRow {
                                    title: "Reduce motion"
                                    subtitle: "Use short fades instead of spring and pour animations"
                                    checked: Settings.reducedMotion
                                    onToggled: (v) => Settings.reducedMotion = v
                                }
                            }
                        }

                        ColumnLayout {
                            visible: settingsWin.activePage === 1
                            Layout.fillWidth: true
                            spacing: Dimens.step4

                            ClippingRectangle {
                                id: labStage
                                Layout.fillWidth: true
                                Layout.preferredHeight: 168
                                radius: 24
                                color: "#0B0A0E"

                                Image {
                                    anchors.fill: parent
                                    source: WallpaperService.resolvedWallpaper.length > 0
                                        ? ("file://" + WallpaperService.resolvedWallpaper) : ""
                                    fillMode: Image.PreserveAspectCrop
                                    sourceSize: Qt.size(960, 320)
                                    smooth: true
                                }

                                Row {
                                    anchors.fill: parent
                                    visible: WallpaperService.resolvedWallpaper.length === 0
                                    Rectangle { width: parent.width * 0.34; height: parent.height; color: ValenPalette.container }
                                    Rectangle { width: parent.width * 0.33; height: parent.height; color: ValenPalette.primary }
                                    Rectangle { width: parent.width * 0.33; height: parent.height; color: ValenPalette.washHigh }
                                }

                                GlassSurface {
                                    id: samplePill
                                    x: Math.max(16, Math.min(labStage.width - width - 16, _px))
                                    y: Math.max(16, Math.min(labStage.height - height - 16, _py))
                                    width: 268
                                    height: 78
                                    radius: 39
                                    backdrop: settingsBackdrop
                                    screenX: windowFrame.x + Dimens.step5 + 288 + Dimens.step5 + x
                                    screenY: windowFrame.y + Dimens.step5 + 58 + y
                                    blurRadius: Settings.glassBlurRadius
                                    tintStrength: Settings.glassTint
                                    rimStrength: Settings.glassRim
                                    dispersionStrength: Settings.glassDispersion
                                    liquidStrength: Settings.glassLiquid
                                    magnifyMul: 0.85

                                    property real _px: (labStage.width - width) * 0.5
                                    property real _py: (labStage.height - height) * 0.5

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 20
                                        anchors.rightMargin: 20
                                        spacing: 12

                                        MaterialIcon { icon: "lens_blur"; size: 22; color: ValenPalette.primary }
                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1
                                            Text {
                                                text: "Glass preview"
                                                color: ValenPalette.text
                                                font.family: Type.displayFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 15
                                            }
                                            Text {
                                                text: "Drag to test refraction"
                                                color: ValenPalette.text2
                                                font.family: Type.uiMediumFamily
                                                font.pixelSize: 11
                                            }
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                                        property real ox: 0
                                        property real oy: 0
                                        onPressed: (ev) => { ox = ev.x; oy = ev.y; }
                                        onPositionChanged: (ev) => {
                                            if (!(ev.buttons & Qt.LeftButton)) return;
                                            samplePill._px = Math.max(16, Math.min(labStage.width - samplePill.width - 16, samplePill._px + (ev.x - ox)));
                                            samplePill._py = Math.max(16, Math.min(labStage.height - samplePill.height - 16, samplePill._py + (ev.y - oy)));
                                        }
                                    }
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: labStage.radius
                                    color: "transparent"
                                    border.width: 1
                                    border.color: ValenPalette.hairline
                                }
                            }

                            GroupSurface {
                                Layout.fillWidth: true

                                LiquidSwitchRow {
                                    showDivider: false
                                    title: "Liquid glass"
                                    subtitle: "Enable blur, edge refraction, and colour dispersion on panels"
                                    checked: Settings.glassBlur
                                    onToggled: (v) => Settings.glassBlur = v
                                }

                                LiquidSwitchRow {
                                    title: "Live window backdrop"
                                    subtitle: "Include open windows behind glass panels (uses more GPU memory)"
                                    checked: Settings.glassRealtime
                                    onToggled: (v) => Settings.glassRealtime = v
                                }

                                PaintSliderRow {
                                    label: "Refraction"
                                    readout: Settings.glassLiquid.toFixed(2) + "x"
                                    normValue: (Settings.glassLiquid - 0.2) / 1.8
                                    onMovedNorm: (n) => Settings.glassLiquid = Math.round((0.2 + n * 1.8) * 20) / 20
                                }

                                PaintSliderRow {
                                    label: "Blur radius"
                                    readout: Math.round(Settings.glassBlurRadius) + " px"
                                    normValue: (Settings.glassBlurRadius - 2.0) / 26.0
                                    onMovedNorm: (n) => Settings.glassBlurRadius = Math.round(2.0 + n * 26.0)
                                }

                                PaintSliderRow {
                                    label: "Dark tint"
                                    readout: Math.round(Settings.glassTint * 100) + "%"
                                    normValue: (Settings.glassTint - 0.15) / 0.60
                                    onMovedNorm: (n) => Settings.glassTint = Math.round((0.15 + n * 0.60) * 100) / 100
                                }

                                PaintSliderRow {
                                    label: "Edge highlight"
                                    readout: Math.round(Settings.glassRim * 100) + "%"
                                    normValue: (Settings.glassRim - 0.1) / 1.3
                                    onMovedNorm: (n) => Settings.glassRim = Math.round((0.1 + n * 1.3) * 100) / 100
                                }

                                PaintSliderRow {
                                    label: "Colour dispersion"
                                    readout: Settings.glassDispersion.toFixed(2) + "x"
                                    normValue: Settings.glassDispersion / 2.0
                                    onMovedNorm: (n) => Settings.glassDispersion = Math.round(n * 2.0 * 20) / 20
                                }
                            }
                        }

                        ColumnLayout {
                            visible: settingsWin.activePage === 2
                            Layout.fillWidth: true
                            spacing: Dimens.step4

                            GroupSurface {
                                Layout.fillWidth: true

                                LiquidSwitchRow {
                                    showDivider: false
                                    title: "Show bar"
                                    subtitle: "Workspaces, clock, media status, and system tray"
                                    checked: Settings.barVisible
                                    onToggled: (v) => Settings.barVisible = v
                                }

                                Rectangle { width: parent.width; height: 1; color: ValenPalette.hairline }

                                Item {
                                    width: parent.width
                                    height: 68
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step3

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text { text: "Bar style"; color: ValenPalette.text; font.family: Type.uiFamily; font.weight: Font.DemiBold; font.pixelSize: 14 }
                                            Text { text: "Split into three floating islands or one full-width bar"; color: ValenPalette.text2; font.family: Type.uiMediumFamily; font.pixelSize: 12 }
                                        }

                                        Row {
                                            spacing: Dimens.step2
                                            ValenButton {
                                                text: "Islands"
                                                role: Settings.barLayout === "islands" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.barLayout = "islands"
                                            }
                                            ValenButton {
                                                text: "Unified"
                                                role: Settings.barLayout === "unified" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.barLayout = "unified"
                                            }
                                        }
                                    }
                                }

                                Rectangle { width: parent.width; height: 1; color: ValenPalette.hairline }

                                Item {
                                    width: parent.width
                                    height: 68
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step3

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text { text: "Bar position"; color: ValenPalette.text; font.family: Type.uiFamily; font.weight: Font.DemiBold; font.pixelSize: 14 }
                                            Text { text: "Place the bar along the top or bottom edge"; color: ValenPalette.text2; font.family: Type.uiMediumFamily; font.pixelSize: 12 }
                                        }

                                        Row {
                                            spacing: Dimens.step2
                                            ValenButton {
                                                text: "Top"
                                                role: Settings.barEdge === "top" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.barEdge = "top"
                                            }
                                            ValenButton {
                                                text: "Bottom"
                                                role: Settings.barEdge === "bottom" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.barEdge = "bottom"
                                            }
                                        }
                                    }
                                }

                                LiquidSwitchRow {
                                    title: "Show seconds"
                                    subtitle: "Display HH:MM:SS on the bar clock"
                                    checked: Settings.barShowSeconds
                                    onToggled: (v) => Settings.barShowSeconds = v
                                }

                                LiquidSwitchRow {
                                    title: "Media pill in bar"
                                    subtitle: "Show active track and cover art beside the clock"
                                    checked: Settings.barMediaBloom
                                    onToggled: (v) => Settings.barMediaBloom = v
                                }
                            }

                            GroupSurface {
                                Layout.fillWidth: true

                                LiquidSwitchRow {
                                    showDivider: false
                                    title: "Show dock"
                                    subtitle: "Bottom app launcher and open window dock"
                                    checked: Settings.dockEnabled
                                    onToggled: (v) => Settings.dockEnabled = v
                                }

                                LiquidSwitchRow {
                                    title: "Autohide dock"
                                    subtitle: "Hide the dock until the cursor reaches the bottom edge"
                                    checked: Settings.dockAutohide
                                    onToggled: (v) => Settings.dockAutohide = v
                                }

                                LiquidSwitchRow {
                                    title: "Media controls in dock"
                                    subtitle: "Include a compact now-playing strip in the dock"
                                    checked: Settings.dockMediaStrip
                                    onToggled: (v) => Settings.dockMediaStrip = v
                                }

                                Rectangle { width: parent.width; height: 1; color: ValenPalette.hairline }

                                Item {
                                    width: parent.width
                                    height: 68
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step3

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text { text: "Overview layout"; color: ValenPalette.text; font.family: Type.uiFamily; font.weight: Font.DemiBold; font.pixelSize: 14 }
                                            Text { text: "Arrange workspace TVs in a 3D arc or a grid wall"; color: ValenPalette.text2; font.family: Type.uiMediumFamily; font.pixelSize: 12 }
                                        }

                                        Row {
                                            spacing: Dimens.step2
                                            ValenButton {
                                                text: "3D Arc"
                                                role: Settings.overviewLayout === "arc" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.overviewLayout = "arc"
                                            }
                                            ValenButton {
                                                text: "TV Wall"
                                                role: Settings.overviewLayout === "wall" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.overviewLayout = "wall"
                                            }
                                        }
                                    }
                                }
                            }

                            GroupSurface {
                                Layout.fillWidth: true

                                Item {
                                    width: parent.width
                                    height: 158
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: Dimens.step4
                                        spacing: Dimens.step4

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignVCenter
                                            spacing: 6

                                            Text {
                                                text: "Notification location"
                                                color: ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 14
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                text: "Choose which corner or center edge Liquid Glass notifications pour from"
                                                color: ValenPalette.text2
                                                font.family: Type.uiMediumFamily
                                                font.pixelSize: 12
                                                wrapMode: Text.WordWrap
                                            }
                                            ValenButton {
                                                Layout.topMargin: 4
                                                text: "Send test alert"
                                                icon: "notifications_active"
                                                role: "quiet"
                                                compactHeight: 34
                                                onClicked: Quickshell.execDetached([
                                                    "notify-send",
                                                    "-a", "Valentines",
                                                    "Liquid Glass alert",
                                                    "Poured from " + Settings.notificationPosition.replace("-", " ") + "."
                                                ])
                                            }
                                        }

                                        Rectangle {
                                            Layout.preferredWidth: 232
                                            Layout.preferredHeight: 126
                                            radius: 18
                                            color: ValenPalette.surface
                                            border.width: 1
                                            border.color: ValenPalette.glassEdge

                                            GridLayout {
                                                anchors.fill: parent
                                                anchors.margins: 10
                                                columns: 3
                                                columnSpacing: 8
                                                rowSpacing: 8

                                                Repeater {
                                                    model: [
                                                        { id: "top-left",      lbl: "Top\nLeft" },
                                                        { id: "top-center",    lbl: "Top\nCenter" },
                                                        { id: "top-right",     lbl: "Top\nRight" },
                                                        { id: "bottom-left",   lbl: "Bottom\nLeft" },
                                                        { id: "bottom-center", lbl: "Bottom\nCenter" },
                                                        { id: "bottom-right",  lbl: "Bottom\nRight" }
                                                    ]

                                                    ValenTap {
                                                        id: posPad
                                                        required property var modelData
                                                        readonly property bool chosen: Settings.notificationPosition === modelData.id
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true
                                                        radius: 11
                                                        baseColor: chosen ? ValenPalette.primary : ValenPalette.fill
                                                        onClicked: Settings.notificationPosition = posPad.modelData.id

                                                        Text {
                                                            anchors.centerIn: parent
                                                            horizontalAlignment: Text.AlignHCenter
                                                            text: posPad.modelData.lbl
                                                            color: posPad.chosen ? ValenPalette.textOnPrimary : ValenPalette.text2
                                                            font.family: posPad.chosen ? Type.uiFamily : Type.uiMediumFamily
                                                            font.weight: posPad.chosen ? Font.DemiBold : Font.Medium
                                                            font.pixelSize: 10
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            visible: settingsWin.activePage === 3
                            Layout.fillWidth: true
                            spacing: Dimens.step4

                            GroupSurface {
                                Layout.fillWidth: true

                                Item {
                                    width: parent.width
                                    height: 70
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step3

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text { text: "iPod position"; color: ValenPalette.text; font.family: Type.uiFamily; font.weight: Font.DemiBold; font.pixelSize: 14 }
                                            Text { text: "Open in the middle of the screen or from the bottom-right corner"; color: ValenPalette.text2; font.family: Type.uiMediumFamily; font.pixelSize: 12 }
                                        }

                                        Row {
                                            spacing: Dimens.step2
                                            ValenButton {
                                                text: "Center"
                                                role: Settings.ipodPlacement === "center" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.ipodPlacement = "center"
                                            }
                                            ValenButton {
                                                text: "Pocket"
                                                role: Settings.ipodPlacement === "pocket" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.ipodPlacement = "pocket"
                                            }
                                        }
                                    }
                                }

                                Rectangle { width: parent.width; height: 1; color: ValenPalette.hairline }

                                Item {
                                    width: parent.width
                                    height: 70
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step3

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text { text: "iPod finish"; color: ValenPalette.text; font.family: Type.uiFamily; font.weight: Font.DemiBold; font.pixelSize: 14 }
                                            Text { text: "Shell colour for the 3D iPod body"; color: ValenPalette.text2; font.family: Type.uiMediumFamily; font.pixelSize: 12 }
                                        }

                                        Row {
                                            spacing: Dimens.step2
                                            ValenButton {
                                                text: "Obsidian"
                                                role: Settings.ipodFinish === "obsidian-pink" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.ipodFinish = "obsidian-pink"
                                            }
                                            ValenButton {
                                                text: "Aluminum"
                                                role: Settings.ipodFinish === "aluminum" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.ipodFinish = "aluminum"
                                            }
                                            ValenButton {
                                                text: "Tinted"
                                                role: Settings.ipodFinish === "tinted" ? "primary" : "quiet"
                                                compactHeight: 36
                                                onClicked: Settings.ipodFinish = "tinted"
                                            }
                                        }
                                    }
                                }

                                LiquidSwitchRow {
                                    title: "iPod LCD pixel grid"
                                    subtitle: "Subtle retro pixel texture on the iPod screen"
                                    checked: Settings.ipodLcdMesh
                                    onToggled: (v) => Settings.ipodLcdMesh = v
                                }

                                LiquidSwitchRow {
                                    title: "iPod pointer tilt"
                                    subtitle: "Tilt the 3D iPod gently toward your cursor"
                                    checked: Settings.ipodPointerTilt
                                    onToggled: (v) => Settings.ipodPointerTilt = v
                                }

                                LiquidSwitchRow {
                                    title: "Synthesizer pointer tilt"
                                    subtitle: "Tilt the VALEN-01 app launcher gently toward your cursor"
                                    checked: Settings.synthPointerTilt
                                    onToggled: (v) => Settings.synthPointerTilt = v
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Dimens.step3
                                ValenButton {
                                    text: "Open Synthesizer"
                                    icon: "piano"
                                    role: "primary"
                                    compactHeight: 40
                                    onClicked: {
                                        settingsWin.close();
                                        Runtime.toggleLauncher(settingsWin.screen);
                                    }
                                }
                                ValenButton {
                                    text: "Open iPod"
                                    icon: "play_circle"
                                    role: "quiet"
                                    compactHeight: 40
                                    onClicked: {
                                        settingsWin.close();
                                        Runtime.toggleIpod(settingsWin.screen);
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            visible: settingsWin.activePage === 4
                            Layout.fillWidth: true
                            spacing: Dimens.step4

                            GroupSurface {
                                Layout.fillWidth: true

                                LiquidSwitchRow {
                                    showDivider: false
                                    title: "Synced lyrics"
                                    subtitle: "Show synced lyrics from LRCLIB inside the music popout"
                                    checked: Settings.lyricsEnabled
                                    onToggled: (v) => Settings.lyricsEnabled = v
                                }

                                LiquidSwitchRow {
                                    title: "Cover slap animation"
                                    subtitle: "Animate album art changes in the music popout"
                                    checked: Settings.posterSlap
                                    onToggled: (v) => Settings.posterSlap = v
                                }

                                Rectangle { width: parent.width; height: 1; color: ValenPalette.hairline }

                                Item {
                                    width: parent.width
                                    height: 70
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step4

                                        Text {
                                            Layout.preferredWidth: 140
                                            text: "Your name"
                                            color: ValenPalette.text
                                            font.family: Type.uiFamily
                                            font.weight: Font.DemiBold
                                            font.pixelSize: 14
                                        }

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 42
                                            radius: 21
                                            color: ValenPalette.fill
                                            border.color: nameField.activeFocus ? ValenPalette.primary : ValenPalette.hairline
                                            border.width: 1

                                            TextInput {
                                                id: nameField
                                                anchors.fill: parent
                                                anchors.leftMargin: Dimens.step4
                                                anchors.rightMargin: Dimens.step4
                                                verticalAlignment: TextInput.AlignVCenter
                                                color: ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 14
                                                text: Settings.userName
                                                onTextEdited: if (text.trim().length > 0) Settings.userName = text.trim()
                                            }
                                        }
                                    }
                                }

                                Rectangle { width: parent.width; height: 1; color: ValenPalette.hairline }

                                Item {
                                    width: parent.width
                                    height: 70
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Dimens.step4
                                        anchors.rightMargin: Dimens.step4
                                        spacing: Dimens.step4

                                        Text {
                                            Layout.preferredWidth: 140
                                            text: "TV picture path"
                                            color: ValenPalette.text
                                            font.family: Type.uiFamily
                                            font.weight: Font.DemiBold
                                            font.pixelSize: 14
                                        }

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 42
                                            radius: 21
                                            color: ValenPalette.fill
                                            border.color: avatarField.activeFocus ? ValenPalette.primary : ValenPalette.hairline
                                            border.width: 1

                                            TextInput {
                                                id: avatarField
                                                anchors.fill: parent
                                                anchors.leftMargin: Dimens.step4
                                                anchors.rightMargin: Dimens.step4
                                                verticalAlignment: TextInput.AlignVCenter
                                                color: ValenPalette.text
                                                font.family: Type.uiMediumFamily
                                                font.pixelSize: 13
                                                text: Settings.userAvatar
                                                clip: true
                                                onTextEdited: Settings.userAvatar = text.trim()

                                                Text {
                                                    visible: avatarField.text.length === 0
                                                    text: "/home/.../avatar.png (optional)"
                                                    color: ValenPalette.text3
                                                    font: avatarField.font
                                                    anchors.verticalCenter: parent.verticalCenter
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Dimens.step3

                                ValenButton {
                                    text: "Overview"
                                    icon: "tv"
                                    role: "tonal"
                                    compactHeight: 38
                                    onClicked: { settingsWin.close(); Runtime.toggleOverview(settingsWin.screen); }
                                }
                                ValenButton {
                                    text: "Wallpapers"
                                    icon: "wallpaper"
                                    role: "tonal"
                                    compactHeight: 38
                                    onClicked: { settingsWin.close(); Runtime.toggleWallpapers(settingsWin.screen); }
                                }
                                ValenButton {
                                    text: "Shortcuts"
                                    icon: "keyboard"
                                    role: "tonal"
                                    compactHeight: 38
                                    onClicked: { settingsWin.close(); Runtime.toggleCheatsheet(settingsWin.screen); }
                                }
                                ValenButton {
                                    text: "Power"
                                    icon: "power_settings_new"
                                    role: "quiet"
                                    compactHeight: 38
                                    onClicked: { settingsWin.close(); Runtime.togglePower(settingsWin.screen); }
                                }
                            }
                        }

                        ColumnLayout {
                            visible: settingsWin.activePage === 5
                            Layout.fillWidth: true
                            spacing: Dimens.step4

                            Squircle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 204
                                reach: Dimens.radiusCard
                                fillColor: ValenPalette.surface

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: Dimens.step5
                                    spacing: Dimens.step5

                                    CrtTv {
                                        Layout.preferredWidth: 136
                                        Layout.preferredHeight: 142
                                        screenSource: settingsWin.tvPreviewUrl
                                        channelBadge: ""
                                        fallbackText: "V"
                                        sway: settingsWin.visible
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 6

                                        Text {
                                            text: "Valentines"
                                            color: ValenPalette.text
                                            font.family: Type.displayFamily
                                            font.weight: Font.DemiBold
                                            font.pixelSize: 28
                                        }

                                        Text {
                                            text: "A Wayland desktop shell built around Valen's design. Official Ryoku subshell, also runnable standalone."
                                            color: ValenPalette.text2
                                            font.family: Type.uiMediumFamily
                                            font.pixelSize: 13
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }

                                        Row {
                                            spacing: Dimens.step2
                                            Layout.topMargin: 4
                                            PenMark { kind: "dash"; width: 12; height: 12; anchors.verticalCenter: parent.verticalCenter }
                                            Text {
                                                text: "Made by dodo986 · Ryoku team"
                                                color: ValenPalette.text
                                                font.family: Type.uiFamily
                                                font.weight: Font.DemiBold
                                                font.pixelSize: 12
                                            }
                                        }
                                        Row {
                                            spacing: Dimens.step2
                                            PenMark { kind: "dash"; width: 12; height: 12; anchors.verticalCenter: parent.verticalCenter }
                                            Text {
                                                text: "Version 2.1.2 · GPL-3.0-only · " + WmBridge.provider + (Runtime.isRyoku ? " (Ryoku)" : " (Standalone)")
                                                color: ValenPalette.text3
                                                font.family: Type.uiMediumFamily
                                                font.pixelSize: 12
                                            }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Dimens.step4

                                ValenTap {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 232
                                    radius: Dimens.radiusCard
                                    baseColor: ValenPalette.surface
                                    onClicked: Quickshell.execDetached(["xdg-open", "https://github.com/dodo986/valen"])

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: Dimens.step5
                                        spacing: 10

                                        Item { Layout.fillHeight: true }

                                        Rectangle {
                                            Layout.alignment: Qt.AlignHCenter
                                            width: 78
                                            height: 78
                                            radius: 39
                                            color: ValenPalette.withAlpha(ValenPalette.primary, 0.16)
                                            border.width: 1.5
                                            border.color: ValenPalette.withAlpha(ValenPalette.primary, 0.45)

                                            ValenTag {
                                                anchors.centerIn: parent
                                                width: 44
                                                height: 48
                                                initialOnly: true
                                                animate: false
                                                clickable: false
                                                ink: ValenPalette.primary
                                            }
                                        }

                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "Valen"
                                            color: ValenPalette.text
                                            font.family: Type.displayFamily
                                            font.weight: Font.DemiBold
                                            font.pixelSize: 20
                                        }

                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "Music player"
                                            color: ValenPalette.text2
                                            font.family: Type.uiMediumFamily
                                            font.pixelSize: 12
                                        }

                                        Item { Layout.fillHeight: true }

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 36
                                            radius: 18
                                            color: ValenPalette.fill

                                            Row {
                                                anchors.centerIn: parent
                                                spacing: 6
                                                MaterialIcon { icon: "open_in_new"; size: 14; color: ValenPalette.primary; anchors.verticalCenter: parent.verticalCenter }
                                                Text {
                                                    text: "GitHub · dodo986/valen"
                                                    color: ValenPalette.text
                                                    font.family: Type.uiFamily
                                                    font.weight: Font.DemiBold
                                                    font.pixelSize: 12
                                                    anchors.verticalCenter: parent.verticalCenter
                                                }
                                            }
                                        }
                                    }
                                }

                                ValenTap {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 232
                                    radius: Dimens.radiusCard
                                    baseColor: ValenPalette.surface
                                    onClicked: Quickshell.execDetached(["xdg-open", "https://github.com/Ryoku-dev/ryoku"])

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: Dimens.step5
                                        spacing: 10

                                        Item { Layout.fillHeight: true }

                                        Rectangle {
                                            Layout.alignment: Qt.AlignHCenter
                                            width: 78
                                            height: 78
                                            radius: 24
                                            color: ValenPalette.withAlpha(ValenPalette.primary, 0.14)
                                            border.width: 1.5
                                            border.color: ValenPalette.withAlpha(ValenPalette.primary, 0.42)

                                            Text {
                                                anchors.centerIn: parent
                                                text: "力"
                                                color: ValenPalette.primary
                                                font.pixelSize: 44
                                                font.weight: Font.Black
                                            }
                                        }

                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "Ryoku"
                                            color: ValenPalette.text
                                            font.family: Type.displayFamily
                                            font.weight: Font.DemiBold
                                            font.pixelSize: 20
                                        }

                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "Wayland desktop"
                                            color: ValenPalette.text2
                                            font.family: Type.uiMediumFamily
                                            font.pixelSize: 12
                                        }

                                        Item { Layout.fillHeight: true }

                                        Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 36
                                            radius: 18
                                            color: ValenPalette.fill

                                            Row {
                                                anchors.centerIn: parent
                                                spacing: 6
                                                MaterialIcon { icon: "open_in_new"; size: 14; color: ValenPalette.primary; anchors.verticalCenter: parent.verticalCenter }
                                                Text {
                                                    text: "GitHub · Ryoku-dev/ryoku"
                                                    color: ValenPalette.text
                                                    font.family: Type.uiFamily
                                                    font.weight: Font.DemiBold
                                                    font.pixelSize: 12
                                                    anchors.verticalCenter: parent.verticalCenter
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
