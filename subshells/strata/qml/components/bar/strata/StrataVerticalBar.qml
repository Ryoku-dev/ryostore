import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../shared"

// Dedicated vertical PanelWindow (Left or Right). Static anchors & unset implicitHeight
// guarantee full-height wlr-layer-shell stretching with zero stale-geometry bugs.
PanelWindow {
    id: win
    required property var screenModel
    required property var controller
    required property var style
    required property var config
    required property string barEdge // "left" | "right"

    readonly property bool isRight: barEdge === "right"
    readonly property int railPad: config.floating ? 8 : 0
    readonly property int railW: 52
    readonly property int trayW: 396
    readonly property bool trayVisible: trayCard.trayVisible
    readonly property bool peekWanted: config.showMediaPeek && !controller.trayOpen && Boolean(Ryoku.Media?.present) && (medArea.containsMouse || mediaPeek.hovered)
    readonly property bool peekVisible: mediaPeek.visible
    readonly property bool railRevealed: !config.autoHide || trayVisible || controller.settingsOpen || edgeHover.hovered || railHover.hovered || trayCard.hovered || mediaPeek.hovered

    screen: screenModel
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: !win.isRight
        right: win.isRight
    }

    exclusiveZone: config.autoHide ? 0 : (railW + railPad)
    implicitWidth: railPad + railW + 10 + trayW + 14
    // implicitHeight intentionally UNSET so Wayland stretches to 100% of screen height!
    WlrLayershell.namespace: "strata-rail"
    WlrLayershell.keyboardFocus: controller.trayOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    mask: Region {
        id: maskRegion
        x: Math.round(edgeSensor.x)
        y: 0
        width: win.config.autoHide ? 6 : 0
        height: win.config.autoHide ? Math.round(win.height) : 0
        Region {
            x: Math.max(0, Math.round(railFrame.x))
            y: Math.round(railFrame.y)
            width: win.railRevealed ? Math.round(railFrame.width) : 0
            height: win.railRevealed ? Math.round(railFrame.height) : 0
        }
        Region {
            x: Math.round(trayHost.x)
            y: Math.round(trayHost.y)
            width: win.trayVisible ? Math.round(trayHost.width) : 0
            height: win.trayVisible ? Math.round(trayHost.height) : 0
        }
        Region {
            x: Math.round(mediaPeek.x)
            y: Math.round(mediaPeek.y)
            width: win.peekVisible ? Math.round(mediaPeek.width) : 0
            height: win.peekVisible ? Math.round(mediaPeek.height) : 0
        }
    }

    onTrayVisibleChanged: maskRegion.changed()
    onRailRevealedChanged: maskRegion.changed()
    onPeekVisibleChanged: maskRegion.changed()
    onWidthChanged: maskRegion.changed()
    onHeightChanged: maskRegion.changed()
    Component.onCompleted: Qt.callLater(() => maskRegion.changed())

    // Auto-retract tray 460ms after cursor leaves tray & rail (zero Timer objects!)
    SequentialAnimation {
        running: win.config.autoRetract && win.controller.trayOpen && win.controller.pointerVisitedTray
                 && !trayCard.hovered && !railHover.hovered && !win.controller.trayInteracting
        PauseAnimation { duration: 460 }
        ScriptAction {
            script: if (win.controller.trayOpen && !trayCard.hovered && !railHover.hovered && !win.controller.trayInteracting)
                        win.controller.closeTray();
        }
    }

    // 6px edge reveal sensor when Auto-Hide is active
    Item {
        id: edgeSensor
        visible: win.config.autoHide
        x: win.isRight ? Math.max(0, win.width - 6) : 0
        y: 0
        width: 6
        height: win.height
        HoverHandler { id: edgeHover }
    }

    // =========================================================================
    // 1. VERTICAL SPECIMEN SLIDE RAIL (52px wide, full screen height)
    // =========================================================================
    Rectangle {
        id: railFrame
        x: win.isRight
            ? (win.railRevealed ? Math.max(0, win.width - win.railW - win.railPad) : (win.width + 6))
            : (win.railRevealed ? win.railPad : -(win.railW + win.railPad + 6))
        y: win.railPad
        width: win.railW
        height: Math.max(100, win.height - win.railPad * 2)
        radius: win.config.floating ? win.style.frameRadius : 0
        color: Qt.alpha(win.style.surface, win.style.railAlpha)
        border.width: win.config.floating ? 1 : 0
        border.color: win.style.frameBorder

        onXChanged: maskRegion.changed()
        onHeightChanged: maskRegion.changed()

        Behavior on x { enabled: !win.style.reduceMotion; NumberAnimation { duration: 220; easing.type: Easing.OutExpo } }
        Behavior on radius { enabled: !win.style.reduceMotion; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

        HoverHandler { id: railHover }

        // Specular outer edge highlight
        Rectangle {
            visible: win.style.showSpecular && win.config.floating
            x: win.isRight ? (parent.width - 2) : 1
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: parent.height * 0.60
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.3; color: win.style.wash(0.20) }
                GradientStop { position: 0.7; color: Qt.alpha(win.style.primary, 0.28) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        // Subtle Focus Sprint progress edge along inner rail border
        Rectangle {
            visible: win.controller.focusActive
            x: win.isRight ? 0 : (parent.width - 2)
            anchors { bottom: parent.bottom; bottomMargin: win.config.floating ? 16 : 0 }
            width: 2
            height: Math.max(8, (parent.height - (win.config.floating ? 32 : 0)) * (1.0 - win.controller.focusProgress))
            radius: 1
            color: win.style.tertiary
            Behavior on height { enabled: !win.style.reduceMotion; NumberAnimation { duration: 260 } }
        }

        // Flush inner divider when docked
        Rectangle {
            visible: !win.config.floating
            x: win.isRight ? 0 : (parent.width - 1)
            anchors { top: parent.top; bottom: parent.bottom }
            width: 1
            color: win.style.frameBorder
        }

        // TOP: Customizable Logo + Vertical Workspace Spine
        Column {
            anchors { top: parent.top; topMargin: 10; horizontalCenter: parent.horizontalCenter }
            spacing: 12

            Item {
                width: 36; height: 36
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: win.style.pillRadius
                    color: embArea.containsMouse ? win.style.accentWash(0.20) : "transparent"
                    scale: embArea.pressed ? 0.90 : (embArea.containsMouse ? 1.06 : 1.0)
                    Behavior on scale { enabled: !win.style.reduceMotion; NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                    Behavior on color { enabled: !win.style.reduceMotion; ColorAnimation { duration: 140 } }

                    StrataLogo {
                        anchors.centerIn: parent
                        width: win.config.logoSize
                        height: win.config.logoSize
                        preset: win.config.logoPreset
                        customPath: win.config.customLogoPath
                        customSymbol: win.config.customLogoSymbol
                        circularMask: win.config.customLogoCircular
                        hovered: embArea.containsMouse
                        primaryColor: win.style.primary
                        tertiaryColor: win.style.tertiary
                        textColor: win.style.fg
                    }
                }

                MouseArea {
                    id: embArea
                    anchors.fill: parent; hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: event => {
                        if (event.button === Qt.RightButton) win.controller.runLogoAction(win.config.logoRightAction);
                        else win.controller.runLogoAction(win.config.logoLeftAction);
                    }
                }
            }

            // Vertical Workspace Spine
            Item {
                width: win.railW
                height: wsCol.implicitHeight + 8
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    visible: win.controller.spaces.length > 1
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 10; width: 2
                    height: Math.max(0, wsCol.implicitHeight - 20)
                    color: win.style.wash(0.10)
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => win.controller.cycleWorkspace(event.angleDelta.y)
                }

                Column {
                    id: wsCol
                    anchors.centerIn: parent
                    spacing: 7

                    Repeater {
                        model: win.controller.spaces.length
                        Item {
                            id: wsItem
                            required property int index
                            readonly property var space: win.controller.spaces[index]
                            readonly property bool active: !!space && String(Wm.focusedWorkspace?.id ?? "") === String(space.id)
                            readonly property bool occupied: !!space && ((space.windowCount ?? 0) > 0 || (space.windows?.length ?? 0) > 0)
                            readonly property bool isDots: win.config.workspaceStyle === "dots"
                            readonly property string badge: win.controller.formatWsBadge(space, index)

                            width: 30
                            height: isDots ? (active ? 26 : 12) : (active ? 32 : 22)
                            anchors.horizontalCenter: parent.horizontalCenter
                            Behavior on height { enabled: !win.style.reduceMotion; SpringAnimation { spring: 5.0; damping: 0.55; epsilon: 0.3 } }

                            Rectangle {
                                anchors.centerIn: parent
                                width: wsItem.isDots ? (wsItem.active ? 10 : 8) : (wsItem.active ? 28 : 22)
                                height: wsItem.isDots ? (wsItem.active ? 24 : 8) : (wsItem.active ? 30 : 20)
                                radius: win.style.styleName === "lithic" ? 4 : (wsItem.isDots ? width / 2 : (wsItem.active ? 10 : 7))
                                color: wsItem.active
                                    ? (win.controller.monitorFocused ? win.style.primary : Qt.alpha(win.style.primary, 0.45))
                                    : (wsArea.containsMouse ? win.style.hoverFill : (wsItem.isDots ? (wsItem.occupied ? Qt.alpha(win.style.primary, 0.55) : win.style.wash(0.22)) : win.style.cardFill))
                                scale: wsArea.pressed ? 0.90 : 1.0
                                Behavior on color { enabled: !win.style.reduceMotion; ColorAnimation { duration: 150 } }
                                Behavior on width { enabled: !win.style.reduceMotion; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                                Behavior on height { enabled: !win.style.reduceMotion; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                                Behavior on scale { enabled: !win.style.reduceMotion; NumberAnimation { duration: 90 } }

                                Rectangle {
                                    visible: !wsItem.isDots && !wsItem.active && wsItem.occupied
                                    anchors { left: parent.left; leftMargin: 2; verticalCenter: parent.verticalCenter }
                                    width: 2; height: 8; radius: 1
                                    color: win.style.primary
                                }

                                Text {
                                    visible: !wsItem.isDots
                                    anchors.centerIn: parent
                                    text: wsItem.badge
                                    color: wsItem.active ? win.style.accentFg : (wsItem.occupied ? win.style.fg : win.style.fgMuted)
                                    font {
                                        family: win.config.workspaceStyle === "kanji" ? win.style.fontSans : win.style.fontMono
                                        pixelSize: wsItem.active ? 10 : 9
                                        weight: wsItem.active ? Font.Black : Font.DemiBold
                                    }
                                }
                            }

                            MouseArea {
                                id: wsArea
                                anchors.fill: parent; anchors.margins: -3
                                hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: if (wsItem.space) Wm.focusWorkspace(wsItem.space.id)
                            }
                        }
                    }
                }
            }
        }

        // CENTER: Overview + Media Pulse + Active Window + REC
        Column {
            id: centerRailCol
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                width: 34; height: 34; radius: win.style.pillRadius
                anchors.horizontalCenter: parent.horizontalCenter
                color: (win.controller.trayOpen && win.controller.activeTab === "overview")
                    ? win.style.accentWash(0.24)
                    : (ovArea.containsMouse ? win.style.hoverFill : win.style.cardFill)
                scale: ovArea.pressed ? 0.90 : (ovArea.containsMouse ? 1.06 : 1.0)
                Behavior on color { enabled: !win.style.reduceMotion; ColorAnimation { duration: 140 } }
                Behavior on scale { enabled: !win.style.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                StrataIcon {
                    anchors.centerIn: parent; width: 15; height: 15; name: "timeline"
                    tint: (win.controller.trayOpen && win.controller.activeTab === "overview") ? win.style.primary : win.style.fg
                }
                MouseArea { id: ovArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.controller.openTab("overview") }
            }

            Rectangle {
                id: mediaRailBtn
                visible: win.config.showMediaTab
                width: 34; height: 48; radius: win.style.pillRadius
                anchors.horizontalCenter: parent.horizontalCenter
                color: (win.controller.trayOpen && win.controller.activeTab === "media")
                    ? win.style.accentWash(0.24)
                    : (medArea.containsMouse ? win.style.hoverFill : win.style.cardFill)
                border.width: Ryoku.Media.playing ? 1 : 0
                border.color: Qt.alpha(win.style.tertiary, 0.45)
                scale: medArea.pressed ? 0.92 : (medArea.containsMouse ? 1.05 : 1.0)
                Behavior on color { enabled: !win.style.reduceMotion; ColorAnimation { duration: 140 } }
                Behavior on scale { enabled: !win.style.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                Rectangle {
                    visible: win.config.showMediaPeek && Ryoku.Media.playing && win.controller.railMediaProgress > 0.01
                    anchors { bottom: parent.bottom; bottomMargin: 2; left: parent.left; leftMargin: 5 }
                    height: 2; radius: 1
                    width: Math.max(4, (parent.width - 10) * win.controller.railMediaProgress)
                    color: win.style.tertiary
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    StrataIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 14; height: 14
                        name: Ryoku.Media.playing ? "pause" : (win.controller.sink?.muted ? "muted" : "speaker")
                        tint: Ryoku.Media.playing ? win.style.tertiary : (win.controller.sink?.muted ? win.style.error : win.style.fg)
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: win.controller.sink?.muted ? "MUT" : String(Math.round((win.controller.sink?.volume ?? 0) * 100))
                        color: win.controller.sink?.muted ? win.style.error : win.style.fgMuted
                        font { family: win.style.fontMono; pixelSize: 9; weight: Font.Bold }
                    }
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => win.controller.adjustVolume(event.angleDelta.y)
                }
                MouseArea {
                    id: medArea
                    anchors.fill: parent; hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: event => {
                        if (event.button === Qt.RightButton || event.button === Qt.MiddleButton) {
                            if (Ryoku.Media.present) Ryoku.Media.toggle();
                            else if (win.controller.sink) win.controller.sink.muted = !win.controller.sink.muted;
                        } else {
                            win.controller.openTab("media");
                        }
                    }
                }
            }

            Rectangle {
                visible: win.config.showWindowTab && Boolean(Wm.focusedWindow)
                width: 34; height: 34; radius: win.style.pillRadius
                anchors.horizontalCenter: parent.horizontalCenter
                color: (win.controller.trayOpen && win.controller.activeTab === "window")
                    ? win.style.accentWash(0.24)
                    : (winArea.containsMouse ? win.style.hoverFill : win.style.cardFill)
                scale: winArea.pressed ? 0.90 : (winArea.containsMouse ? 1.06 : 1.0)
                Behavior on color { enabled: !win.style.reduceMotion; ColorAnimation { duration: 140 } }
                Behavior on scale { enabled: !win.style.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                StrataIcon {
                    anchors.centerIn: parent; width: 14; height: 14; name: "window"
                    tint: (win.controller.trayOpen && win.controller.activeTab === "window") ? win.style.primary : win.style.fg
                }
                MouseArea {
                    id: winArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { win.controller.inspectedWindow = Wm.focusedWindow; win.controller.openTab("window"); }
                }
            }

            Rectangle {
                visible: Ryoku.Recorder.active
                width: 34; height: 22; radius: win.style.pillRadius
                anchors.horizontalCenter: parent.horizontalCenter
                color: Qt.alpha(win.style.error, 0.22)
                Text { anchors.centerIn: parent; text: "REC"; color: win.style.error; font { family: win.style.fontMono; pixelSize: 9; weight: Font.Black } }
            }
        }

        // BOTTOM: Frameless Stacked Clock + Micro Vertical Battery + Settings + Power
        Column {
            anchors { bottom: parent.bottom; bottomMargin: 12; horizontalCenter: parent.horizontalCenter }
            spacing: 10

            Item {
                width: 38
                height: win.config.showSeconds ? 58 : 48
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: win.style.pillRadius
                    color: (win.controller.trayOpen && win.controller.activeTab === "overview")
                        ? win.style.accentWash(0.18)
                        : (clkArea.containsMouse ? win.style.hoverFill : "transparent")
                    Behavior on color { enabled: !win.style.reduceMotion; ColorAnimation { duration: 140 } }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 1
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(win.controller.dateObj, "HH")
                        color: win.style.fg
                        font { family: win.style.fontDisplay; pixelSize: 17; weight: Font.Bold; letterSpacing: 0.4 }
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 10; height: 1.5; radius: 1
                        color: Qt.alpha(win.style.primary, 0.65)
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(win.controller.dateObj, "mm")
                        color: win.style.primary
                        font { family: win.style.fontDisplay; pixelSize: 17; weight: Font.Bold; letterSpacing: 0.4 }
                    }
                    Text {
                        visible: win.config.showSeconds
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(win.controller.dateObj, "ss")
                        color: win.style.fgMuted
                        font { family: win.style.fontMono; pixelSize: 8; weight: Font.Bold }
                    }
                }

                MouseArea { id: clkArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.controller.openTab("overview") }
            }

            // Slim micro vertical capsule battery
            Column {
                visible: Ryoku.Battery.present
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 2

                Rectangle {
                    width: 6; height: 2; radius: 1
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: Ryoku.Battery.low ? win.style.error : win.style.wash(0.42)
                }

                Rectangle {
                    width: 12; height: 19; radius: 3
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: Qt.alpha(win.style.container, 0.85)
                    border.width: 1
                    border.color: Ryoku.Battery.low ? win.style.error : (Ryoku.Battery.charging ? win.style.tertiary : win.style.wash(0.36))

                    Rectangle {
                        anchors { bottom: parent.bottom; bottomMargin: 2; horizontalCenter: parent.horizontalCenter }
                        width: parent.width - 4
                        height: Math.max(2, Math.round((parent.height - 4) * Math.max(0, Math.min(100, Ryoku.Battery.pct)) / 100))
                        radius: 1.5
                        color: Ryoku.Battery.low ? win.style.error : (Ryoku.Battery.charging ? win.style.tertiary : win.style.primary)
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Ryoku.Battery.pct + (Ryoku.Battery.charging ? "+" : "")
                    color: Ryoku.Battery.low ? win.style.error : win.style.fgMuted
                    font { family: win.style.fontMono; pixelSize: 8; weight: Font.Bold }
                }
            }

            Rectangle {
                width: 32; height: 32; radius: win.style.pillRadius
                anchors.horizontalCenter: parent.horizontalCenter
                color: win.controller.settingsOpen ? win.style.accentWash(0.24) : (gearArea.containsMouse ? win.style.hoverFill : win.style.cardFill)
                scale: gearArea.pressed ? 0.90 : (gearArea.containsMouse ? 1.06 : 1.0)
                Behavior on color { enabled: !win.style.reduceMotion; ColorAnimation { duration: 140 } }
                Behavior on scale { enabled: !win.style.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                StrataIcon { anchors.centerIn: parent; width: 14; height: 14; name: "settings"; tint: win.controller.settingsOpen ? win.style.primary : win.style.fgMuted }
                MouseArea { id: gearArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.controller.toggleSettingsApp() }
            }

            Rectangle {
                width: 32; height: 32; radius: win.style.pillRadius
                anchors.horizontalCenter: parent.horizontalCenter
                color: (win.controller.trayOpen && win.controller.activeTab === "power")
                    ? win.style.accentWash(0.24)
                    : (pwrArea.containsMouse ? win.style.hoverFill : win.style.cardFill)
                scale: pwrArea.pressed ? 0.90 : (pwrArea.containsMouse ? 1.06 : 1.0)
                Behavior on color { enabled: !win.style.reduceMotion; ColorAnimation { duration: 140 } }
                Behavior on scale { enabled: !win.style.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                StrataIcon {
                    anchors.centerIn: parent; width: 14; height: 14; name: "power"
                    tint: (win.controller.trayOpen && win.controller.activeTab === "power") ? win.style.primary : (pwrArea.containsMouse ? win.style.fg : win.style.fgMuted)
                }
                MouseArea { id: pwrArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.controller.openTab("power") }
            }
        }
    }

    // =========================================================================
    // 2. MINI SOUND DECK HOVER PEEK (Left or Right of rail)
    // =========================================================================
    StrataMediaPeek {
        id: mediaPeek
        style: win.style
        controller: win.controller
        wanted: win.peekWanted
        x: win.isRight
            ? (win.peekWanted ? (railFrame.x - width - 8) : (railFrame.x - width + 8))
            : (win.peekWanted ? (railFrame.x + railFrame.width + 8) : (railFrame.x + railFrame.width - 8))
        y: Math.max(12, Math.min(win.height - height - 12, Math.round(railFrame.y + centerRailCol.y + mediaRailBtn.y + (mediaRailBtn.height - height) / 2)))
        Behavior on x { enabled: !win.style.reduceMotion; NumberAnimation { duration: 190; easing.type: Easing.OutExpo } }
    }

    // =========================================================================
    // 3. SEAMLESS CONCAVE EXTRUDED FILLETS (Docked Vertical Mode)
    // =========================================================================
    Canvas {
        visible: !win.config.floating && win.trayVisible
        x: win.isRight ? (railFrame.x - 16) : (railFrame.x + railFrame.width)
        y: trayHost.y - 16
        width: 16; height: 16
        opacity: trayCard.opacity
        property color fillCol: Qt.alpha(win.style.surface, win.style.trayAlpha)
        onFillColChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = fillCol;
            const s = width;
            ctx.beginPath();
            if (!win.isRight) {
                ctx.moveTo(0, 0); ctx.lineTo(0, s); ctx.lineTo(s, s); ctx.arcTo(0, s, 0, 0, s);
            } else {
                ctx.moveTo(s, 0); ctx.lineTo(s, s); ctx.lineTo(0, s); ctx.arcTo(s, s, s, 0, s);
            }
            ctx.closePath();
            ctx.fill();
        }
    }

    Canvas {
        visible: !win.config.floating && win.trayVisible
        x: win.isRight ? (railFrame.x - 16) : (railFrame.x + railFrame.width)
        y: trayHost.y + trayHost.height
        width: 16; height: 16
        opacity: trayCard.opacity
        property color fillCol: Qt.alpha(win.style.surface, win.style.trayAlpha)
        onFillColChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = fillCol;
            const s = width;
            ctx.beginPath();
            if (!win.isRight) {
                ctx.moveTo(0, s); ctx.lineTo(0, 0); ctx.lineTo(s, 0); ctx.arcTo(0, 0, 0, s, s);
            } else {
                ctx.moveTo(s, s); ctx.lineTo(s, 0); ctx.lineTo(0, 0); ctx.arcTo(s, 0, s, s, s);
            }
            ctx.closePath();
            ctx.fill();
        }
    }

    // =========================================================================
    // 4. ATTACHED UNFOLDING TRAY HOST
    // =========================================================================
    Item {
        id: trayHost
        width: win.trayW
        height: trayCard.height
        x: win.isRight
            ? (railFrame.x - width - (win.config.floating ? 10 : 0))
            : (railFrame.x + railFrame.width + (win.config.floating ? 10 : 0))
        y: Math.max(18, Math.min(win.height - height - 18, Math.round((win.height - height) / 2)))
        visible: win.trayVisible

        onHeightChanged: maskRegion.changed()
        onYChanged: maskRegion.changed()
        onXChanged: maskRegion.changed()

        Behavior on height { enabled: !win.style.reduceMotion && win.trayVisible; NumberAnimation { duration: 240; easing.type: Easing.OutExpo } }
        Behavior on y { enabled: !win.style.reduceMotion && win.trayVisible; NumberAnimation { duration: 240; easing.type: Easing.OutExpo } }

        StrataTrayCard {
            id: trayCard
            controller: win.controller
            style: win.style
            config: win.config
            barEdge: win.barEdge
            maxContentHeight: Math.max(240, win.height - 68)
        }
    }
}
