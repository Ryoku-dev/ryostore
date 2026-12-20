/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../../theme"
import "../../primitives"
import "../../services"

ClippingRectangle {
    id: screen

    property bool holdLocked: false
    property bool landscapeMode: false
    property real backlight: 1.0
    property string currentPage: "home"
    property int selectedIndex: 0
    property bool skippedBack: false
    readonly property bool aeroGlass: Settings.glassBlur && !Motion.reducedMotion

    signal closeRequested()
    signal toggleLandscapeRequested()
    signal appLaunched()

    width: 432
    height: 378
    radius: 24
    color: ValenPalette.background

    property real _pageOffset: 0.0
    property real _volHudAlpha: 0.0

    NumberAnimation {
        id: pageSlideAnim
        target: screen
        property: "_pageOffset"
        to: 0.0
        duration: 280
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.curveEnter
    }

    Timer {
        id: volHudFade
        interval: 1200
        onTriggered: screen._volHudAlpha = 0.0
    }
    Behavior on _volHudAlpha { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    property string _clockText: ""
    function _tickClock() {
        var d = new Date();
        var hh = d.getHours(), mm = d.getMinutes();
        _clockText = (hh < 10 ? "0" + hh : hh) + ":" + (mm < 10 ? "0" + mm : mm);
    }
    Timer {
        interval: 15000
        running: screen.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: screen._tickClock()
    }

    readonly property var homeItems: [
        { id: "nowplaying", label: "Now Playing", icon: "music_note", count: MediaService.hasPlayer ? 1 : 0 },
        { id: "windows", label: "Open Windows", icon: "select_window_2", count: WmBridge.windows ? WmBridge.windows.length : 0 },
        { id: "actions", label: "Quick Actions", icon: "bolt", count: shellActions.length },
        { id: "settings", label: "Settings", icon: "tune", count: 0 }
    ]

    readonly property var shellActions: [
        { kind: "action", id: "open-valen", title: "Open Valen", subtitle: "Launch Valen music player", icon: "music_note", run: function() { Quickshell.execDetached(["sh", "-c", "valen || true"]); } },
        { kind: "action", id: "settings", title: "Valentines Settings", subtitle: "CRT Studio, Glass Lab & themes", icon: "tune", run: function() { Runtime.openSettings(Runtime.targetScreen); } },
        { kind: "action", id: "wallpapers", title: "Wallpaper Picker", subtitle: "Pasted posters & Matugen", icon: "wallpaper", run: function() { Runtime.toggleWallpapers(Runtime.targetScreen); } },
        { kind: "action", id: "overview", title: "Workspaces Overview", subtitle: "3D CRT TV workspace wall", icon: "grid_view", run: function() { Runtime.toggleOverview(Runtime.targetScreen); } },
        { kind: "action", id: "control", title: "Control Center", subtitle: "Quick toggles & sliders", icon: "dashboard", run: function() { Runtime.toggleControlCenter(Runtime.targetScreen); } },
        { kind: "action", id: "cheatsheet", title: "Keyboard Shortcuts", subtitle: "Taped notebook keys page", icon: "keyboard", run: function() { Runtime.toggleCheatsheet(Runtime.targetScreen); } },
        { kind: "action", id: "color", title: "Cycle Colour Mode", subtitle: "Black & Pink · Matugen · Cover", icon: "palette", run: function() {
            if (Settings.colorMode === "black-pink") Settings.colorMode = "matugen";
            else if (Settings.colorMode === "matugen") Settings.colorMode = "cover";
            else Settings.colorMode = "black-pink";
        } },
        { kind: "action", id: "power", title: "Power Menu", subtitle: "Lock, suspend, reboot, shut down", icon: "power_settings_new", run: function() { Runtime.togglePower(Runtime.targetScreen); } },
        { kind: "action", id: "lock", title: "Lock Screen", subtitle: "Lock this session now", icon: "lock", run: function() { PowerService.runSessionAction("lock"); } }
    ]

    readonly property var results: {
        var out = [];
        if (currentPage === "windows") {
            var wins = WmBridge.windows || [];
            for (var w = 0; w < wins.length; ++w) {
                var win = wins[w];
                var wt = String(win.title || "");
                var wa = String(win.appId || "");
                out.push({
                    kind: "window",
                    title: wt.length > 0 ? wt : wa,
                    subtitle: "Workspace " + String(win.workspaceId || "?") + " · " + wa,
                    icon: wa,
                    windowId: win.id,
                    focused: !!win.focused,
                    isMaterial: false
                });
            }
        } else if (currentPage === "actions") {
            for (var c = 0; c < shellActions.length; ++c) {
                var act = shellActions[c];
                out.push({
                    kind: "action",
                    title: act.title,
                    subtitle: act.subtitle,
                    icon: act.icon,
                    run: act.run,
                    isMaterial: true
                });
            }
        }
        return out.slice(0, 40);
    }

    readonly property int activeCount: currentPage === "home" ? homeItems.length : results.length

    readonly property string headerTitle: {
        if (currentPage === "home") return "Valentines";
        if (currentPage === "windows") return "Open Windows";
        if (currentPage === "nowplaying") return "Now Playing";
        if (currentPage === "actions") return "Quick Actions";
        return "Valentines";
    }

    function reset() {
        currentPage = "home";
        selectedIndex = 0;
        _pageOffset = 0;
    }

    function focusInput() {
        keyCatcher.forceActiveFocus();
    }

    function pushPage(pageId) {
        if (currentPage === pageId) return;
        currentPage = pageId;
        selectedIndex = 0;
        if (!Motion.reducedMotion) {
            _pageOffset = 72;
            pageSlideAnim.restart();
        }
    }

    function popOrClose() {
        if (currentPage !== "home") {
            currentPage = "home";
            selectedIndex = 0;
            if (!Motion.reducedMotion) {
                _pageOffset = -72;
                pageSlideAnim.restart();
            }
            return;
        }
        closeRequested();
    }

    function stepSelection(delta) {
        if (currentPage === "nowplaying") {
            AudioService.stepVolume(delta > 0 ? 0.05 : -0.05);
            _volHudAlpha = 1.0;
            volHudFade.restart();
            return;
        }
        var count = activeCount;
        if (count <= 0) return;
        selectedIndex = (selectedIndex + delta + count) % count;
        if (currentPage === "windows" || currentPage === "actions") {
            subList.positionViewAtIndex(selectedIndex, ListView.Contain);
        }
    }

    function activateCurrent() {
        if (currentPage === "home") {
            var h = homeItems[selectedIndex];
            if (!h) return;
            if (h.id === "settings") { closeRequested(); Runtime.openSettings(Runtime.targetScreen); }
            else pushPage(h.id);
            return;
        }
        if (currentPage === "nowplaying") {
            if (MediaService.hasPlayer) MediaService.togglePlaying();
            else {
                closeRequested();
                Quickshell.execDetached(["sh", "-c", "valen || true"]);
            }
            return;
        }
        var item = results[selectedIndex];
        if (!item) return;
        if (item.kind === "window") {
            WmBridge.focusWindow(item.windowId);
            appLaunched();
            closeRequested();
        } else if (item.kind === "action" && typeof item.run === "function") {
            closeRequested();
            item.run();
        }
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: screen.popOrClose()
        Keys.onUpPressed: screen.stepSelection(-1)
        Keys.onDownPressed: screen.stepSelection(1)
        Keys.onLeftPressed: screen.popOrClose()
        Keys.onRightPressed: screen.activateCurrent()
        Keys.onReturnPressed: screen.activateCurrent()
        Keys.onEnterPressed: screen.activateCurrent()
        Keys.onSpacePressed: MediaService.togglePlaying()
    }

    AmbientWash {
        anchors.fill: parent
        lit: MediaService.playing || screen.visible
        strength: (screen.aeroGlass ? 0.56 : 0.72) * Settings.washStrength
        pourOrigin: Qt.point(0.75, 0.28)
    }

    Canvas {
        id: aeroAuroraCanvas
        anchors.fill: parent
        visible: screen.aeroGlass
        property color pri: ValenPalette.primary
        property color cont: ValenPalette.container
        property color flr: ValenPalette.washFloor
        property color hi: ValenPalette.washHigh

        onPriChanged: requestPaint()
        onContChanged: requestPaint()
        onFlrChanged: requestPaint()
        onHiChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (width < 10 || height < 10) return;

            var pr = Math.round(pri.r * 255), pg = Math.round(pri.g * 255), pb = Math.round(pri.b * 255);
            var cr = Math.round(cont.r * 255), cg = Math.round(cont.g * 255), cb = Math.round(cont.b * 255);

            var bg = ctx.createLinearGradient(0, 0, width * 0.35, height);
            bg.addColorStop(0.0, "rgba(" + cr + "," + cg + "," + cb + ",0.58)");
            bg.addColorStop(0.46, "rgba(" + Math.round(flr.r * 255) + "," + Math.round(flr.g * 255) + "," + Math.round(flr.b * 255) + ",0.72)");
            bg.addColorStop(1.0, "rgba(4,6,12,0.88)");
            ctx.fillStyle = bg;
            ctx.fillRect(0, 0, width, height);

            ctx.beginPath();
            ctx.moveTo(-20, height * 0.72);
            ctx.bezierCurveTo(width * 0.28, height * 0.38, width * 0.68, height * 0.86, width + 20, height * 0.24);
            ctx.lineTo(width + 20, height * 0.56);
            ctx.bezierCurveTo(width * 0.64, height * 1.04, width * 0.30, height * 0.58, -20, height * 0.92);
            ctx.closePath();
            var rib1 = ctx.createLinearGradient(0, height * 0.2, width, height * 0.9);
            rib1.addColorStop(0.0, "rgba(" + pr + "," + pg + "," + pb + ",0.22)");
            rib1.addColorStop(0.5, "rgba(255,255,255,0.12)");
            rib1.addColorStop(1.0, "rgba(" + pr + "," + pg + "," + pb + ",0.06)");
            ctx.fillStyle = rib1;
            ctx.fill();

            ctx.beginPath();
            ctx.moveTo(-20, height * 0.72);
            ctx.bezierCurveTo(width * 0.28, height * 0.38, width * 0.68, height * 0.86, width + 20, height * 0.24);
            ctx.strokeStyle = "rgba(255,255,255,0.22)";
            ctx.lineWidth = 1.4;
            ctx.stroke();

            ctx.beginPath();
            ctx.moveTo(-20, height * 0.38);
            ctx.bezierCurveTo(width * 0.34, height * 0.14, width * 0.62, height * 0.54, width + 20, height * 0.10);
            ctx.lineTo(width + 20, height * 0.26);
            ctx.bezierCurveTo(width * 0.60, height * 0.68, width * 0.32, height * 0.28, -20, height * 0.52);
            ctx.closePath();
            var rib2 = ctx.createLinearGradient(0, 0, width, height * 0.6);
            rib2.addColorStop(0.0, "rgba(255,255,255,0.11)");
            rib2.addColorStop(0.6, "rgba(" + pr + "," + pg + "," + pb + ",0.16)");
            rib2.addColorStop(1.0, "rgba(255,255,255,0.03)");
            ctx.fillStyle = rib2;
            ctx.fill();

            var orbs = [
                { x: width * 0.82, y: height * 0.28, r: 44, a: 0.14 },
                { x: width * 0.72, y: height * 0.68, r: 62, a: 0.10 }
            ];
            for (var i = 0; i < orbs.length; ++i) {
                var o = orbs[i];
                var rg = ctx.createRadialGradient(o.x, o.y, 0, o.x, o.y, o.r);
                rg.addColorStop(0.0, "rgba(" + pr + "," + pg + "," + pb + "," + o.a + ")");
                rg.addColorStop(0.75, "rgba(255,255,255," + (o.a * 0.45) + ")");
                rg.addColorStop(1.0, "rgba(255,255,255,0)");
                ctx.fillStyle = rg;
                ctx.beginPath();
                ctx.arc(o.x, o.y, o.r, 0, Math.PI * 2);
                ctx.fill();
            }
        }
    }

    WallGrain {
        anchors.fill: parent
        strength: (screen.aeroGlass ? 0.24 : 0.55) * Settings.grainStrength
    }

    Item {
        id: osContent
        anchors.fill: parent
        opacity: screen.backlight

        Rectangle {
            id: statusBar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: screen.aeroGlass ? 38 : 36
            color: screen.aeroGlass ? "transparent" : "#55000000"

            AeroGelChrome {
                anchors.fill: parent
                visible: screen.aeroGlass
                radius: 0
                horizonSplit: true
                tintTop: ValenPalette.withAlpha(ValenPalette.container, 0.88)
                tintBottom: "#CC070910"
                bounceTint: ValenPalette.withAlpha(ValenPalette.primary, 0.34)
                borderColor: "#38FFFFFF"
                borderWidth: 0
                glossOpacity: 0.44
                innerBevelAlpha: 0.22
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Item {
                    visible: screen.aeroGlass
                    width: 17; height: 17
                    Layout.alignment: Qt.AlignVCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: 8.5
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Qt.lighter(ValenPalette.primary, 1.35) }
                            GradientStop { position: 0.52; color: ValenPalette.primary }
                            GradientStop { position: 1.0; color: ValenPalette.container }
                        }
                        border.width: 1
                        border.color: "#88FFFFFF"
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 2
                        width: 11; height: 6; radius: 3
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#CCFFFFFF" }
                            GradientStop { position: 1.0; color: "#15FFFFFF" }
                        }
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: 4; height: 4; radius: 2
                        color: "#DDFFFFFF"
                    }
                }

                Text {
                    text: screen.headerTitle
                    color: ValenPalette.text
                    font.family: Type.displayFamily
                    font.weight: Font.DemiBold
                    font.pixelSize: 15
                    font.letterSpacing: Type.tracking(15, -0.02)
                }

                Item { Layout.fillWidth: true }

                Item {
                    Layout.alignment: Qt.AlignVCenter
                    implicitWidth: statusCluster.implicitWidth + (screen.aeroGlass ? 16 : 0)
                    implicitHeight: 24

                    AeroGelChrome {
                        anchors.fill: parent
                        visible: screen.aeroGlass
                        radius: 12
                        horizonSplit: true
                        tintTop: "#55121622"
                        tintBottom: "#8505070B"
                        borderColor: "#40FFFFFF"
                        glossOpacity: 0.30
                        innerBevelAlpha: 0.18
                    }

                    RowLayout {
                        id: statusCluster
                        anchors.centerIn: parent
                        spacing: 7

                        PlayingBars {
                            visible: MediaService.playing
                            playing: MediaService.playing
                            barMaxHeight: 11
                        }

                        MaterialIcon {
                            visible: screen.holdLocked
                            icon: "lock"
                            size: 14
                            color: ValenPalette.danger
                        }

                        Text {
                            text: screen._clockText
                            color: screen.aeroGlass ? ValenPalette.text : ValenPalette.text2
                            font.family: Type.uiFamily
                            font.weight: Font.DemiBold
                            font.pixelSize: 12
                            font.features: Type.tabularFeatures
                        }

                        MaterialIcon {
                            visible: PowerService.hasBattery
                            icon: PowerService.batteryIcon
                            size: 15
                            color: PowerService.charging ? ValenPalette.success : ValenPalette.text2
                        }
                    }
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: screen.aeroGlass ? ValenPalette.withAlpha(ValenPalette.primary, 0.55) : ValenPalette.hairline
            }
        }

        Item {
            id: viewport
            anchors.top: statusBar.bottom
            anchors.topMargin: 6
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            clip: true

            Item {
                anchors.fill: parent
                transform: Translate { x: screen._pageOffset }

                RowLayout {
                    visible: screen.currentPage === "home"
                    anchors.fill: parent
                    spacing: 0

                    Item {
                        Layout.fillHeight: true
                        Layout.preferredWidth: parent.width * 0.52

                        Column {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 10
                            anchors.rightMargin: 8
                            spacing: 6

                            Repeater {
                                model: screen.homeItems
                                delegate: ValenTap {
                                    id: hRow
                                    required property var modelData
                                    required property int index
                                    readonly property bool sel: index === screen.selectedIndex

                                    width: parent.width
                                    height: 44
                                    radius: 11
                                    showHighlight: !sel
                                    onClicked: {
                                        screen.selectedIndex = index;
                                        screen.activateCurrent();
                                    }

                                    HoverHandler {
                                        onHoveredChanged: if (hovered) screen.selectedIndex = hRow.index
                                    }

                                    MarkerSwipe {
                                        anchors.fill: parent
                                        visible: hRow.sel && !screen.aeroGlass
                                        progress: hRow.sel ? 1.0 : 0.0
                                    }

                                    AeroGelChrome {
                                        anchors.fill: parent
                                        visible: hRow.sel && screen.aeroGlass
                                        radius: 11
                                        horizonSplit: true
                                        tintTop: ValenPalette.withAlpha(ValenPalette.container, 0.88)
                                        tintBottom: Qt.darker(ValenPalette.container, 1.35)
                                        bounceTint: ValenPalette.withAlpha(ValenPalette.primary, 0.45)
                                        borderColor: ValenPalette.withAlpha(ValenPalette.primary, 0.90)
                                        glossOpacity: 0.46
                                        innerBevelAlpha: 0.45
                                    }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 8
                                        spacing: 8

                                        MaterialIcon {
                                            icon: hRow.modelData.icon
                                            size: 17
                                            filled: hRow.sel
                                            color: hRow.sel ? ValenPalette.primary : ValenPalette.text2
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: hRow.modelData.label
                                            color: hRow.sel ? ValenPalette.textOnContainer : ValenPalette.text
                                            font.family: Type.uiFamily
                                            font.weight: Font.DemiBold
                                            font.pixelSize: 13
                                            elide: Text.ElideRight
                                        }

                                        MaterialIcon {
                                            icon: "chevron_right"
                                            size: 15
                                            color: hRow.sel ? ValenPalette.primary : ValenPalette.text3
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        Layout.topMargin: 8
                        Layout.bottomMargin: 12
                        color: ValenPalette.hairline
                    }

                    Item {
                        Layout.fillHeight: true
                        Layout.fillWidth: true
                        Layout.topMargin: screen.aeroGlass ? 4 : 0
                        Layout.bottomMargin: screen.aeroGlass ? 10 : 0
                        Layout.leftMargin: screen.aeroGlass ? 6 : 0
                        Layout.rightMargin: screen.aeroGlass ? 10 : 0
                        clip: true

                        AeroGelChrome {
                            anchors.fill: parent
                            visible: screen.aeroGlass
                            radius: 16
                            horizonSplit: false
                            tintTop: "#70141926"
                            tintBottom: "#9A06080E"
                            bounceTint: ValenPalette.withAlpha(ValenPalette.primary, 0.18)
                            borderColor: "#42FFFFFF"
                            glossOpacity: 0.24
                            innerBevelAlpha: 0.28
                        }

                        readonly property string previewId: {
                            var it = screen.homeItems[screen.selectedIndex];
                            return it ? it.id : "nowplaying";
                        }

                        Column {
                            visible: parent.previewId === "nowplaying"
                            anchors.centerIn: parent
                            spacing: 10
                            width: parent.width - 20

                            Item {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 132
                                height: 132

                                PastedPoster {
                                    anchors.fill: parent
                                    visible: MediaService.hasPlayer && String(MediaService.artUrl).length > 0
                                    source: MediaService.artUrl
                                    seedKey: MediaService.trackKey
                                    reach: 18
                                    taped: true
                                    paused: !MediaService.playing
                                }

                                CrtTv {
                                    anchors.centerIn: parent
                                    visible: !MediaService.hasPlayer || String(MediaService.artUrl).length === 0
                                    implicitWidth: 126
                                    cabinetTint: ValenPalette.primary
                                    channelBadge: ""
                                    fallbackText: "V"
                                    sway: true
                                    interactive: false
                                    tubeFlashOnMount: true
                                }
                            }

                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: MediaService.hasPlayer ? (MediaService.title || MediaService.playerName) : "Nothing playing"
                                color: ValenPalette.text
                                font.family: Type.displayFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 14
                                elide: Text.ElideRight
                            }

                            Text {
                                visible: MediaService.hasPlayer && MediaService.artist.length > 0
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: MediaService.artist
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                        }

                        Item {
                            visible: parent.previewId === "windows"
                            anchors.fill: parent
                            anchors.margins: 14

                            AeroGelChrome {
                                visible: screen.aeroGlass
                                anchors.centerIn: parent
                                width: Math.min(parent.width, 152)
                                height: 144
                                radius: 13
                                horizonSplit: false
                                tintTop: "#68182032"
                                tintBottom: "#A0070910"
                                borderColor: ValenPalette.withAlpha(ValenPalette.primary, 0.65)
                                glossOpacity: 0.30

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.margins: 1
                                    height: 22
                                    radius: 11
                                    color: ValenPalette.withAlpha(ValenPalette.container, 0.55)
                                    Row {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.rightMargin: 8
                                        spacing: 4
                                        Rectangle { width: 7; height: 7; radius: 3.5; color: "#90FFFFFF" }
                                        Rectangle { width: 7; height: 7; radius: 3.5; color: "#90FFFFFF" }
                                        Rectangle { width: 7; height: 7; radius: 3.5; color: ValenPalette.primary }
                                    }
                                }
                            }

                            Column {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: screen.aeroGlass ? 8 : 0
                                spacing: 6
                                width: parent.width - 12

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: String(WmBridge.windows ? WmBridge.windows.length : 0)
                                    color: ValenPalette.primary
                                    font.family: Type.displayFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 44
                                    font.features: Type.tabularFeatures
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "Open windows"
                                    color: ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 13
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: parent.width
                                    horizontalAlignment: Text.AlignHCenter
                                    text: WmBridge.activeWindowAppId.length > 0 ? ("Active: " + WmBridge.activeWindowAppId) : WmBridge.provider
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        Column {
                            visible: parent.previewId === "actions"
                            anchors.centerIn: parent
                            spacing: 12
                            width: parent.width - 20

                            ValenTag {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 124
                                height: 92
                                initialOnly: false
                                clickable: false
                                animate: false
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Settings.colorMode === "matugen" ? "Matugen Wall" : (Settings.colorMode === "cover" ? "Cover Tint" : "Black & Pink")
                                color: ValenPalette.primary
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 12
                            }
                        }

                        Column {
                            visible: parent.previewId === "settings"
                            anchors.centerIn: parent
                            spacing: 8
                            width: parent.width - 16

                            CrtTv {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 126
                                height: 131
                                screenSource: MediaService.artUrl
                                fallbackText: "V"
                                sway: true
                                interactive: false
                                tubeFlashOnMount: true
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "CRT Studio"
                                color: ValenPalette.text
                                font.family: Type.displayFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 13
                            }
                        }
                    }
                }

                ColumnLayout {
                    visible: screen.currentPage === "windows" || screen.currentPage === "actions"
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    anchors.topMargin: 4
                    anchors.bottomMargin: 8
                    spacing: 6

                    ListView {
                        id: subList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 3
                        model: screen.results

                        delegate: ValenTap {
                            id: rRow
                            required property var modelData
                            required property int index
                            readonly property bool sel: index === screen.selectedIndex

                            width: subList.width
                            height: 46
                            radius: 12
                            showHighlight: !sel
                            onClicked: {
                                screen.selectedIndex = index;
                                screen.activateCurrent();
                            }
                            onMiddleClicked: {
                                if (modelData.kind === "window") WmBridge.closeWindow(modelData.windowId);
                            }

                            HoverHandler {
                                onHoveredChanged: if (hovered) screen.selectedIndex = rRow.index
                            }

                            MarkerSwipe {
                                anchors.fill: parent
                                visible: rRow.sel && !screen.aeroGlass
                                progress: rRow.sel ? 1.0 : 0.0
                            }

                            AeroGelChrome {
                                anchors.fill: parent
                                visible: rRow.sel && screen.aeroGlass
                                radius: 12
                                horizonSplit: true
                                tintTop: ValenPalette.withAlpha(ValenPalette.container, 0.88)
                                tintBottom: Qt.darker(ValenPalette.container, 1.35)
                                bounceTint: ValenPalette.withAlpha(ValenPalette.primary, 0.45)
                                borderColor: ValenPalette.withAlpha(ValenPalette.primary, 0.90)
                                glossOpacity: 0.44
                                innerBevelAlpha: 0.42
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 10
                                spacing: 9

                                Squircle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 32
                                    reach: 9
                                    fillColor: screen.aeroGlass ? "#880E121B" : ValenPalette.fill
                                    borderColor: screen.aeroGlass ? "#45FFFFFF" : "transparent"
                                    borderWidth: screen.aeroGlass ? 1 : 0

                                    IconImage {
                                        id: rIco
                                        anchors.centerIn: parent
                                        width: 22; height: 22
                                        visible: !rRow.modelData.isMaterial && source !== ""
                                        source: (!rRow.modelData.isMaterial && rRow.modelData.icon)
                                            ? Quickshell.iconPath(rRow.modelData.icon, true) : ""
                                    }
                                    MaterialIcon {
                                        anchors.centerIn: parent
                                        visible: rRow.modelData.isMaterial || rIco.source === ""
                                        icon: rRow.modelData.isMaterial ? rRow.modelData.icon : "select_window_2"
                                        size: 16
                                        color: rRow.sel ? ValenPalette.primary : ValenPalette.text2
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    Text {
                                        Layout.fillWidth: true
                                        text: rRow.modelData.title
                                        color: rRow.sel ? ValenPalette.textOnContainer : ValenPalette.text
                                        font.family: Type.uiFamily
                                        font.weight: Font.DemiBold
                                        font.pixelSize: 13
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        visible: rRow.modelData.subtitle.length > 0
                                        Layout.fillWidth: true
                                        text: rRow.modelData.subtitle
                                        color: rRow.sel ? ValenPalette.withAlpha(ValenPalette.textOnContainer, 0.78) : ValenPalette.text2
                                        font.family: Type.uiMediumFamily
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                    }
                                }

                                MaterialIcon {
                                    visible: rRow.sel
                                    icon: "subdirectory_arrow_left"
                                    size: 15
                                    color: ValenPalette.primary
                                }
                            }
                        }

                        Column {
                            visible: screen.results.length === 0
                            anchors.centerIn: parent
                            spacing: 4
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "No open windows"
                                color: ValenPalette.text
                                font.family: Type.displayFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 16
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Press Menu to return."
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.pixelSize: 12
                            }
                        }
                    }
                }

                Item {
                    visible: screen.currentPage === "nowplaying"
                    anchors.fill: parent
                    anchors.margins: 16

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 16

                            Item {
                                Layout.preferredWidth: 146
                                Layout.preferredHeight: 146
                                Layout.alignment: Qt.AlignVCenter

                                PastedPoster {
                                    anchors.fill: parent
                                    visible: MediaService.hasPlayer && String(MediaService.artUrl).length > 0
                                    source: MediaService.artUrl
                                    seedKey: MediaService.trackKey
                                    reach: 20
                                    taped: true
                                    paused: !MediaService.playing
                                    back: screen.skippedBack
                                }

                                CrtTv {
                                    anchors.centerIn: parent
                                    visible: !MediaService.hasPlayer || String(MediaService.artUrl).length === 0
                                    implicitWidth: 136
                                    cabinetTint: ValenPalette.primary
                                    channelBadge: ""
                                    fallbackText: "V"
                                    sway: MediaService.playing
                                    interactive: true
                                    tubeFlashOnMount: true
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                spacing: 5

                                Text {
                                    text: MediaService.hasPlayer ? ("Playing from " + MediaService.playerName) : "Idle"
                                    color: ValenPalette.primary
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 11
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: MediaService.hasPlayer ? (MediaService.title || "Untitled") : "No active player"
                                    color: ValenPalette.text
                                    font.family: Type.displayFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 19
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: MediaService.artist || "Press center to open Valen"
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 13
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "Spin Click Wheel for volume"
                                    color: ValenPalette.text3
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 11
                                    Layout.topMargin: 6
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            PaintRail {
                                Layout.fillWidth: true
                                value: MediaService.progress
                                interactive: MediaService.canSeek && MediaService.length > 0
                                backdropColor: ValenPalette.background
                                onCommitted: (f) => MediaService.seekFraction(f)
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: MediaService.formatTime(MediaService.position)
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 11
                                    font.features: Type.tabularFeatures
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: MediaService.length > 0
                                        ? ("-" + MediaService.formatTime(Math.max(0, MediaService.length - MediaService.position)))
                                        : "--:--"
                                    color: ValenPalette.text2
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 11
                                    font.features: Type.tabularFeatures
                                }
                            }
                        }
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        width: 220
                        height: 32
                        radius: 16
                        color: screen.aeroGlass ? "transparent" : "#E8100E14"
                        border.width: screen.aeroGlass ? 0 : 1
                        border.color: ValenPalette.withAlpha(ValenPalette.primary, 0.55)
                        opacity: screen._volHudAlpha
                        visible: opacity > 0.02

                        AeroGelChrome {
                            anchors.fill: parent
                            visible: screen.aeroGlass
                            radius: 16
                            horizonSplit: true
                            tintTop: "#AA151B28"
                            tintBottom: "#DC070910"
                            borderColor: ValenPalette.withAlpha(ValenPalette.primary, 0.72)
                            glossOpacity: 0.42
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8
                            MaterialIcon { icon: AudioService.volumeIcon; size: 16; color: ValenPalette.primary }
                            Rectangle {
                                Layout.fillWidth: true
                                height: 5; radius: 2.5
                                color: ValenPalette.fillStrong
                                Rectangle {
                                    width: parent.width * Math.min(1, AudioService.volume)
                                    height: parent.height; radius: 2.5
                                    color: ValenPalette.primary
                                }
                            }
                            Text {
                                text: Math.round(AudioService.volume * 100) + "%"
                                color: ValenPalette.text
                                font.family: Type.uiFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 11
                                font.features: Type.tabularFeatures
                            }
                        }
                    }
                }
            }
        }
    }

    Canvas {
        anchors.fill: parent
        visible: Settings.ipodLcdMesh && !Motion.reducedMotion
        opacity: 0.14
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = "rgba(0,0,0,0.45)";
            for (var y = 0; y < height; y += 3) {
                ctx.fillRect(0, y, width, 1);
            }
            ctx.fillStyle = "rgba(255,255,255,0.08)";
            for (var x = 0; x < width; x += 6) {
                ctx.fillRect(x, 0, 1, height);
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: screen.radius
        color: "transparent"
        border.width: screen.aeroGlass ? 1.5 : 3
        border.color: screen.aeroGlass ? "#45FFFFFF" : "#44000000"
    }

    Canvas {
        anchors.fill: parent
        visible: screen.aeroGlass
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.save();
            ctx.beginPath();
            ctx.moveTo(0, 0);
            ctx.lineTo(width, 0);
            ctx.lineTo(width, height * 0.22);
            ctx.quadraticCurveTo(width * 0.42, height * 0.44, 0, height * 0.34);
            ctx.closePath();
            var g = ctx.createLinearGradient(0, 0, width * 0.65, height * 0.42);
            g.addColorStop(0.0, "rgba(255,255,255,0.16)");
            g.addColorStop(0.65, "rgba(255,255,255,0.04)");
            g.addColorStop(1.0, "rgba(255,255,255,0.0)");
            ctx.fillStyle = g;
            ctx.fill();
            ctx.restore();
        }
    }

    Rectangle {
        visible: !screen.aeroGlass
        width: parent.width * 1.9
        height: 110
        x: parent.width * 0.5 - width * 0.5
        y: parent.height * 0.14 - height * 0.5
        rotation: -20
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#00FFFFFF" }
            GradientStop { position: 0.5; color: "#15FFFFFF" }
            GradientStop { position: 1.0; color: "#00FFFFFF" }
        }
    }
}
